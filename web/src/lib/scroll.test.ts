import { describe, expect, it } from "vitest";
import { scrollEdges, scrollStep } from "./scroll";

describe("scrollEdges", () => {
  it("맨 앞에서는 뒤로만 넘길 수 있다", () => {
    expect(scrollEdges(0, 300, 1000)).toEqual({ canPrev: false, canNext: true });
  });
  it("가운데에서는 양쪽 모두 된다", () => {
    expect(scrollEdges(300, 300, 1000)).toEqual({ canPrev: true, canNext: true });
  });
  it("맨 끝(소수점 오차 포함)에서는 앞으로만 된다", () => {
    expect(scrollEdges(699.5, 300, 1000)).toEqual({ canPrev: true, canNext: false });
  });
  it("카드가 한 화면에 다 들어가면 화살표가 필요 없다", () => {
    expect(scrollEdges(0, 1000, 1000)).toEqual({ canPrev: false, canNext: false });
  });
});

describe("scrollStep", () => {
  it("보이는 폭의 80% 만큼, 방향에 따라 부호가 바뀐다", () => {
    expect(scrollStep(375, 1)).toBe(300);
    expect(scrollStep(375, -1)).toBe(-300);
  });
});
