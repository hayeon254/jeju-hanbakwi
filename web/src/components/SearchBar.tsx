"use client";

// 알약 모양 검색바. 왼쪽에 작은 제목("어디로 갈까요?"), 오른쪽 끝에 동그란 검색 단추.
// 확인(엔터)을 누르면 목록 화면으로 검색어를 넘깁니다.
import { useState } from "react";
import { useRouter } from "next/navigation";
import { Search } from "lucide-react";
import { BRAND } from "@/lib/brand";
import { listHref } from "@/lib/water";

export function SearchBar({ defaultValue = "" }: { defaultValue?: string }) {
  const [text, setText] = useState(defaultValue);
  const router = useRouter();

  return (
    <form
      role="search"
      onSubmit={(event) => {
        event.preventDefault(); // 페이지 전체를 새로고침하지 않고 화면만 바꾸기 위해
        router.push(listHref({ query: text }));
      }}
      className="flex items-center gap-2 rounded-pill border border-line bg-surface py-2 pl-6 pr-2 text-ink shadow-[0_3px_12px_rgba(0,0,0,0.12)]"
    >
      <label className="min-w-0 flex-1">
        <span className="block text-xs font-bold">{BRAND.searchLabel}</span>
        <input
          type="search"
          value={text}
          onChange={(event) => setText(event.target.value)}
          placeholder={BRAND.searchPlaceholder}
          className="w-full bg-transparent text-sm outline-none placeholder:text-muted"
        />
      </label>
      <button
        type="submit"
        aria-label="검색"
        className="flex h-11 w-11 shrink-0 items-center justify-center rounded-pill bg-primary text-white hover:bg-primary-dark"
      >
        <Search size={18} strokeWidth={2.5} aria-hidden="true" />
      </button>
    </form>
  );
}
