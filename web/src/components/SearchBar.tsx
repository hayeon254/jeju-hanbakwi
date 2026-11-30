"use client";

// 알약 모양 검색바. 확인(엔터)을 누르면 목록 화면으로 검색어를 넘깁니다.
import { useState } from "react";
import { useRouter } from "next/navigation";
import { Search } from "lucide-react";
import { BRAND } from "@/lib/brand";
import { listHref } from "@/lib/snorkel";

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
      className="flex items-center gap-2 rounded-pill border border-line bg-surface py-1.5 pl-4 pr-1.5 shadow-sm"
    >
      <Search size={18} className="text-muted" aria-hidden="true" />
      <input
        type="search"
        value={text}
        onChange={(event) => setText(event.target.value)}
        placeholder={BRAND.searchPlaceholder}
        aria-label="스노클링 명소 검색"
        className="min-w-0 flex-1 bg-transparent py-1.5 text-sm outline-none placeholder:text-muted"
      />
      <button
        type="submit"
        className="rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary-dark"
      >
        검색
      </button>
    </form>
  );
}
