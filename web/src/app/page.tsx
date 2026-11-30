// 첫 화면(Airbnb 처럼 검색이 맨 위): 인사 + 검색바 → 필터 칩 → 추천 명소 카드 → 안전 안내 바로가기
import Link from "next/link";
import { LifeBuoy } from "lucide-react";
import { SearchBar } from "@/components/SearchBar";
import { SpotCard } from "@/components/SpotCard";
import { Notice } from "@/components/States";
import { ThemeChips } from "@/components/ThemeChips";
import { BRAND } from "@/lib/brand";
import { TAGS, filterSpots, listHref } from "@/lib/snorkel";
import { SNORKEL_SPOTS } from "@/lib/snorkel-spots";

export default function HomePage() {
  // 처음 오는 사람이 많으니 '초보 추천' 명소를 먼저 보여 줍니다.
  const featured = filterSpots(SNORKEL_SPOTS, { tag: "초보 추천" }).slice(0, 3);

  return (
    <div className="space-y-8">
      <section className="space-y-4 pt-2">
        <h1 className="text-3xl font-extrabold md:text-4xl">{BRAND.greeting}</h1>
        <p className="text-muted">{BRAND.description}</p>
        <SearchBar />
      </section>

      <section aria-label="조건으로 찾기" className="space-y-3">
        <h2 className="text-lg font-bold">조건으로 찾기</h2>
        <ThemeChips label="조건" items={TAGS.map((tag) => ({ label: tag, href: listHref({ tag }) }))} />
      </section>

      <section className="space-y-3">
        <div className="flex items-end justify-between">
          <h2 className="text-lg font-bold">처음이라면 여기부터</h2>
          <Link href="/snorkel" className="text-sm font-semibold text-secondary">
            전체 보기
          </Link>
        </div>
        <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
          {featured.map((spot) => (
            <SpotCard key={spot.id} spot={spot} />
          ))}
        </div>
      </section>

      <Link
        href="/safety"
        className="flex items-center gap-4 rounded-card bg-secondary p-5 text-white hover:opacity-95"
      >
        <LifeBuoy size={36} aria-hidden="true" />
        <div>
          <p className="font-bold">들어가기 전에 꼭 읽어 주세요</p>
          <p className="text-sm opacity-90">준비물 · 물때 · 위험한 날씨 · 응급 연락처</p>
        </div>
      </Link>

      <Notice>{BRAND.sampleNotice}</Notice>
    </div>
  );
}
