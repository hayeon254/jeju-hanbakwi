import { describe, expect, it } from "vitest";
import type { Spot } from "./types";
import { THEMES, filterSpots, firstParam, listHref, parseId, withCoords } from "./water";

// 테스트용 명소. 필요한 칸만 바꿔 만듭니다.
function spot(id: number, title: string, area: string, extra: Partial<Spot> = {}): Spot {
  return {
    id, title, area,
    category: "해수욕장", address: `${area} ${title}`, lat: 33.4, lng: 126.5,
    image_url: null, image_credit: null, image_source_url: null,
    overview: "", one_liner: "", theme_tags: [], indoor: false,
    coast: "서쪽 해안", level: "beginner", depth: "1m", activities: ["해수욕"], facilities: [],
    season: "", cautions: [], official_beach: false, phone: "", info_url: "",
    ...extra,
  };
}

const SPOTS = [
  spot(1, "판포포구", "제주시", { category: "포구", theme_tags: ["스노클링", "아이와"], activities: ["스노클링"] }),
  spot(2, "곽지해수욕장", "제주시", { address: "제주시 애월읍 곽지리", theme_tags: ["해수욕"] }),
  spot(3, "논짓물", "서귀포시", { theme_tags: ["아이와"], coast: "남쪽 해안" }),
  spot(4, "도리빨", "서귀포시", { lat: null, lng: null, theme_tags: ["다이빙"] }),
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
    expect(THEMES).toEqual(["해수욕", "스노클링", "다이빙", "아이와", "주차 편한"]);
  });
});
