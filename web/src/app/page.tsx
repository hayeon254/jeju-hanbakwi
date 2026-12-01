// 첫 화면: 인사 + 검색바 → 테마 칩 → 실제 지도 → 지역별 안내 → 많이 찾는 곳 → 안전 안내 바로가기
import Link from "next/link";
import { LifeBuoy, Waves } from "lucide-react";
import { SearchBar } from "@/components/SearchBar";
import { SpotCard } from "@/components/SpotCard";
import { SpotMapView } from "@/components/SpotMapView";
import { ErrorState, Notice } from "@/components/States";
import { ThemeChips } from "@/components/ThemeChips";
import { fetchSpots } from "@/lib/api";
import { BRAND } from "@/lib/brand";
import { groupByRegion } from "@/lib/regions";
import { POPULARITY_NOTE, THEMES, byPopularity, listHref, withCoords } from "@/lib/water";

export default async function HomePage() {
  const result = await fetchSpots();
  const spots = result.ok ? result.data : [];
  // 많이 찾는 순서로 6곳. 순서를 정하는 기준은 lib/water.ts 의 byPopularity 에 있습니다.
  const popular = byPopularity(spots).slice(0, 6);
  // 지도 점 번호(좌표가 있는 곳만 1, 2, 3…)를 지역별 안내에도 똑같이 붙입니다.
  const numberById = new Map(withCoords(spots).map((spot, index) => [spot.id, index + 1]));

  return (
    <div className="space-y-8">
      {/* 첫 인사는 바다 색 판 위에. 물결 아이콘은 꾸밈이라 화면 읽기 프로그램에서 숨깁니다. */}
      <section className="relative space-y-4 overflow-hidden rounded-card bg-gradient-to-br from-primary via-secondary to-sea p-6 text-white md:p-10">
        <Waves size={160} className="pointer-events-none absolute -bottom-10 -right-6 opacity-15" aria-hidden="true" />
        <h1 className="relative text-3xl font-extrabold md:text-4xl">{BRAND.greeting}</h1>
        <p className="relative opacity-90">{BRAND.description}</p>
        <div className="relative text-ink">
          <SearchBar />
        </div>
      </section>

      <section aria-label="테마로 찾기" className="space-y-3">
        <h2 className="text-lg font-bold">테마로 찾기</h2>
        <ThemeChips label="테마" items={THEMES.map((theme) => ({ label: theme, href: listHref({ theme }) }))} />
      </section>

      {result.ok ? (
        <>
          {/* 어디에 있는지 한눈에: 실제 지도(번호 + 짧은 이름) → 아래에 지역별 안내 */}
          <section aria-label="명소 위치 지도" className="space-y-3">
            <div className="flex items-end justify-between">
              <h2 className="text-lg font-bold">지도에서 보기</h2>
              <Link href="/spots" className="text-sm font-semibold text-secondary">
                목록으로 보기
              </Link>
            </div>
            <SpotMapView spots={result.data} numbered className="h-[420px] md:h-[520px]" />
            <p className="text-xs text-muted">점을 누르면 ‘자세히 보기’가 나와요. 지도: OpenStreetMap · 좌표가 없는 곳(도리빨)은 지도에서 빠져요.</p>
          </section>

          <section aria-label="지역별 안내" className="space-y-3">
            <h2 className="text-lg font-bold">지역별 안내</h2>
            <p className="text-sm text-muted">
              제주는 북쪽 <strong>제주시</strong>와 남쪽 <strong>서귀포시</strong> 둘로 나뉘어요. 여행할 때는 다시 동·서로 나눠 생각하면 편해요.
            </p>
            <div className="grid gap-4 md:grid-cols-2 lg:grid-cols-3">
              {groupByRegion(result.data).map(({ region, spots }) => (
                <article key={region.id} className="space-y-2 rounded-card border border-line bg-surface p-4">
                  <h3 className="font-bold">
                    {region.name} <span className="text-xs font-normal text-muted">{region.towns}</span>
                  </h3>
                  <p className="text-sm">{region.desc}</p>
                  <ul className="flex flex-wrap gap-1.5 pt-1">
                    {spots.map((spot) => (
                      <li key={spot.id}>
                        <Link
                          href={`/spots/${spot.id}`}
                          className="inline-flex items-center gap-1 rounded-pill bg-sea-pale px-2.5 py-1 text-xs font-semibold text-ink hover:text-primary"
                        >
                          {numberById.has(spot.id) && <span className="text-secondary">{numberById.get(spot.id)}</span>}
                          {spot.title}
                        </Link>
                      </li>
                    ))}
                  </ul>
                </article>
              ))}
            </div>
          </section>

          <section className="space-y-3">
            <div className="flex items-end justify-between">
              <h2 className="text-lg font-bold">많이 찾는 곳</h2>
              <Link href="/spots" className="text-sm font-semibold text-secondary">
                전체 보기
              </Link>
            </div>
            <p className="text-xs text-muted">{POPULARITY_NOTE}</p>
            <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
              {popular.map((spot) => (
                <SpotCard key={spot.id} spot={spot} />
              ))}
            </div>
          </section>
        </>
      ) : (
        <ErrorState title={BRAND.errorTitle} hint={BRAND.errorHint} detail={result.message} />
      )}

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
