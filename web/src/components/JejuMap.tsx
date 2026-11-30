// 제주 섬 모양 위에 명소 위치를 점으로 찍는 간단한 지도.
// 지도 라이브러리를 아직 배우기 전이라 SVG 로 그립니다. 점을 누르면 상세 화면으로 갑니다.
import Link from "next/link";
import { MAP_HEIGHT, MAP_WIDTH, coastlinePoints, labelSides, toMapPoint } from "@/lib/jeju-map";
import type { SnorkelSpot } from "@/lib/types";

export function JejuMap({ spots, selectedId }: { spots: SnorkelSpot[]; selectedId?: string }) {
  const points = spots.map((spot) => toMapPoint(spot.lat, spot.lng));
  const sides = labelSides(points);
  return (
    <svg
      viewBox={`0 0 ${MAP_WIDTH} ${MAP_HEIGHT}`}
      className="h-auto w-full rounded-card border border-line bg-sea-pale"
      role="img"
      aria-label="제주 스노클링 명소 위치 지도"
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
        return (
          <Link key={spot.id} href={`/snorkel/${spot.id}`} aria-label={spot.name}>
            <circle cx={x} cy={y} r={selected ? 2.2 : 1.6} className="fill-primary stroke-white" strokeWidth={0.5} />
            <text x={x} y={labelY}textAnchor="middle" fontSize={2.4} className="fill-ink font-semibold">
              {spot.name}
            </text>
          </Link>
        );
      })}
    </svg>
  );
}
