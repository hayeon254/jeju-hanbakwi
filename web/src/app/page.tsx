// 첫 화면(Airbnb 처럼 검색이 맨 위): 인사 + 검색바 → 테마 칩 → 추천 명소 카드 → 안전 안내 바로가기
import Link from "next/link";
import { LifeBuoy } from "lucide-react";
import { SearchBar } from "@/components/SearchBar";
import { SpotCard } from "@/components/SpotCard";
import { ErrorState, Notice } from "@/components/States";
import { ThemeChips } from "@/components/ThemeChips";
import { fetchSpots } from "@/lib/api";
import { BRAND } from "@/lib/brand";
import { THEMES, listHref } from "@/lib/water";

export default async function HomePage() {
  const result = await fetchSpots();
  // 처음 오는 사람이 많으니 안전 요원이 있는 지정 해수욕장 중 초보도 갈 수 있는 곳을 먼저 보여 줍니다.
  const featured = result.ok
    ? result.data.filter((spot) => spot.official_beach && spot.level === "beginner").slice(0, 3)
    : [];

  return (
    <div className="space-y-8">
      <section className="space-y-4 pt-2">
        <h1 className="text-3xl font-extrabold md:text-4xl">{BRAND.greeting}</h1>
        <p className="text-muted">{BRAND.description}</p>
        <SearchBar />
      </section>

      <section aria-label="테마로 찾기" className="space-y-3">
        <h2 className="text-lg font-bold">테마로 찾기</h2>
        <ThemeChips label="테마" items={THEMES.map((theme) => ({ label: theme, href: listHref({ theme }) }))} />
      </section>

      <section className="space-y-3">
        <div className="flex items-end justify-between">
          <h2 className="text-lg font-bold">처음이라면 해수욕장부터</h2>
          <Link href="/spots" className="text-sm font-semibold text-secondary">
            전체 보기
          </Link>
        </div>
        {result.ok ? (
          <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {featured.map((spot) => (
              <SpotCard key={spot.id} spot={spot} />
            ))}
          </div>
        ) : (
          <ErrorState title={BRAND.errorTitle} hint={BRAND.errorHint} detail={result.message} />
        )}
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
