// 서버(api)를 부르는 곳은 이 파일 하나뿐입니다. 화면 파일에서는 fetch 를 직접 쓰지 않습니다.
// 서버 주소는 web/.env.local 의 NEXT_PUBLIC_API_URL 로 바꿉니다. (비밀 값이 아니라서 괜찮습니다)
import { connection } from "next/server";
import type { SeaToday, Spot, SpotList } from "./types";

const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000";

/** 성공하면 data, 실패하면 화면에 보여 줄 이유. 서버가 꺼져 있어도 화면이 죽지 않게 예외 대신 값으로 돌려줍니다. */
export type Result<T> = { ok: true; data: T } | { ok: false; status: number | null; message: string };

async function getJson<T>(path: string): Promise<Result<T>> {
  // 빌드할 때 미리 만들지 말고, 요청이 올 때마다 서버에서 새로 받아 오게 합니다.
  await connection();
  try {
    const response = await fetch(`${API_URL}${path}`, { cache: "no-store" });
    if (!response.ok) {
      return { ok: false, status: response.status, message: `서버가 ${response.status} 을(를) 돌려줬어요.` };
    }
    return { ok: true, data: (await response.json()) as T };
  } catch {
    return { ok: false, status: null, message: "서버에 연결하지 못했어요." };
  }
}

const PAGE_SIZE = 50; // 서버가 한 번에 주는 최대 개수
const MAX_PAGES = 20; // 서버가 잘못돼 같은 커서를 계속 줘도 끝없이 부르지 않게 (50 × 20 = 1000곳까지)

/** 목록 한 쪽의 주소. cursor 가 없으면 처음부터. */
export function spotsPath(cursor: number | null): string {
  return cursor === null ? `/spots?size=${PAGE_SIZE}` : `/spots?size=${PAGE_SIZE}&cursor=${cursor}`;
}

/** 명소 전체. 화면에서 거르려고 next_cursor 가 null 이 될 때까지 이어 받습니다(커서 방식).
 *  한 번(50곳)만 받으면 명소가 51곳을 넘을 때 뒤쪽이 소리 없이 빠지기 때문입니다. */
export async function fetchSpots(): Promise<Result<Spot[]>> {
  const spots: Spot[] = [];
  let cursor: number | null = null;
  for (let page = 0; page < MAX_PAGES; page++) {
    const result: Result<SpotList> = await getJson<SpotList>(spotsPath(cursor));
    if (!result.ok) return result;
    spots.push(...result.data.items);
    cursor = result.data.next_cursor;
    if (cursor === null) break;
  }
  return { ok: true, data: spots };
}

export function fetchSpot(id: number): Promise<Result<Spot>> {
  return getJson<Spot>(`/spots/${id}`);
}

/** 오늘의 제주 바다(날씨·바람·파도·물때). 예보 서비스가 멈추면 서버가 503 을 주고, 화면은 안내 상자를 보여 줍니다. */
export function fetchSeaToday(): Promise<Result<SeaToday>> {
  return getJson<SeaToday>("/sea/today");
}
