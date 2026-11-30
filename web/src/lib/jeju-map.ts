// 지도 라이브러리 없이 제주 섬 모양을 그리기 위한 계산.
// 위도·경도를 그림 좌표(가로 100)로 바꿉니다. 경도 1도는 약 93km, 위도 1도는 약 111km 라서
// 같은 비율로 줄여야 섬이 찌그러지지 않습니다.

const WEST = 126.1; // 그림 왼쪽 끝 경도
const NORTH = 33.62; // 그림 위쪽 끝 위도
const KM_PER_LNG = 93;
const KM_PER_LAT = 111;
const MAP_KM_WIDTH = 0.9 * KM_PER_LNG; // 경도 0.9도 폭을 가로 100 으로
const SCALE = 100 / MAP_KM_WIDTH;

export const MAP_WIDTH = 100;
export const MAP_HEIGHT = 62;

export function toMapPoint(lat: number, lng: number): { x: number; y: number } {
  return {
    x: round((lng - WEST) * KM_PER_LNG * SCALE),
    y: round((NORTH - lat) * KM_PER_LAT * SCALE), // 북쪽이 위로 가도록 뒤집기
  };
}

// 해안선을 따라 대충 찍은 점들(시계 방향). 정확한 지도가 아니라 위치 감을 잡는 그림입니다.
const COASTLINE: [lat: number, lng: number][] = [
  [33.52, 126.53], // 제주시
  [33.545, 126.67], // 함덕
  [33.565, 126.76], // 김녕
  [33.51, 126.89], // 종달
  [33.46, 126.945], // 성산
  [33.32, 126.84], // 표선
  [33.27, 126.72], // 남원
  [33.232, 126.56], // 서귀포
  [33.23, 126.41], // 중문
  [33.2, 126.29], // 송악산
  [33.29, 126.16], // 고산
  [33.37, 126.195], // 판포
  [33.41, 126.26], // 한림
  [33.47, 126.33], // 애월
  [33.49, 126.42], // 하귀
];

/** SVG <polygon points="..."> 에 넣을 글자. */
export function coastlinePoints(): string {
  return COASTLINE.map(([lat, lng]) => {
    const { x, y } = toMapPoint(lat, lng);
    return `${x},${y}`;
  }).join(" ");
}

/**
 * 이름표를 점 위에 둘지 아래에 둘지 정합니다. 가까운 두 점(황우지·법환처럼)의 이름표가
 * 겹치지 않게, 왼쪽 이웃이 위에 이름표를 달았으면 이번 것은 아래에 답니다.
 */
export function labelSides(points: { x: number; y: number }[]): ("above" | "below")[] {
  const order = points.map((point, index) => ({ ...point, index })).sort((a, b) => a.x - b.x);
  const sides: ("above" | "below")[] = points.map(() => "above");
  for (let i = 1; i < order.length; i++) {
    const prev = order[i - 1];
    const cur = order[i];
    const close = cur.x - prev.x < 10 && Math.abs(cur.y - prev.y) < 5;
    if (close && sides[prev.index] === "above") sides[cur.index] = "below";
  }
  return sides;
}

function round(value: number) {
  return Math.round(value * 10) / 10;
}
