import { describe, expect, it } from "vitest";
import type { Spot } from "./types";
import { LIST_STEP, nextShown, THEMES, byPopularity, cardBadge, distanceKm, formatDistance, sortByDistance, koreaMonth, seasonNote, isDrive, isDry, formatCount, shortName, filterSpots, firstParam, listHref, parseId, withCoords } from "./water";

// 테스트용 명소. 필요한 칸만 바꿔 만듭니다.
function spot(id: number, title: string, area: string, extra: Partial<Spot> = {}): Spot {
  return {
    id, title, area,
    category: "해수욕장", address: `${area} ${title}`, lat: 33.4, lng: 126.5,
    image_url: null, image_credit: null, image_source_url: null,
    overview: "", one_liner: "", theme_tags: [], indoor: false,
    coast: "서쪽 해안", level: "beginner", depth: "1m", activities: ["해수욕"], facilities: [],
    season: "", cautions: [], official_beach: false, phone: "", info_url: "", search_count: null,
    has_parking: null, has_toilet: null, has_shower: null, has_store: null, amenity_note: "",
    companions: [], purposes: [], side: "", water_type: null,
    ...extra,
  };
}

const SPOTS = [
  spot(1, "판포포구", "제주시", { category: "포구", theme_tags: ["스노쿨링", "아이와"], activities: ["스노클링"] }),
  spot(2, "곽지해수욕장", "제주시", { address: "제주시 애월읍 곽지리", theme_tags: ["해수욕"] }),
  spot(3, "논짓물", "서귀포시", { theme_tags: ["아이와"], coast: "남쪽 해안" }),
  spot(4, "좌표 없는 명소", "서귀포시", { lat: null, lng: null, theme_tags: ["스노쿨링"] }),
];

describe("filterSpots", () => {
  it("조건이 없으면 모두 돌려준다", () => {
    expect(filterSpots(SPOTS, {})).toHaveLength(4);
  });

  it("지역과 테마를 함께 만족해야 한다", () => {
    expect(filterSpots(SPOTS, { city: "제주시", theme: "아이와" }).map((s) => s.id)).toEqual([1]);
    expect(filterSpots(SPOTS, { city: "서귀포시" }).map((s) => s.id)).toEqual([3, 4]);
  });

  it("검색어는 주소·해안·물놀이 종류에서도 찾는다", () => {
    expect(filterSpots(SPOTS, { query: " 애월 " }).map((s) => s.id)).toEqual([2]);
    expect(filterSpots(SPOTS, { query: "스노클링" }).map((s) => s.id)).toEqual([1]);
    // 테마 이름(스노쿨링)으로 검색해도 찾는다
    expect(filterSpots(SPOTS, { query: "스노쿨링" }).map((s) => s.id)).toEqual([1, 4]);
    expect(filterSpots(SPOTS, { query: "남쪽" }).map((s) => s.id)).toEqual([3]);
  });

  it("맞는 곳이 없으면 빈 배열", () => {
    expect(filterSpots(SPOTS, { query: "없는곳" })).toEqual([]);
  });
});

describe("withCoords", () => {
  it("좌표가 없는 명소는 지도에서 뺀다", () => {
    expect(withCoords(SPOTS).map((s) => s.id)).toEqual([1, 2, 3]);
  });
});

describe("parseId · firstParam · listHref", () => {
  it("주소의 id 는 숫자만 받는다", () => {
    expect(parseId("12")).toBe(12);
    expect(parseId("panpo")).toBeNull();
    expect(parseId("1e3")).toBeNull();
  });

  it("여러 값이면 첫 번째를 쓴다", () => {
    expect(firstParam(["a", "b"])).toBe("a");
    expect(firstParam(undefined)).toBeUndefined();
  });

  it("빈 조건은 주소에 넣지 않는다", () => {
    expect(listHref({})).toBe("/spots");
    expect(listHref({ city: "제주시", query: "  " })).toBe("/spots?city=%EC%A0%9C%EC%A3%BC%EC%8B%9C");
    expect(listHref({ theme: "아이와", query: "판포" })).toContain("q=");
  });

  it("테마 칩은 서버 선택지(GET /meta)와 같다", () => {
    expect(THEMES).toEqual(["해수욕", "스노쿨링", "아이와", "주차 편한", "해녀 체험", "카약·배 체험", "낚시 체험", "바다 풍경", "드라이브"]);
  });
});

describe("byPopularity", () => {
  it("검색 건수가 많은 순, 건수가 없으면 뒤로(그 안에서는 id 순)", () => {
    const spots = [
      { id: 1, search_count: 23722 },
      { id: 2, search_count: null },
      { id: 3, search_count: 121832 },
      { id: 4, search_count: null },
    ];
    expect(byPopularity(spots).map((s) => s.id)).toEqual([3, 1, 2, 4]);
  });

  it("원래 배열은 바꾸지 않는다", () => {
    const spots = [{ id: 1, search_count: 1 }, { id: 2, search_count: 2 }];
    byPopularity(spots);
    expect(spots.map((s) => s.id)).toEqual([1, 2]);
  });
});

describe("shortName", () => {
  it("괄호와 '해수욕장'을 떼어 짧게 만든다", () => {
    expect(shortName("김녕해수욕장")).toBe("김녕");
    expect(shortName("우도 산호해변(서빈백사)")).toBe("우도 산호해변");
    expect(shortName("한담해변 투명카약 (청아투명카약)")).toBe("한담해변 투명카약");
    expect(shortName("판포포구")).toBe("판포포구");
  });
});

describe("formatCount", () => {
  it("만 단위는 소수 한 자리, 그 아래는 쉼표", () => {
    expect(formatCount(121832)).toBe("12.2만");
    expect(formatCount(10247)).toBe("1만");
    expect(formatCount(8091)).toBe("8,091");
  });
});

describe("cardBadge", () => {
  it("체험 > 드라이브 > 없음, 지정 해수욕장은 꼬리표 없음", () => {
    expect(cardBadge({ category: "물놀이 체험", official_beach: false })).toBe("체험");
    expect(cardBadge({ category: "해안 드라이브", official_beach: false })).toBe("드라이브");
    expect(cardBadge({ category: "해수욕장", official_beach: true })).toBeNull();
    expect(cardBadge({ category: "포구", official_beach: false })).toBeNull();
  });
});

describe("isDrive", () => {
  it("종류가 해안 드라이브일 때만 드라이브(지도 보라 점, 물놀이 칸 숨김)", () => {
    expect(isDrive({ category: "해안 드라이브" })).toBe(true);
    expect(isDrive({ category: "해수욕장" })).toBe(false);
    expect(isDrive({ category: "물놀이 체험" })).toBe(false);
  });
});

describe("isDry", () => {
  it("해안도로와 물 종류가 빈 바다 풍경은 물에 들어가지 않는 곳", () => {
    expect(isDry({ category: "해안 드라이브", water_type: null })).toBe(true);
    expect(isDry({ category: "지질 명소", water_type: null })).toBe(true);
    expect(isDry({ category: "해수욕장", water_type: "해수" })).toBe(false);
    expect(isDry({ category: "물놀이 체험", water_type: "해수" })).toBe(false);
  });
});

describe("nextShown (명소 목록 더 보기)", () => {
  it("20곳씩 늘리고 전체를 넘지 않는다", () => {
    expect(LIST_STEP).toBe(20);
    expect(nextShown(20, 48)).toBe(40);
    expect(nextShown(40, 48)).toBe(48);
    expect(nextShown(48, 48)).toBe(48);
  });
});

describe("seasonNote (카드의 개장 철)", () => {
  const beach = { season: "6월 말~8월 말 무렵 개장 (해마다 제주도가 공고)", official_beach: true };
  it("철이면 '지금 개장 철', 아니면 개장 달을 보여 준다", () => {
    expect(seasonNote(beach, 7)).toEqual({ text: "지금 개장 철", now: true });
    expect(seasonNote(beach, 12)).toEqual({ text: "개장 6~8월", now: false });
    expect(seasonNote({ season: "4~10월 09:00~18:00", official_beach: false }, 5)).toEqual({ text: "지금 이용 철", now: true });
  });
  it("연중이거나 달을 읽을 수 없으면 표시하지 않는다", () => {
    expect(seasonNote({ season: "연중 (날씨에 따라 운항)", official_beach: false }, 1)).toBeNull();
    expect(seasonNote({ season: "", official_beach: true }, 7)).toBeNull();
  });
  it("한국 시각의 달을 쓴다", () => {
    expect(koreaMonth(new Date("2026-11-30T16:00:00Z"))).toBe(12); // 한국은 이미 12월 1일 새벽
  });
});

describe("가까운 순", () => {
  const at = (id: number, lat: number | null, lng: number | null) => ({ id, lat, lng }) as Spot;
  const here = { lat: 33.4996, lng: 126.5312 }; // 제주시청 근처
  it("두 곳 사이 거리를 km 로 잰다", () => {
    // 제주시청 → 서귀포시청 직선 약 27km
    expect(distanceKm(here, { lat: 33.2541, lng: 126.56 })).toBeGreaterThan(26);
    expect(distanceKm(here, { lat: 33.2541, lng: 126.56 })).toBeLessThan(28.5);
  });
  it("가까운 곳부터, 좌표 없는 곳은 맨 뒤", () => {
    const sorted = sortByDistance([at(1, 33.25, 126.56), at(2, null, null), at(3, 33.51, 126.52)], here);
    expect(sorted.map((x) => x.spot.id)).toEqual([3, 1, 2]);
    expect(sorted[2].km).toBeNull();
  });
  it("1km 안은 m, 그 밖은 km", () => {
    expect(formatDistance(0.4321)).toBe("432m");
    expect(formatDistance(12.345)).toBe("12.3km");
  });
});
