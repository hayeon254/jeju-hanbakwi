"use client";

// 카드를 가로로 넘겨 보는 줄 + 양옆 화살표 버튼. (휴대폰에서는 손가락으로 밀어도 됩니다)
// 화살표는 더 넘길 곳이 있을 때만 보입니다. 계산은 lib/scroll.ts 에 있습니다.
import { ChevronLeft, ChevronRight } from "lucide-react";
import { useCallback, useEffect, useRef, useState, type ReactNode } from "react";
import { scrollEdges, scrollStep } from "@/lib/scroll";

type Props = { label: string; children: ReactNode };

export function CardScroller({ label, children }: Props) {
  const rowRef = useRef<HTMLDivElement>(null);
  const [edges, setEdges] = useState({ canPrev: false, canNext: false });

  const update = useCallback(() => {
    const row = rowRef.current;
    if (row) setEdges(scrollEdges(row.scrollLeft, row.clientWidth, row.scrollWidth));
  }, []);

  useEffect(() => {
    update();
    // 창 크기가 바뀌면 한 화면에 보이는 카드 수가 달라지므로 다시 계산합니다.
    window.addEventListener("resize", update);
    return () => window.removeEventListener("resize", update);
  }, [update]);

  function move(direction: 1 | -1) {
    const row = rowRef.current;
    if (row) row.scrollBy({ left: scrollStep(row.clientWidth, direction), behavior: "smooth" });
  }

  // 버튼은 사진 높이의 가운데(카드 폭 w-60=240px 의 정사각 사진 → 위에서 120px)에 둡니다.
  const arrow =
    "absolute top-[120px] z-10 flex h-10 w-10 -translate-y-1/2 items-center justify-center rounded-pill border border-line bg-surface/95 text-ink shadow-[0_2px_8px_rgba(0,0,0,0.18)] transition hover:scale-105 sm:top-[128px]";

  return (
    <div className="relative">
      <div
        ref={rowRef}
        onScroll={update}
        role="region"
        aria-label={`${label} (옆으로 넘기기)`}
        // scroll-px: 스냅이 안쪽 여백(px)을 기준으로 맞춰지게 해서, 첫 카드가 화면 끝에 붙지 않고 처음에 왼쪽 화살표도 숨습니다.
        className="no-scrollbar -mx-4 flex snap-x snap-mandatory scroll-px-4 gap-5 overflow-x-auto px-4 pb-2 md:-mx-8 md:scroll-px-8 md:px-8"
      >
        {children}
      </div>
      {edges.canPrev && (
        <button type="button" onClick={() => move(-1)} aria-label="앞 카드 보기" className={`${arrow} -left-1 md:-left-4`}>
          <ChevronLeft size={20} aria-hidden="true" />
        </button>
      )}
      {edges.canNext && (
        <button type="button" onClick={() => move(1)} aria-label="다음 카드 보기" className={`${arrow} -right-1 md:-right-4`}>
          <ChevronRight size={20} aria-hidden="true" />
        </button>
      )}
    </div>
  );
}
