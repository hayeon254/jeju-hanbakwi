import { describe, expect, it } from "vitest";
import { MAP_HEIGHT, MAP_WIDTH, coastlinePoints, labelSides, toMapPoint } from "./jeju-map";
import { SNORKEL_SPOTS } from "./snorkel-spots";

describe("toMapPoint", () => {
  it("서쪽은 왼쪽, 동쪽은 오른쪽에 놓인다", () => {
    const west = toMapPoint(33.37, 126.2);
    const east = toMapPoint(33.46, 126.94);
    expect(west.x).toBeLessThan(east.x);
  });

  it("남쪽(서귀포)이 북쪽(제주시)보다 아래에 놓인다", () => {
    expect(toMapPoint(33.24, 126.56).y).toBeGreaterThan(toMapPoint(33.52, 126.53).y);
  });

  it("모든 명소가 그림 안에 들어온다", () => {
    for (const spot of SNORKEL_SPOTS) {
      const { x, y } = toMapPoint(spot.lat, spot.lng);
      expect(x).toBeGreaterThanOrEqual(0);
      expect(x).toBeLessThanOrEqual(MAP_WIDTH);
      expect(y).toBeGreaterThanOrEqual(0);
      expect(y).toBeLessThanOrEqual(MAP_HEIGHT);
    }
  });
});

describe("labelSides", () => {
  it("멀리 떨어진 점은 모두 위", () => {
    expect(labelSides([{ x: 10, y: 30 }, { x: 70, y: 10 }])).toEqual(["above", "above"]);
  });

  it("가까운 두 점은 하나를 아래로 보낸다 (입력 순서와 상관없이)", () => {
    expect(labelSides([{ x: 50, y: 50 }, { x: 45, y: 50 }])).toEqual(["below", "above"]);
  });
});

describe("coastlinePoints", () => {
  it("'x,y' 쌍을 공백으로 이어 준다", () => {
    expect(coastlinePoints()).toMatch(/^[\d.]+,[\d.]+( [\d.]+,[\d.]+)+$/);
  });
});
