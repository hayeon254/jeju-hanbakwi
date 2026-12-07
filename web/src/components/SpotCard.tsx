// 명소 카드: 큰 정사각 사진 + 아래에 이름·난이도, 지역·해안, 한 줄 소개 (숙소 예약 사이트의 카드 느낌)
// 테두리 없이 사진 모서리만 둥글게 하고, 사진 위 왼쪽에 "지정 해수욕장"·"체험" 꼬리표를 붙입니다.
import Link from "next/link";
import type { Spot } from "@/lib/types";
import { LEVEL_LABEL, cardBadge, formatCount, formatDistance, isDry, koreaMonth, seasonNote } from "@/lib/water";
import { cardHashtags } from "@/lib/tags";
import { SpotVisual } from "./SpotVisual";

// distanceKm: "가까운 순"으로 볼 때만 넘어오는 내 위치에서의 거리
export function SpotCard({ spot, distanceKm = null }: { spot: Spot; distanceKm?: number | null }) {
  const badge = cardBadge(spot);
  const tags = cardHashtags(spot);
  const season = seasonNote(spot, koreaMonth());
  return (
    <Link href={`/spots/${spot.id}`} className="group block">
      <div className="relative">
        <SpotVisual
          name={spot.title}
          src={spot.image_url}
          credit={spot.image_credit}
          className="aspect-square rounded-card transition-opacity group-hover:opacity-90"
          sizes="(min-width: 1024px) 25vw, (min-width: 640px) 50vw, 100vw"
        />
        {badge && (
          <span className="absolute left-3 top-3 rounded-pill bg-surface/95 px-2.5 py-1 text-xs font-bold text-ink shadow-sm">
            {badge}
          </span>
        )}
      </div>
      <div className="mt-2.5 space-y-0.5 text-sm">
        <div className="flex items-start justify-between gap-2">
          <h3 className="font-semibold">{spot.title}</h3>
          {/* 해안도로는 물에 들어가지 않으니 난이도를 쓰지 않습니다 */}
          {!isDry(spot) && <span className="shrink-0 text-xs font-semibold text-secondary">{LEVEL_LABEL[spot.level]}</span>}
        </div>
        <p className="text-muted">
          {spot.area} · {spot.coast}
          {distanceKm != null && <span className="font-semibold text-ink"> · {formatDistance(distanceKm)}</span>}
        </p>
        <p className="line-clamp-1 text-muted">{spot.one_liner}</p>
        {/* 개장(이용) 철: 철이면 청록 글씨로 "지금 개장 철", 아니면 회색으로 개장 달 */}
        {season && <p className={`text-xs font-semibold ${season.now ? "text-secondary" : "text-muted"}`}>{season.text}</p>}
        {/* 누구랑·뭐할 때 꼬리표 3개까지 (예: #연인과 #친구와 #드라이브) */}
        {tags.length > 0 && <p className="line-clamp-1 pt-0.5 text-xs font-semibold text-secondary">{tags.join(" ")}</p>}
        {spot.search_count != null && (
          <p className="pt-0.5 text-xs text-ink">
            내비 검색 <span className="font-semibold">{formatCount(spot.search_count)}</span>건 (2025)
          </p>
        )}
      </div>
    </Link>
  );
}
