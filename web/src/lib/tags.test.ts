import { describe, expect, it } from "vitest";
import { cardHashtags, placeLabel, tagGroups } from "./tags";

const drive = { companions: ["연인과", "친구와"], purposes: ["드라이브", "산책"], area: "제주시", side: "서쪽", water_type: null };
const valley = { companions: ["가족과"], purposes: ["계곡"], area: "서귀포시", side: "동쪽", water_type: "담수" as const };

describe("cardHashtags", () => {
  it("누구랑 먼저, 뭐할 때 다음으로 3개까지", () => {
    expect(cardHashtags(drive)).toEqual(["#연인과", "#친구와", "#드라이브"]);
    expect(cardHashtags(valley)).toEqual(["#가족과", "#계곡"]);
  });

  it("꼬리표가 없으면 빈 목록", () => {
    expect(cardHashtags({ ...drive, companions: [], purposes: [] })).toEqual([]);
  });
});

describe("placeLabel", () => {
  it("시와 한라산 기준 쪽", () => {
    expect(placeLabel(drive)).toBe("제주시 · 서쪽");
    expect(placeLabel({ ...drive, side: "" })).toBe("제주시");
  });
});

describe("tagGroups", () => {
  it("물에 들어가는 곳은 물 종류까지", () => {
    expect(tagGroups(valley)).toEqual([
      { label: "누구랑", tags: ["#가족과"] },
      { label: "뭐할 때", tags: ["#계곡"] },
      { label: "위치", tags: ["#서귀포시", "#동쪽"] },
      { label: "물", tags: ["#민물"] },
    ]);
  });

  it("드라이브는 물 칸을 보여 주지 않는다", () => {
    expect(tagGroups(drive).map((group) => group.label)).toEqual(["누구랑", "뭐할 때", "위치"]);
  });
});
