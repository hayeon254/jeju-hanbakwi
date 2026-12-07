"use client";
// 관리자 명소 목록. 폰 폭에서도 가로로 밀리지 않게 표 대신 한 줄짜리 카드로 그립니다.
import type { AdminSpot } from "@/lib/types";

type Props = {
  spots: AdminSpot[];
  busyId: number | null;
  onEdit: (spot: AdminSpot) => void;
  onSetHidden: (spot: AdminSpot, hidden: boolean) => void;
};

export function AdminSpotRows({ spots, busyId, onEdit, onSetHidden }: Props) {
  return (
    <ul className="divide-y divide-line rounded-card border border-line bg-surface">
      {spots.map((spot) => (
        <li key={spot.id} className={`flex flex-wrap items-center justify-between gap-3 px-4 py-3 ${spot.hidden ? "bg-sand" : ""}`}>
          <div className="min-w-0">
            <p className="font-semibold">
              <span className="mr-2 text-xs font-normal text-muted">{spot.id}번</span>
              {spot.title}
              {spot.hidden && <span className="ml-2 rounded-pill bg-ink px-2 py-0.5 text-xs font-semibold text-white">숨김</span>}
            </p>
            <p className="truncate text-xs text-muted">
              {spot.category} · {spot.area} · {spot.side || "쪽 없음"} {spot.address && `· ${spot.address}`}
            </p>
          </div>
          <div className="flex shrink-0 gap-2 text-sm">
            <button type="button" onClick={() => onEdit(spot)} className="rounded-pill border border-line px-3 py-1.5 hover:border-ink">
              고치기
            </button>
            <button
              type="button"
              disabled={busyId === spot.id}
              onClick={() => onSetHidden(spot, !spot.hidden)}
              className={`rounded-pill px-3 py-1.5 font-semibold disabled:opacity-50 ${spot.hidden ? "bg-primary text-white hover:bg-primary-dark" : "border border-alert text-alert hover:bg-alert/10"}`}
            >
              {busyId === spot.id ? "바꾸는 중…" : spot.hidden ? "다시 보이기" : "숨기기"}
            </button>
          </div>
        </li>
      ))}
    </ul>
  );
}
