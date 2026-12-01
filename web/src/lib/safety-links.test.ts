import { describe, expect, it } from "vitest";
import { TIDE_LINKS, WEATHER_LINKS } from "./safety-links";

describe("물때·날씨 바로가기", () => {
  it("물때 링크와 날씨 링크가 모두 있다", () => {
    expect(TIDE_LINKS.length).toBeGreaterThan(0);
    expect(WEATHER_LINKS.length).toBeGreaterThan(0);
  });

  it("모든 주소가 https 이고 제목·출처가 비어 있지 않다", () => {
    for (const link of [...TIDE_LINKS, ...WEATHER_LINKS]) {
      expect(link.href).toMatch(/^https:\/\//);
      expect(link.title.trim()).not.toBe("");
      expect(link.by.trim()).not.toBe("");
    }
  });

  it("물때는 공공 기관(국립해양조사원) 링크가 맨 앞에 온다", () => {
    expect(TIDE_LINKS[0].by).toBe("국립해양조사원");
  });
});
