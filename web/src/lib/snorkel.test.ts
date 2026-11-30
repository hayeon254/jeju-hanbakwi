import { describe, expect, it } from "vitest";
import { filterSpots, findSpot, firstParam, listHref } from "./snorkel";
import { SNORKEL_SPOTS } from "./snorkel-spots";

describe("filterSpots", () => {
  it("조건이 없으면 모두 돌려준다", () => {
    expect(filterSpots(SNORKEL_SPOTS, {})).toHaveLength(SNORKEL_SPOTS.length);
  });

  it("지역으로 거른다", () => {
    const result = filterSpots(SNORKEL_SPOTS, { city: "서귀포시" });
    expect(result.length).toBeGreaterThan(0);
    expect(result.every((spot) => spot.city === "서귀포시")).toBe(true);
  });

  it("태그와 지역을 함께 만족해야 한다", () => {
    const result = filterSpots(SNORKEL_SPOTS, { city: "제주시", tag: "아이와" });
    expect(result.map((spot) => spot.id).sort()).toEqual(["panpo", "segial"]);
  });

  it("검색어는 볼거리와 주소에서도 찾는다", () => {
    expect(filterSpots(SNORKEL_SPOTS, { query: "열대어" }).map((s) => s.id)).toEqual(["hwangwooji"]);
    expect(filterSpots(SNORKEL_SPOTS, { query: " 한경면 " }).map((s) => s.id)).toEqual(["panpo"]);
  });

  it("맞는 곳이 없으면 빈 배열", () => {
    expect(filterSpots(SNORKEL_SPOTS, { query: "없는곳" })).toEqual([]);
  });
});

describe("findSpot", () => {
  it("id 로 찾고, 없으면 undefined", () => {
    expect(findSpot(SNORKEL_SPOTS, "panpo")?.name).toBe("판포포구");
    expect(findSpot(SNORKEL_SPOTS, "nope")).toBeUndefined();
  });
});

describe("firstParam · listHref", () => {
  it("여러 값이면 첫 번째를 쓴다", () => {
    expect(firstParam(["a", "b"])).toBe("a");
    expect(firstParam(undefined)).toBeUndefined();
  });

  it("빈 조건은 주소에 넣지 않는다", () => {
    expect(listHref({})).toBe("/snorkel");
    expect(listHref({ city: "제주시", query: "  " })).toBe("/snorkel?city=%EC%A0%9C%EC%A3%BC%EC%8B%9C");
    expect(listHref({ tag: "아이와", query: "판포" })).toContain("q=");
  });
});

describe("임시 자료", () => {
  it("id 가 겹치지 않는다", () => {
    const ids = SNORKEL_SPOTS.map((spot) => spot.id);
    expect(new Set(ids).size).toBe(ids.length);
  });
});
