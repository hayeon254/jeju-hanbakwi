// 명소의 여행 꼬리표(누구랑 · 뭐할 때 · 위치 · 물)를 화면 글자로 바꾸는 순수 함수.
import type { Spot } from "./types";

type TagFields = Pick<Spot, "companions" | "purposes" | "area" | "side" | "water_type">;

/** 물 종류 → 누구나 알아보는 말 */
export const WATER_LABEL: Record<NonNullable<Spot["water_type"]>, string> = {
  해수: "바닷물",
  담수: "민물",
  "해수+담수": "민물+바닷물",
};

/** "#연인과" 모양 */
export function hashtag(tag: string): string {
  return `#${tag}`;
}

/** 카드에 쓸 짧은 꼬리표: 누구랑 먼저, 그다음 뭐할 때. 최대 max 개. */
export function cardHashtags(spot: TagFields, max = 3): string[] {
  return [...spot.companions, ...spot.purposes].slice(0, max).map(hashtag);
}

/** "제주시 · 서쪽" (한라산 기준). 쪽이 비어 있으면 시만. */
export function placeLabel(spot: TagFields): string {
  return spot.side ? `${spot.area} · ${spot.side}` : spot.area;
}

/** 상세 화면의 꼬리표 묶음: 누구랑 / 뭐할 때 / 위치 / 물(물에 들어가는 곳만) */
export function tagGroups(spot: TagFields): { label: string; tags: string[] }[] {
  const groups = [
    { label: "누구랑", tags: spot.companions.map(hashtag) },
    { label: "뭐할 때", tags: spot.purposes.map(hashtag) },
    { label: "위치", tags: [hashtag(spot.area), ...(spot.side ? [hashtag(spot.side)] : [])] },
    { label: "물", tags: spot.water_type ? [hashtag(WATER_LABEL[spot.water_type])] : [] },
  ];
  return groups.filter((group) => group.tags.length > 0);
}
