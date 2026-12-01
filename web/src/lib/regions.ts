// 제주도를 여섯 지역으로 나눠 설명합니다. 지도 아래 "지역별 안내"에 씁니다.
// 행정구역은 제주시·서귀포시 둘뿐이라, 여행할 때 많이 쓰는 동·서 구분을 경도(lng)로 더 나눕니다.
import type { Spot } from "./types";

export type Region = {
  id: string;
  name: string;
  towns: string; // 그 지역에 있는 읍·면·동
  desc: string; // 한두 문장 설명
};

export const REGIONS: Region[] = [
  {
    id: "jeju-west",
    name: "제주시 서부",
    towns: "애월 · 한림 · 한경",
    desc: "에메랄드빛 얕은 바다와 비양도가 보이는 해변이 이어져요. 해가 지는 쪽이라 노을이 예쁘고, 투명카약 체험이 많아요.",
  },
  {
    id: "jeju-city",
    name: "제주 시내",
    towns: "제주시 동 지역 · 공항 주변",
    desc: "공항과 가까워 도착하는 날이나 떠나는 날 들르기 좋아요. 검은 모래 해변과 원담 같은 옛 바다 문화도 볼 수 있어요.",
  },
  {
    id: "jeju-east",
    name: "제주시 동부",
    towns: "조천 · 구좌 · 우도",
    desc: "흰 모래와 맑은 물빛의 해변이 많고 바람이 잔잔한 날 물빛이 특히 좋아요. 해녀 마을이 많아 해녀 체험을 할 수 있어요.",
  },
  {
    id: "seogwipo-west",
    name: "서귀포시 서부",
    towns: "중문 · 안덕 · 대정",
    desc: "파도가 높아 서핑하는 해변과 바위 해안, 용천수 물놀이장이 함께 있어요. 산방산과 주상절리 같은 볼거리도 가까워요.",
  },
  {
    id: "seogwipo-city",
    name: "서귀포 시내",
    towns: "서귀포시 동 지역 · 효돈 · 돈내코",
    desc: "바위로 둘러싸인 천연 웅덩이와 한라산에서 내려온 차가운 계곡, 민물과 바다가 만나는 쇠소깍이 있어요.",
  },
  {
    id: "seogwipo-east",
    name: "서귀포시 동부",
    towns: "남원 · 표선 · 성산",
    desc: "경사가 완만한 넓은 백사장이 있어 아이와 놀기 좋아요. 성산일출봉과 섭지코지가 가까워요.",
  },
];

// 경도 경계. 대략 애월·한림 / 제주 시내 / 조천 사이, 중문 / 서귀포 시내 / 남원 사이입니다.
const JEJU_CITY_FROM = 126.42;
const JEJU_EAST_FROM = 126.62;
const SEOGWIPO_CITY_FROM = 126.47;
const SEOGWIPO_EAST_FROM = 126.68;

/** 명소가 어느 지역인지. 좌표가 없으면 주소의 동·읍 이름으로 짐작합니다. */
export function regionOf(spot: Pick<Spot, "area" | "lng" | "address">): string {
  const lng = spot.lng ?? guessLng(spot.address);
  if (spot.area === "서귀포시") {
    if (lng < SEOGWIPO_CITY_FROM) return "seogwipo-west";
    return lng < SEOGWIPO_EAST_FROM ? "seogwipo-city" : "seogwipo-east";
  }
  if (lng < JEJU_CITY_FROM) return "jeju-west";
  return lng < JEJU_EAST_FROM ? "jeju-city" : "jeju-east";
}

// 좌표가 없는 곳(예: 도리빨, 서귀포시 대포동)을 위한 대략값.
const TOWN_LNG: [string, number][] = [
  ["대포동", 126.43],
  ["중문", 126.41],
  ["안덕", 126.33],
  ["애월", 126.33],
  ["한림", 126.25],
  ["구좌", 126.8],
  ["성산", 126.92],
];

function guessLng(address: string): number {
  return TOWN_LNG.find(([town]) => address.includes(town))?.[1] ?? 126.53; // 모르면 섬 가운데
}

/** 지역 순서대로 명소를 묶습니다. 명소가 없는 지역도 빈 목록으로 남깁니다. */
export function groupByRegion<T extends Pick<Spot, "area" | "lng" | "address">>(spots: T[]) {
  return REGIONS.map((region) => ({ region, spots: spots.filter((spot) => regionOf(spot) === region.id) }));
}

/** 지도 점 위에 쓸 짧은 이름. 괄호 속 설명과 "해수욕장"을 떼어 냅니다. ("김녕해수욕장" → "김녕") */
export function shortName(title: string): string {
  const name = title.replace(/\s*\(.*?\)\s*/g, "").replace(/해수욕장$/, "").trim();
  return name || title;
}
