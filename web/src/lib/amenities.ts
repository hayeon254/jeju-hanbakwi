// 상세 화면의 "편의시설" 표와 "이런 분께 추천해요". 화면 없이 테스트할 수 있게 순수 함수로 모았습니다.
import type { Spot } from "./types";

export type AmenityRow = { key: string; label: string; status: "있음" | "확인 필요" };

/** 주차장·화장실·샤워시설·편의점. 자료에 없으면 "없음"이 아니라 "확인 필요"로 보여 줍니다. */
export function amenityRows(spot: Pick<Spot, "has_parking" | "has_toilet" | "has_shower" | "has_store">): AmenityRow[] {
  const rows: [string, string, boolean | null][] = [
    ["parking", "주차장", spot.has_parking],
    ["toilet", "화장실", spot.has_toilet],
    ["shower", "샤워시설", spot.has_shower],
    ["store", "편의점·매점", spot.has_store],
  ];
  return rows.map(([key, label, value]) => ({ key, label, status: value ? "있음" : "확인 필요" }));
}

type RecommendSource = Pick<Spot, "level" | "theme_tags" | "activities" | "category" | "official_beach">;

/**
 * 이런 분께 추천해요 — 난이도·테마·물놀이 종류로 골라 봅니다. (사람이 쓴 추천이 아니라 자료로 고른 것)
 * 앞에 있는 규칙이 먼저이고, 최대 4개까지 보여 줍니다.
 */
export function recommendFor(spot: RecommendSource): string[] {
  const has = (theme: string) => spot.theme_tags.includes(theme);
  const does = (word: string) => spot.activities.some((activity) => activity.includes(word));
  const list: string[] = [];

  // 해안도로는 물놀이 규칙(난이도·안전 요원)이 맞지 않아 따로 골라 줍니다.
  if (spot.category === "해안 드라이브") {
    list.push("차로 바다를 따라 달리고 싶은 사람");
    if (does("노을")) list.push("노을을 보러 가는 사람");
    if (does("야경")) list.push("밤바다 야경을 보고 싶은 사람");
    return list;
  }
  if (has("아이와") && spot.level === "beginner") list.push("아이와 함께 오는 가족");
  if (spot.official_beach && spot.level === "beginner") list.push("물놀이가 처음인 사람 (개장 기간엔 안전 요원)");
  if (has("스노쿨링")) list.push(spot.level === "beginner" ? "스노클링을 처음 해 보는 사람" : "수영에 익숙한 스노클러");
  if (does("서핑")) list.push("파도를 타고 싶은 서퍼");
  if (has("해녀 체험")) list.push("해녀 문화를 직접 체험하고 싶은 사람");
  if (has("카약·배 체험")) list.push("물에 들어가지 않고 바닷속을 보고 싶은 사람");
  if (has("낚시 체험")) list.push("낚시·바릇잡이를 해 보고 싶은 가족");
  if (spot.category === "계곡") list.push("한여름 시원한 계곡물을 찾는 사람");
  if (spot.category === "용천수 물놀이장") list.push("차가운 용천수에서 놀고 싶은 사람");
  if (spot.level === "advanced") list.push("수영에 자신 있는 사람 (구명조끼 필수)");
  if (has("주차 편한")) list.push("차로 여행하는 사람");

  return list.slice(0, 4);
}
