// 제주 섬 모양 위에 명소 위치를 점으로 찍는 간단한 지도.
// 지도 라이브러리를 아직 배우기 전이라 SVG 로 그립니다. 점을 누르면 상세 화면으로 갑니다.
import Link from "next/link";
import { MAP_HEIGHT, MAP_WIDTH, coastlinePoints, labelSides, toMapPoint } from "@/lib/jeju-map";
import type { Spot } from "@/lib/types";
import { withCoords } from "@/lib/water";

const MAX_LABELS = 6;

export function JejuMap({ spots: allSpots, selectedId }: { spots: Spot[]; selectedId?: number }) {
  // 좌표가 없는 명소는 지도에 찍지 않습니다.
  const spots = withCoords(allSpots);
  const points = spots.map((spot) => toMapPoint(spot.lat, spot.lng));
  const sides = labelSides(points);
  return (
    <svg
      viewBox={`0 0 ${MAP_WIDTH} ${MAP_HEIGHT}`}
      className="h-auto w-full rounded-card border border-line bg-sea-pale"
      role="img"
      aria-label="제주 물놀이 명소 위치 지도"
    >
      <polygon
        points={coastlinePoints()}
        className="fill-surface stroke-line"
        strokeWidth={0.6}
        strokeLinejoin="round"
      />
      <text x={50} y={33} textAnchor="middle" className="fill-muted" fontSize={2.6}>
        한라산
      </text>
      {spots.map((spot, index) => {
        const { x, y } = points[index];
        const selected = spot.id === selectedId;
        const labelY = sides[index] === "above" ? y - 3 : y + 5;
        // 점이 많으면 이름표가 서로 겹치므로, 선택한 곳만 이름을 쓰고 나머지는 마우스를 올리면 보이게 합니다.
        const showLabel = selected || spots.length <= MAX_LABELS;
        return (
          <Link key={spot.id} href={`/spots/${spot.id}`} aria-label={spot.title}>
            <circle
              cx={x}
              cy={y}
              r={selected ? 2.2 : 1.6}
              className={selected ? "fill-primary stroke-white" : "fill-secondary stroke-white"}
              strokeWidth={0.5}
            >
              <title>{spot.title}</title>
            </circle>
            {showLabel && (
              <text x={x} y={labelY} textAnchor="middle" fontSize={2.4} className="fill-ink font-semibold">
                {spot.title}
              </text>
            )}
          </Link>
        );
      })}
    </svg>
  );
}
