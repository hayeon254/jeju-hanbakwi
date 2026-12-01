// 체험(해녀·카약·배·낚시)을 물놀이 명소와 따로 보여 주기 위한 순수 함수.
// 테마 이름은 서버의 api/constants.py (GET /meta) 와 같아야 합니다.
import type { Spot } from "./types";

export type ExperienceKind = { theme: string; title: string; desc: string };

export const EXPERIENCES: ExperienceKind[] = [
  {
    theme: "해녀 체험",
    title: "해녀 체험",
    desc: "해녀와 강사에게 물에 뜨는 법과 숨 쉬는 법을 배우고 함께 바다에 들어가 봐요. 예약이 꼭 필요해요.",
  },
  {
    theme: "카약·배 체험",
    title: "카약·배 체험",
    desc: "바닥이 투명한 카약이나 전통 뗏목 테우를 타고 물에 들어가지 않고도 바닷속을 봐요.",
  },
  {
    theme: "낚시 체험",
    title: "낚시 체험",
    desc: "어촌 마을에서 대나무 낚시·구멍낚시·선상낚시와 바릇잡이를 해 봐요. 정해진 장소에서만 해요.",
  },
];

/** 체험 마을·업체인가. (지도에서 다른 색으로 찍고, 지역별 안내에서는 빼서 체험 칸에 모읍니다) */
export function isExperience(spot: Pick<Spot, "category">): boolean {
  return spot.category === "물놀이 체험";
}

/** 체험 종류별로 묶습니다. 한 곳이 여러 체험을 하면 여러 묶음에 들어갑니다. (예: 하도 = 해녀 + 낚시) */
export function groupByExperience<T extends Pick<Spot, "theme_tags">>(spots: T[]) {
  return EXPERIENCES.map((kind) => ({ kind, spots: spots.filter((spot) => spot.theme_tags.includes(kind.theme)) }));
}

/**
 * "보기만 하세요" 안내가 필요한 곳인가.
 * 해녀 작업장·마을 어장·보호구역이 있을 수 있는 포구·바위 해안, 해녀·낚시 체험, 바릇잡이를 하는 곳에 붙입니다.
 */
export function needsLookOnlyNotice(spot: Pick<Spot, "category" | "theme_tags" | "activities">): boolean {
  if (["포구", "바위 해안", "물놀이 체험"].includes(spot.category)) return true;
  if (spot.theme_tags.some((theme) => theme === "해녀 체험" || theme === "낚시 체험")) return true;
  return spot.activities.some((activity) => activity.includes("해녀") || activity.includes("바릇잡이"));
}
