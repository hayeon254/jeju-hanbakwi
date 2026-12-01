"use client";

// 지도를 "브라우저에서만" 불러오는 얇은 껍데기. (Leaflet 은 서버에서 실행하면 오류가 납니다)
// 화면 파일은 Spot 목록만 넘기면 되고, 좌표가 없는 곳은 여기서 빼고 지도용 모양으로 바꿉니다.
import dynamic from "next/dynamic";
import { shortName } from "@/lib/regions";
import type { Spot } from "@/lib/types";
import { withCoords } from "@/lib/water";

const SpotMap = dynamic(() => import("./SpotMap"), {
  ssr: false,
  loading: () => (
    <div role="status" className="flex h-full min-h-72 items-center justify-center rounded-card bg-sea-pale text-sm text-muted">
      지도를 불러오는 중이에요...
    </div>
  ),
});

type Props = { spots: Spot[]; numbered?: boolean; selectedId?: number; className?: string };

export function SpotMapView({ spots, numbered, selectedId, className = "h-80" }: Props) {
  const mapSpots = withCoords(spots).map((spot) => ({
    id: spot.id,
    title: spot.title,
    label: shortName(spot.title),
    lat: spot.lat,
    lng: spot.lng,
  }));
  return (
    <div role="region" aria-label="제주 물놀이 명소 지도">
      <SpotMap spots={mapSpots} numbered={numbered} selectedId={selectedId} className={className} />
    </div>
  );
}
