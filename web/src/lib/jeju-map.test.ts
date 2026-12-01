import { describe, expect, it } from "vitest";
import { MAP_HEIGHT, MAP_WIDTH, coastlinePoints, labelSides, toMapPoint } from "./jeju-map";

// 서버 seed(supabase/seed_water_spots.sql)에 있는 명소 좌표 가운데 가장 바깥쪽 몇 곳
const SPOT_COORDS: [lat: number, lng: number][] = [
  [33.3654, 126.1996], // 판포포구 (서쪽 끝)
  [33.5577, 126.7563], // 세기알해변 (북동쪽)
  [33.5027, 126.9437], // 우도 산호해변 (동쪽 끝)
  [33.2368, 126.3886], // 논짓물 (남쪽)
  [33.2395, 126.5489], // 황우지해안
];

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
    for (const [lat, lng] of SPOT_COORDS) {
      const { x, y } = toMapPoint(lat, lng);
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
