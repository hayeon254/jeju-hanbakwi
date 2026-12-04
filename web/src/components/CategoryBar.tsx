"use client";

// 아이콘 + 이름으로 된 테마 줄. 고른 테마는 아래에 검은 밑줄이 생깁니다. (숙소 예약 사이트의 카테고리 줄 느낌)
// 테마 이름은 lib/water.ts 의 THEMES 와 같아야 하고, 아이콘이 없는 테마는 물결 아이콘을 씁니다.
// 화살표로 넘기려면 스크롤 위치를 알아야 해서 브라우저에서 동작하는 컴포넌트입니다("use client").
import Link from "next/link";
import { Baby, ChevronLeft, ChevronRight, Fish, Mountain, Sailboat, SquareParking, Waves } from "lucide-react";
import { useCallback, useEffect, useRef, useState } from "react";
import { scrollEdges } from "@/lib/scroll";
import { DriveCar, Haenyeo, SnorkelMask, type ThemeIcon } from "./ThemeIcons";

// 스노쿨링·해녀 체험·드라이브는 직접 그린 아이콘(ThemeIcons.tsx)을 씁니다.
const THEME_ICON: Record<string, ThemeIcon> = {
  해수욕: Waves,
  스노쿨링: SnorkelMask,
  아이와: Baby,
  "주차 편한": SquareParking,
  "해녀 체험": Haenyeo,
  "카약·배 체험": Sailboat,
  "낚시 체험": Fish,
  "바다 풍경": Mountain,
  드라이브: DriveCar,
};

export type CategoryItem = { label: string; href: string; selected?: boolean };

/**
 * centered: 아이콘 줄을 가운데에 두고(홈), 줄이 화면보다 길면 양옆 화살표로 넘깁니다.
 * 화면보다 길 때는 앞쪽이 잘리지 않도록 왼쪽부터 놓습니다. 화살표는 더 넘길 곳이 있을 때만 보입니다.
 */
export function CategoryBar({ items, centered = false }: { items: CategoryItem[]; centered?: boolean }) {
  const navRef = useRef<HTMLElement>(null);
  const [edges, setEdges] = useState({ canPrev: false, canNext: false });

  const update = useCallback(() => {
    const nav = navRef.current;
    if (nav) setEdges(scrollEdges(nav.scrollLeft, nav.clientWidth, nav.scrollWidth));
  }, []);

  useEffect(() => {
    if (!centered) return;
    update();
    window.addEventListener("resize", update);
    return () => window.removeEventListener("resize", update);
  }, [centered, update]);

  function move(direction: 1 | -1) {
    const nav = navRef.current;
    if (nav) nav.scrollBy({ left: Math.round(nav.clientWidth * 0.7) * direction, behavior: "smooth" });
  }

  const arrow =
    "absolute top-2 z-10 flex h-8 w-8 items-center justify-center rounded-pill border border-line bg-surface/95 text-ink shadow-[0_2px_6px_rgba(0,0,0,0.15)]";

  return (
    <div className="relative">
      <nav
        ref={navRef}
        onScroll={centered ? update : undefined}
        aria-label="테마로 찾기"
        className="no-scrollbar -mx-4 overflow-x-auto px-4"
      >
        {/* w-max + mx-auto: 줄이 화면보다 짧을 때만 가운데로 옵니다(justify-center 는 넘칠 때 앞쪽이 잘려서 쓰지 않음) */}
        <div className={`flex w-max gap-7 sm:gap-9 ${centered ? "mx-auto" : ""}`}>
          {items.map((item) => {
            const Icon = THEME_ICON[item.label] ?? Waves;
            return (
              <Link
                key={item.label}
                href={item.href}
                aria-current={item.selected ? "true" : undefined}
                className={`flex shrink-0 flex-col items-center gap-1.5 border-b-2 pb-2.5 pt-1 text-xs font-semibold transition-colors ${
                  item.selected ? "border-ink text-ink" : "border-transparent text-muted hover:border-line hover:text-ink"
                }`}
              >
                <Icon size={24} strokeWidth={1.6} aria-hidden="true" />
                {item.label}
              </Link>
            );
          })}
        </div>
      </nav>
      {centered && edges.canPrev && (
        <button type="button" onClick={() => move(-1)} aria-label="앞 카테고리 보기" className={`${arrow} -left-2`}>
          <ChevronLeft size={18} aria-hidden="true" />
        </button>
      )}
      {centered && edges.canNext && (
        <button type="button" onClick={() => move(1)} aria-label="다음 카테고리 보기" className={`${arrow} -right-2`}>
          <ChevronRight size={18} aria-hidden="true" />
        </button>
      )}
    </div>
  );
}
