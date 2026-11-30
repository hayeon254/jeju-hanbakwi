// 필터 칩 가로 줄. 칩마다 이동할 주소를 받아 링크로 만듭니다. (Airbnb 의 상단 필터 칩)
import Link from "next/link";
import { chip } from "./ui";

export type ChipItem = { label: string; href: string; selected?: boolean };

export function ThemeChips({ items, label }: { items: ChipItem[]; label: string }) {
  return (
    <div className="no-scrollbar -mx-4 flex gap-2 overflow-x-auto px-4 py-1" role="group" aria-label={label}>
      {items.map((item) => (
        <Link
          key={item.label}
          href={item.href}
          className={chip(Boolean(item.selected))}
          aria-current={item.selected ? "true" : undefined}
        >
          {item.label}
        </Link>
      ))}
    </div>
  );
}
