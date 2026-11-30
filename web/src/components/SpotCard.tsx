// 명소 카드: 큰 사진 자리 + 이름 + 지역·난이도 + 한 줄 소개 (Airbnb 의 숙소 카드 모양)
import Link from "next/link";
import { LEVEL_LABEL } from "@/lib/snorkel";
import type { SnorkelSpot } from "@/lib/types";
import { SpotVisual } from "./SpotVisual";

export function SpotCard({ spot }: { spot: SnorkelSpot }) {
  return (
    <Link
      href={`/snorkel/${spot.id}`}
      className="group block overflow-hidden rounded-card border border-line bg-surface transition-shadow hover:shadow-md"
    >
      <SpotVisual name={spot.name} className="aspect-[4/3]" />
      <div className="space-y-1 p-4">
        <div className="flex items-center justify-between gap-2">
          <h3 className="font-bold group-hover:text-primary">{spot.name}</h3>
          <span className="shrink-0 rounded-pill bg-sand px-2 py-0.5 text-xs font-semibold text-secondary">
            {LEVEL_LABEL[spot.level]}
          </span>
        </div>
        <p className="text-sm text-muted">
          {spot.city} · {spot.area} · 수심 {spot.depth}
        </p>
        <p className="line-clamp-2 text-sm">{spot.summary}</p>
      </div>
    </Link>
  );
}
