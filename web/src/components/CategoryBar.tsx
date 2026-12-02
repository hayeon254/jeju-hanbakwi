// 아이콘 + 이름으로 된 테마 줄. 고른 테마는 아래에 검은 밑줄이 생깁니다. (숙소 예약 사이트의 카테고리 줄 느낌)
// 테마 이름은 lib/water.ts 의 THEMES 와 같아야 하고, 아이콘이 없는 테마는 물결 아이콘을 씁니다.
import Link from "next/link";
import { Baby, Car, Fish, Sailboat, SquareParking, Waves } from "lucide-react";
import { Haenyeo, SnorkelMask, type ThemeIcon } from "./ThemeIcons";

// 스노쿨링·해녀 체험은 lucide 에 맞는 그림이 없어 직접 그린 아이콘(ThemeIcons.tsx)을 씁니다.
const THEME_ICON: Record<string, ThemeIcon> = {
  해수욕: Waves,
  스노쿨링: SnorkelMask,
  아이와: Baby,
  "주차 편한": SquareParking,
  "해녀 체험": Haenyeo,
  "카약·배 체험": Sailboat,
  "낚시 체험": Fish,
  "바다 드라이브": Car,
};

export type CategoryItem = { label: string; href: string; selected?: boolean };

export function CategoryBar({ items }: { items: CategoryItem[] }) {
  return (
    <nav aria-label="테마로 찾기" className="no-scrollbar -mx-4 flex gap-7 overflow-x-auto px-4 sm:gap-9">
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
    </nav>
  );
}
