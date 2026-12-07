import { describe, expect, it } from "vitest";
import { emptyForm, formFromSpot, formPoint, patchBody, pickedPoint, toBody, toggle, validateForm } from "./spotForm";
import { createBodyFor } from "./adminSave";
import type { AdminSpot } from "./types";

const SPOT: AdminSpot = {
  id: 7, title: "협재해수욕장", category: "해수욕장", area: "제주시", address: "제주시 한림읍 협재리", lat: 33.39, lng: 126.24,
  image_url: "/photos/hyeopjae.jpg", image_credit: "누군가 · CC0", image_source_url: null,
  overview: "설명", one_liner: "한 줄", theme_tags: ["해수욕"], indoor: false,
  coast: "서쪽 해안", level: "beginner", depth: "1m", activities: [], facilities: [], season: "", cautions: [],
  official_beach: true, phone: "", info_url: "", search_count: null,
  has_parking: true, has_toilet: null, has_shower: null, has_store: true, amenity_note: "",
  companions: ["가족과"], purposes: ["해수욕"], side: "서쪽", water_type: "해수",
  hidden: false, updated_at: null,
};

const filled = () => ({ ...emptyForm(), title: "새 해변", category: "해변", area: "제주시", side: "서쪽" });

describe("toBody", () => {
  it("빈 칸은 서버가 '없음'으로 알아듣는 값으로 바꾼다", () => {
    const body = toBody(filled());
    expect(body).toMatchObject({ title: "새 해변", lat: null, lng: null, water_type: null, image_url: null, image_credit: null, has_parking: null, address: "" });
  });

  it("좌표는 숫자, 편의시설 '있음'은 true", () => {
    const body = toBody({ ...filled(), lat: "33.45", lng: "126.3", has_toilet: "true", image_url: " https://x.com/a.jpg " });
    expect(body).toMatchObject({ lat: 33.45, lng: 126.3, has_toilet: true, image_url: "https://x.com/a.jpg" });
  });
});

describe("patchBody", () => {
  it("명소를 그대로 폼에 옮겼다 돌리면 보낼 칸이 없다", () => {
    expect(patchBody(SPOT, formFromSpot(SPOT))).toEqual({});
  });

  it("바꾼 칸만 보낸다", () => {
    const values = { ...formFromSpot(SPOT), one_liner: "새 한 줄", companions: ["가족과", "아이랑"], image_credit: "" };
    expect(patchBody(SPOT, values)).toEqual({ one_liner: "새 한 줄", companions: ["가족과", "아이랑"], image_credit: null });
  });
});

describe("validateForm", () => {
  it("필수 칸과 좌표·사진 주소 모양을 확인한다", () => {
    expect(validateForm(filled())).toBeNull();
    expect(validateForm({ ...filled(), title: " " })).toContain("이름");
    expect(validateForm({ ...filled(), side: "" })).toContain("서쪽");
    expect(validateForm({ ...filled(), lat: "33.4" })).toContain("함께");
    expect(validateForm({ ...filled(), lat: "37.5", lng: "127" })).toContain("위도");
    expect(validateForm({ ...filled(), lat: "abc", lng: "126" })).toContain("위도");
    expect(validateForm({ ...filled(), image_url: "http://x.com/a.jpg" })).toContain("사진 주소");
    expect(validateForm({ ...filled(), image_url: "/photos/new.jpg" })).toBeNull();
    expect(validateForm({ ...filled(), image_source_url: "ftp://x" })).toContain("출처");
  });
});

describe("toggle", () => {
  it("있으면 빼고 없으면 넣는다", () => {
    expect(toggle(["a"], "b")).toEqual(["a", "b"]);
    expect(toggle(["a", "b"], "a")).toEqual(["b"]);
  });
});

describe("createBodyFor (저장할 때 보낼 것)", () => {
  it("입력이 틀리면 보내지 않고 이유를 준다", () => {
    expect(createBodyFor(null, emptyForm())).toEqual({ ok: false, message: "이름을 적어 주세요." });
  });

  it("추가는 전체 본문, 수정은 바뀐 칸만, 바뀐 것이 없으면 안내", () => {
    const added = createBodyFor(null, filled());
    expect(added.ok && added.body.title).toBe("새 해변");
    expect(createBodyFor(SPOT, { ...formFromSpot(SPOT), title: "협재" })).toEqual({ ok: true, body: { title: "협재" } });
    expect(createBodyFor(SPOT, formFromSpot(SPOT))).toEqual({ ok: false, message: "바뀐 내용이 없어요." });
  });
});

describe("지도에서 위치 고르기", () => {
  it("고른 점을 소수 4자리 글자로 바꾼다", () => {
    expect(pickedPoint(33.450912, 126.304711)).toEqual({ lat: "33.4509", lng: "126.3047" });
  });
  it("칸이 비었거나 숫자가 아니면 점을 찍지 않는다", () => {
    expect(formPoint({ lat: "33.4509", lng: "126.3047" })).toEqual([33.4509, 126.3047]);
    expect(formPoint({ lat: "", lng: "126.3" })).toBeNull();
    expect(formPoint({ lat: "abc", lng: "126.3" })).toBeNull();
  });
});
