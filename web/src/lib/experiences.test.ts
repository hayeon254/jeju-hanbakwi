import { describe, expect, it } from "vitest";
import { EXPERIENCES, groupByExperience, isExperience, needsLookOnlyNotice } from "./experiences";
import { THEMES } from "./water";

const place = (category: string, theme_tags: string[] = [], activities: string[] = []) => ({ category, theme_tags, activities });

describe("EXPERIENCES", () => {
  it("체험 테마는 모두 서버 테마 목록에 있다", () => {
    for (const kind of EXPERIENCES) expect(THEMES).toContain(kind.theme);
  });
});

describe("isExperience", () => {
  it("물놀이 체험 종류만 체험으로 본다", () => {
    expect(isExperience({ category: "물놀이 체험" })).toBe(true);
    expect(isExperience({ category: "포구" })).toBe(false);
  });
});

describe("groupByExperience", () => {
  it("체험 종류별로 묶고, 여러 체험을 하는 곳은 여러 묶음에 넣는다", () => {
    const hado = { id: 1, theme_tags: ["해녀 체험", "낚시 체험"] };
    const kayak = { id: 2, theme_tags: ["카약·배 체험"] };
    const beach = { id: 3, theme_tags: ["해수욕"] };
    const groups = groupByExperience([hado, kayak, beach]);
    expect(groups.map((g) => g.kind.theme)).toEqual(["해녀 체험", "카약·배 체험", "낚시 체험"]);
    expect(groups.map((g) => g.spots.map((s) => s.id))).toEqual([[1], [2], [1]]);
  });
});

describe("needsLookOnlyNotice", () => {
  it("포구·바위 해안·체험 마을에는 '보기만' 안내를 붙인다", () => {
    expect(needsLookOnlyNotice(place("포구"))).toBe(true);
    expect(needsLookOnlyNotice(place("바위 해안"))).toBe(true);
    expect(needsLookOnlyNotice(place("물놀이 체험"))).toBe(true);
  });

  it("해녀·낚시 테마나 해녀·바릇잡이 활동이 있으면 붙인다", () => {
    expect(needsLookOnlyNotice(place("해변", ["해녀 체험"]))).toBe(true);
    expect(needsLookOnlyNotice(place("해수욕장", [], ["바릇잡이"]))).toBe(true);
  });

  it("일반 해수욕장·계곡에는 붙이지 않는다", () => {
    expect(needsLookOnlyNotice(place("해수욕장", ["해수욕"], ["해수욕"]))).toBe(false);
    expect(needsLookOnlyNotice(place("계곡", ["주차 편한"], ["계곡 물놀이"]))).toBe(false);
  });
});
