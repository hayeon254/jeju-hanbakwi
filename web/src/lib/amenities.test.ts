import { describe, expect, it } from "vitest";
import { amenityRows, recommendFor } from "./amenities";

describe("amenityRows", () => {
  it("자료에 있으면 '있음', 없으면 '확인 필요' (없다고 단정하지 않음)", () => {
    const rows = amenityRows({ has_parking: true, has_toilet: null, has_shower: true, has_store: null });
    expect(rows.map((r) => [r.label, r.status])).toEqual([
      ["주차장", "있음"],
      ["화장실", "확인 필요"],
      ["샤워시설", "있음"],
      ["편의점·매점", "확인 필요"],
    ]);
  });
});

const base = { level: "beginner" as const, theme_tags: [] as string[], activities: [] as string[], category: "해수욕장", official_beach: false };

describe("recommendFor", () => {
  it("초보 지정 해수욕장 + 아이와 → 가족·처음인 사람", () => {
    const list = recommendFor({ ...base, official_beach: true, theme_tags: ["해수욕", "아이와"] });
    expect(list).toEqual(["아이와 함께 오는 가족", "물놀이가 처음인 사람 (개장 기간엔 안전 요원)"]);
  });

  it("스노쿨링은 난이도에 따라 문구가 다르다", () => {
    expect(recommendFor({ ...base, theme_tags: ["스노쿨링"] })).toContain("스노클링을 처음 해 보는 사람");
    expect(recommendFor({ ...base, level: "intermediate", theme_tags: ["스노쿨링"] })).toContain("수영에 익숙한 스노클러");
  });

  it("체험·계곡·서핑·상급", () => {
    expect(recommendFor({ ...base, theme_tags: ["해녀 체험", "낚시 체험"] })).toEqual([
      "해녀 문화를 직접 체험하고 싶은 사람",
      "낚시·바릇잡이를 해 보고 싶은 가족",
    ]);
    expect(recommendFor({ ...base, category: "계곡" })).toEqual(["한여름 시원한 계곡물을 찾는 사람"]);
    expect(recommendFor({ ...base, activities: ["해수욕", "서핑"] })).toEqual(["파도를 타고 싶은 서퍼"]);
    expect(recommendFor({ ...base, level: "advanced" })).toEqual(["수영에 자신 있는 사람 (구명조끼 필수)"]);
  });

  it("최대 4개까지만", () => {
    const many = recommendFor({
      ...base,
      official_beach: true,
      theme_tags: ["아이와", "스노쿨링", "해녀 체험", "카약·배 체험", "주차 편한"],
    });
    expect(many).toHaveLength(4);
  });
});

describe("recommendFor — 해안 드라이브", () => {
  it("물놀이 규칙 대신 드라이브·노을·야경으로 고른다", () => {
    const drive = { ...base, category: "해안 드라이브", theme_tags: ["바다 드라이브"] };
    expect(recommendFor({ ...drive, activities: ["드라이브", "노을 감상"] })).toEqual([
      "차로 바다를 따라 달리고 싶은 사람",
      "노을을 보러 가는 사람",
    ]);
    expect(recommendFor({ ...drive, activities: ["드라이브", "야경 감상"] })).toContain("밤바다 야경을 보고 싶은 사람");
  });
});
