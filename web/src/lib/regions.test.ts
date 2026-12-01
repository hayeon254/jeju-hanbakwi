import { describe, expect, it } from "vitest";
import { REGIONS, groupByRegion, regionOf, shortName } from "./regions";

const at = (area: string, lng: number | null, address = "") => ({ area, lng, address });

describe("regionOf", () => {
  it("제주시를 서부·시내·동부로 나눈다", () => {
    expect(regionOf(at("제주시", 126.3031))).toBe("jeju-west"); // 곽지
    expect(regionOf(at("제주시", 126.4531))).toBe("jeju-city"); // 이호테우
    expect(regionOf(at("제주시", 126.6683))).toBe("jeju-east"); // 함덕
    expect(regionOf(at("제주시", 126.9437))).toBe("jeju-east"); // 우도
  });

  it("서귀포시를 서부·시내·동부로 나눈다", () => {
    expect(regionOf(at("서귀포시", 126.4056))).toBe("seogwipo-west"); // 중문색달
    expect(regionOf(at("서귀포시", 126.582))).toBe("seogwipo-city"); // 돈내코
    expect(regionOf(at("서귀포시", 126.8424))).toBe("seogwipo-east"); // 표선
  });

  it("좌표가 없으면 주소로 짐작한다", () => {
    expect(regionOf(at("서귀포시", null, "제주특별자치도 서귀포시 대포동"))).toBe("seogwipo-west"); // 도리빨
  });
});

describe("groupByRegion", () => {
  it("여섯 지역을 순서대로 돌려주고, 명소를 하나씩만 넣는다", () => {
    const spots = [at("제주시", 126.3), at("서귀포시", 126.84), at("서귀포시", 126.84)];
    const groups = groupByRegion(spots);
    expect(groups.map((g) => g.region.id)).toEqual(REGIONS.map((r) => r.id));
    expect(groups.reduce((sum, g) => sum + g.spots.length, 0)).toBe(spots.length);
    expect(groups.find((g) => g.region.id === "seogwipo-east")?.spots).toHaveLength(2);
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
