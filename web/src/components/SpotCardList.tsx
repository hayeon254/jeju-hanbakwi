"use client";
// 명소 카드 목록. 처음엔 20곳만 그리고, "더 보기"를 누를 때마다 20곳씩 더 보여 줍니다.
// 명소는 이미 모두 받아 와서(지도와 칩 거르기에 전체가 필요) 서버를 다시 부르지 않고 보여 주는 개수만 늘립니다.
// 조건이 바뀌면 page.tsx 가 key 를 바꿔 다시 20곳부터 시작합니다.
// "내 위치에서 가까운 순"을 누르면 브라우저가 알려 준 위치로 거리를 재서 다시 늘어놓습니다.
import { useState } from "react";
import { useMyLocation } from "@/hooks/useMyLocation";
import { BRAND } from "@/lib/brand";
import type { Spot } from "@/lib/types";
import { LIST_STEP, nextShown, sortByDistance } from "@/lib/water";
import { SpotCard } from "./SpotCard";

export function SpotCardList({ spots }: { spots: Spot[] }) {
  const [shown, setShown] = useState(LIST_STEP);
  const { state, locate, clear } = useMyLocation();
  const ordered = state.status === "ok" ? sortByDistance(spots, state.here) : spots.map((spot) => ({ spot, km: null }));
  const visible = ordered.slice(0, shown);
  return (
    <>
      <div className="flex flex-wrap items-center gap-2 text-sm">
        <button
          type="button"
          onClick={state.status === "ok" ? clear : locate}
          disabled={state.status === "loading"}
          aria-pressed={state.status === "ok"}
          className={`rounded-pill border px-4 py-1.5 font-semibold ${state.status === "ok" ? "border-ink bg-ink text-surface" : "border-line hover:border-ink"}`}
        >
          {state.status === "ok" ? BRAND.nearOff : BRAND.nearButton}
        </button>
        {state.status === "loading" && <span role="status" className="text-muted">{BRAND.nearLoading}</span>}
        {state.status === "error" && <span role="alert" className="text-alert">{BRAND.nearError}</span>}
      </div>
      <div className="grid gap-x-5 gap-y-8 sm:grid-cols-2 xl:grid-cols-3">
        {visible.map(({ spot, km }) => (
          <SpotCard key={spot.id} spot={spot} distanceKm={km} />
        ))}
      </div>
      {visible.length < spots.length && (
        <div className="flex justify-center pt-4">
          <button
            type="button"
            onClick={() => setShown((n) => nextShown(n, spots.length))}
            className="rounded-pill border border-line px-5 py-2 text-sm font-semibold hover:border-ink"
          >
            {BRAND.moreButton} ({visible.length} / {spots.length})
          </button>
        </div>
      )}
    </>
  );
}
