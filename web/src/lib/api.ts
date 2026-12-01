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

/** 명소 전체. 지금은 20곳뿐이라 한 번에(최대 50곳) 받아 화면에서 거릅니다. */
export async function fetchSpots(): Promise<Result<Spot[]>> {
  const result = await getJson<SpotList>("/spots?size=50");
  return result.ok ? { ok: true, data: result.data.items } : result;
}

export function fetchSpot(id: number): Promise<Result<Spot>> {
  return getJson<Spot>(`/spots/${id}`);
}

/** 오늘의 제주 바다(날씨·바람·파도·물때). 예보 서비스가 멈추면 서버가 503 을 주고, 화면은 안내 상자를 보여 줍니다. */
export function fetchSeaToday(): Promise<Result<SeaToday>> {
  return getJson<SeaToday>("/sea/today");
}
