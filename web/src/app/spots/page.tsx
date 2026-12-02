// 목록 + 지도 화면. 왼쪽 카드 목록, 오른쪽 지도 (Airbnb 검색 화면)
// 지역 칩은 Visit Jeju 처럼 제주시·서귀포시로 나눕니다. 조건은 주소(?city=&theme=&q=)에 담아
// 새로고침하거나 주소를 공유해도 같은 결과가 나오게 합니다.
import type { Metadata } from "next";
import { CategoryBar } from "@/components/CategoryBar";
import { SearchBar } from "@/components/SearchBar";
import { SpotMapView } from "@/components/SpotMapView";
import { SpotCard } from "@/components/SpotCard";
import { EmptyState, ErrorState, Notice } from "@/components/States";
import { ThemeChips } from "@/components/ThemeChips";
import { fetchSpots } from "@/lib/api";
import { BRAND } from "@/lib/brand";
import { CITIES, THEMES, filterSpots, firstParam, listHref } from "@/lib/water";

export const metadata: Metadata = { title: "물놀이 명소" };

type Params = { [key: string]: string | string[] | undefined };

export default async function SpotListPage({ searchParams }: { searchParams: Promise<Params> }) {
  const params = await searchParams;
  const filter = { city: firstParam(params.city), theme: firstParam(params.theme), query: firstParam(params.q) };
  const result = await fetchSpots();
  const spots = result.ok ? filterSpots(result.data, filter) : [];

  // 칩을 누르면 그 조건만 바꾸고 나머지 조건은 그대로 둡니다. 선택된 칩을 다시 누르면 풀립니다.
  const cityChips = [
    { label: "전체", href: listHref({ ...filter, city: undefined }), selected: !filter.city },
    ...CITIES.map((city) => ({
      label: city,
      href: listHref({ ...filter, city }),
      selected: filter.city === city,
    })),
  ];
  const themeChips = THEMES.map((theme) => ({
    label: theme,
    href: listHref({ ...filter, theme: filter.theme === theme ? undefined : theme }),
    selected: filter.theme === theme,
  }));

  return (
    <div className="space-y-5">
      {/* key: 주소의 검색어가 바뀌면 검색창도 새 값으로 다시 그립니다. */}
      <div className="mx-auto max-w-2xl">
        <SearchBar key={filter.query ?? ""} defaultValue={filter.query ?? ""} />
      </div>
      <div className="border-b border-line">
        <CategoryBar items={themeChips} />
      </div>
      <div className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-xl font-bold tracking-tight">
          {filter.theme ?? "물놀이 명소"} <span className="text-base font-normal text-muted">{spots.length}곳</span>
        </h1>
        <ThemeChips label="지역" items={cityChips} />
      </div>

      {!result.ok ? (
        <ErrorState title={BRAND.errorTitle} hint={BRAND.errorHint} detail={result.message} />
      ) : (
        <div className="grid gap-8 lg:grid-cols-[1fr_440px]">
          <section aria-label="명소 목록" className="space-y-3">
            {spots.length === 0 ? (
              <EmptyState title={BRAND.emptyTitle} hint={BRAND.emptyHint} resetHref="/spots" />
            ) : (
              <div className="grid gap-x-5 gap-y-8 sm:grid-cols-2 xl:grid-cols-3">
                {spots.map((spot) => (
                  <SpotCard key={spot.id} spot={spot} />
                ))}
              </div>
            )}
          </section>

          {/* 넓은 화면에서는 지도가 오른쪽에 붙어 따라오고, 좁은 화면에서는 목록 아래로 내려갑니다. */}
          <aside aria-label="지도" className="lg:sticky lg:top-24 lg:self-start">
            <SpotMapView spots={spots} className="h-96 lg:h-[520px]" />
            <p className="mt-2 text-xs text-muted">점을 누르면 사진과 이름이 나와요. 마우스 휠(휴대폰은 두 손가락)로 지도를 키우고 줄여요. 지도: OpenStreetMap</p>
          </aside>
        </div>
      )}

      <Notice>{BRAND.sampleNotice}</Notice>
    </div>
  );
}
