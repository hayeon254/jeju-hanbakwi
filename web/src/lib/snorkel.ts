// 스노클링 명소를 고르고 찾는 순수 함수. 화면 없이 테스트할 수 있게 여기에 모았습니다.
import type { Level, SnorkelSpot } from "./types";

export const LEVEL_LABEL: Record<Level, string> = {
  beginner: "초보",
  intermediate: "중급",
  advanced: "상급",
};

export const CITIES = ["제주시", "서귀포시"] as const;

export const TAGS = ["초보 추천", "아이와", "물고기 많은", "주차 편한"];

export type SpotFilter = { city?: string; tag?: string; query?: string };

/** 지역·태그·검색어를 모두 만족하는 명소만 남깁니다. 비어 있는 조건은 건너뜁니다. */
export function filterSpots(spots: SnorkelSpot[], filter: SpotFilter): SnorkelSpot[] {
  const query = filter.query?.trim().toLowerCase() ?? "";
  return spots.filter((spot) => {
    if (filter.city && spot.city !== filter.city) return false;
    if (filter.tag && !spot.tags.includes(filter.tag)) return false;
    if (query) {
      // 이름뿐 아니라 주소·볼거리로도 찾을 수 있게 합니다. ("서귀포", "열대어" 등)
      const text = [spot.name, spot.address, spot.area, ...spot.sights].join(" ").toLowerCase();
      if (!text.includes(query)) return false;
    }
    return true;
  });
}

export function findSpot(spots: SnorkelSpot[], id: string): SnorkelSpot | undefined {
  return spots.find((spot) => spot.id === id);
}

/** 주소 쿼리에서 받은 값이 여러 개일 수 있어(?tag=a&tag=b) 첫 번째 글자 하나로 맞춥니다. */
export function firstParam(value: string | string[] | undefined): string | undefined {
  return Array.isArray(value) ? value[0] : value;
}

/** 목록 화면 주소를 만듭니다. 빈 값은 주소에 넣지 않습니다. */
export function listHref(filter: SpotFilter): string {
  const params = new URLSearchParams();
  if (filter.city) params.set("city", filter.city);
  if (filter.tag) params.set("tag", filter.tag);
  if (filter.query?.trim()) params.set("q", filter.query.trim());
  const text = params.toString();
  return text ? `/snorkel?${text}` : "/snorkel";
}
