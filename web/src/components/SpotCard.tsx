// 명소 카드: 큰 사진 자리 + 이름 + 종류·지역·난이도 + 한 줄 소개 (Airbnb 의 숙소 카드 모양)
import Link from "next/link";
import { LEVEL_LABEL } from "@/lib/water";
import type { Spot } from "@/lib/types";
import { SpotVisual } from "./SpotVisual";

export function SpotCard({ spot }: { spot: Spot }) {
  return (
    <Link
      href={`/spots/${spot.id}`}
      className="group block overflow-hidden rounded-card border border-line bg-surface transition-shadow hover:shadow-md"
    >
      <SpotVisual name={spot.title} src={spot.image_url} credit={spot.image_credit} className="aspect-[4/3]" />
      <div className="space-y-1 p-4">
        <div className="flex items-center justify-between gap-2">
          <h3 className="font-bold group-hover:text-primary">{spot.title}</h3>
          <span className="shrink-0 rounded-pill bg-sea-pale px-2 py-0.5 text-xs font-semibold text-secondary">
            {LEVEL_LABEL[spot.level]}
          </span>
        </div>
        <p className="text-sm text-muted">
          {spot.category} · {spot.area} · {spot.coast}
        </p>
        <p className="line-clamp-2 text-sm">{spot.one_liner}</p>
      </div>
    </Link>
  );
}
