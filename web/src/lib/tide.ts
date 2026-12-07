// 명소 상세의 "오늘 물때". 서버 /sea/today 는 북쪽(제주시)·남쪽(서귀포) 앞바다 두 곳만 주므로,
// 명소가 있는 시(제주시·서귀포시)에 맞는 바다를 고릅니다. 같은 시 안에서도 동·서 끝은 수십 분 차이가 날 수 있어 "대략"이라고 씁니다.
import type { SeaArea, Spot } from "./types";

/** 명소에 맞는 앞바다. 서귀포시면 "서귀포 앞바다", 그 밖은 "제주시 앞바다". 없으면 null. */
export function seaAreaFor(spot: Pick<Spot, "area">, areas: SeaArea[]): SeaArea | null {
  const key = spot.area === "서귀포시" ? "서귀포" : "제주시";
  return areas.find((a) => a.area.includes(key)) ?? null;
}

/** 한국 시각 "HH:MM". */
export function koreaTime(date = new Date()): string {
  return new Intl.DateTimeFormat("en-GB", { timeZone: "Asia/Seoul", hour: "2-digit", minute: "2-digit", hour12: false }).format(date);
}

/** 지금 뒤에 오는 첫 물때. 오늘 남은 물때가 없으면 null. ("HH:MM" 글자는 그대로 크기 비교가 됩니다) */
export function nextTide<T extends { time: string }>(tides: T[], now: string): T | null {
  return tides.find((t) => t.time > now) ?? null;
}
