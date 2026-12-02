// 첫 화면: 인사(성산일출봉 새벽 사진) + 검색바 → 테마 아이콘 줄 → 오늘의 제주 바다 → 실제 지도 → 많이 찾는 곳(가로로 넘기기) → 안전 안내 → 체험(맨 아래)
// 배치는 숙소 예약 사이트처럼: 흰 바탕, 큰 사진 카드, 제목 옆 "›" 로 더 보기.
import Image from "next/image";
import Link from "next/link";
import { ChevronRight, Fish, LifeBuoy, Sailboat } from "lucide-react";
import { CardScroller } from "@/components/CardScroller";
import { CategoryBar } from "@/components/CategoryBar";
import { SeaTodayCard } from "@/components/SeaTodayCard";
import { SearchBar } from "@/components/SearchBar";
import { SpotCard } from "@/components/SpotCard";
import { SpotMapView } from "@/components/SpotMapView";
import { Haenyeo, type ThemeIcon } from "@/components/ThemeIcons";
import { ErrorState, Notice } from "@/components/States";
import { fetchSeaToday, fetchSpots } from "@/lib/api";
import { BRAND } from "@/lib/brand";
import { groupByExperience } from "@/lib/experiences";
import { POPULARITY_NOTE, THEMES, byPopularity, listHref, withCoords } from "@/lib/water";

// 체험 종류별 아이콘. 꾸밈이라 화면 읽기 프로그램에서는 숨깁니다.
const EXPERIENCE_ICON: Record<string, ThemeIcon> = {
  "해녀 체험": Haenyeo,
  "카약·배 체험": Sailboat,
  "낚시 체험": Fish,
};

/** 칸 제목 + 오른쪽 "›" 링크 */
function SectionTitle({ title, href, more }: { title: string; href?: string; more?: string }) {
  return (
    <div className="flex items-end justify-between gap-4">
      <h2 className="text-xl font-bold tracking-tight">
        {href ? (
          <Link href={href} className="inline-flex items-center gap-0.5 hover:underline">
            {title}
            <ChevronRight size={20} strokeWidth={2.5} aria-hidden="true" />
          </Link>
        ) : (
          title
        )}
      </h2>
      {href && more && (
        <Link href={href} className="shrink-0 text-sm font-semibold underline underline-offset-4">
          {more}
        </Link>
      )}
    </div>
  );
}

export default async function HomePage() {
  // 명소와 바다 예보를 동시에 받습니다. 하나가 실패해도 다른 하나는 보여 줍니다.
  const [result, sea] = await Promise.all([fetchSpots(), fetchSeaToday()]);
  const spots = result.ok ? result.data : [];
  // 많이 찾는 순서로 10곳. 순서를 정하는 기준은 lib/water.ts 의 byPopularity 에 있습니다.
  const popular = byPopularity(spots).slice(0, 10);
  // 지도 점 번호(좌표가 있는 곳만 1, 2, 3…)를 체험 칸에도 똑같이 붙입니다.
  const numberById = new Map(withCoords(spots).map((spot, index) => [spot.id, index + 1]));

  return (
    <div className="space-y-10">
      {/* 첫 인사는 성산일출봉 새벽 바다 사진 위에. 분홍빛 물빛이 살도록 위쪽만 살짝 어둡게 덮어 글자를 읽기 쉽게 합니다. */}
      <section className="relative overflow-hidden rounded-[28px] bg-primary">
        <Image
          src="/photos/hero-seongsan-dawn.jpg"
          alt=""
          fill
          priority
          sizes="(min-width: 1280px) 1280px, 100vw"
          className="object-cover"
        />
        <div className="absolute inset-0 bg-gradient-to-b from-black/35 via-black/15 to-black/45" aria-hidden="true" />
        <div className="relative mx-auto flex max-w-3xl flex-col items-center gap-4 px-5 pb-12 pt-16 text-center text-white md:pb-16 md:pt-24">
          <p className="rounded-pill bg-white/15 px-3 py-1 text-xs font-semibold backdrop-blur">{BRAND.tagline}</p>
          <h1 className="break-keep text-balance text-3xl font-extrabold tracking-tight drop-shadow md:text-5xl">{BRAND.greeting}</h1>
          {/* 소개 글은 문단마다 한 덩어리로. break-keep: 낱말 중간에서 끊지 않기, text-balance: 줄 길이를 고르게 */}
          <div className="max-w-xl space-y-0.5 text-sm leading-relaxed opacity-95 drop-shadow md:text-base">
            {BRAND.descriptionParagraphs.map((line) => (
              <p key={line} className="break-keep text-balance">
                {line}
              </p>
            ))}
          </div>
          <div className="mt-2 w-full max-w-xl text-left">
            <SearchBar />
          </div>
        </div>
        <a
          href={BRAND.heroPhotoSource}
          target="_blank"
          rel="noreferrer"
          className="absolute bottom-2 right-4 text-[10px] text-white/80 underline-offset-2 hover:underline"
        >
          {BRAND.heroPhotoCredit}
        </a>
      </section>

      {/* 테마 아이콘 줄: 위에 "카테고리" 제목, 제목과 줄 모두 가운데 */}
      <section aria-labelledby="category-title" className="space-y-3">
        <h2 id="category-title" className="text-center text-xl font-bold tracking-tight">
          카테고리
        </h2>
        <CategoryBar centered items={THEMES.map((theme) => ({ label: theme, href: listHref({ theme }) }))} />
      </section>

      <SeaTodayCard result={sea} />

      {result.ok ? (
        <>
          {/* 어디에 있는지 한눈에: 실제 지도(번호 + 짧은 이름) */}
          <section aria-label="명소 위치 지도" className="space-y-4">
            <SectionTitle title="지도에서 보기" href="/spots" more="목록으로 보기" />
            <SpotMapView spots={result.data} numbered className="h-[420px] md:h-[520px]" />
          </section>

          {/* 많이 찾는 곳: 카드를 가로로 넘겨 봅니다(양옆 화살표, 또는 휴대폰에서 손가락으로 밀기) */}
          <section className="space-y-3">
            <SectionTitle title="많이 찾는 곳" href="/spots" more="전체 보기" />
            <p className="text-xs text-muted">{POPULARITY_NOTE}</p>
            <CardScroller label="많이 찾는 곳">
              {popular.map((spot) => (
                <div key={spot.id} className="w-60 shrink-0 snap-start sm:w-64">
                  <SpotCard spot={spot} />
                </div>
              ))}
            </CardScroller>
          </section>
        </>
      ) : (
        <ErrorState title={BRAND.errorTitle} hint={BRAND.errorHint} detail={result.message} />
      )}

      <Link
        href="/safety"
        className="flex items-center gap-4 rounded-card border border-line p-5 transition-shadow hover:shadow-[0_6px_16px_rgba(0,0,0,0.12)]"
      >
        <span className="flex h-12 w-12 shrink-0 items-center justify-center rounded-pill bg-alert/10 text-alert">
          <LifeBuoy size={26} aria-hidden="true" />
        </span>
        <span className="flex-1">
          <span className="block font-bold">들어가기 전에 꼭 읽어 주세요</span>
          <span className="block text-sm text-muted">준비물 · 물때 · 위험한 날씨 · 응급 연락처</span>
        </span>
        <ChevronRight size={20} className="text-muted" aria-hidden="true" />
      </Link>

      {result.ok && (
        // 해녀·카약·배·낚시 체험은 지도에서 주황 점으로, 여기 맨 아래에서 종류별로 따로 설명합니다.
        <section aria-label="체험" className="space-y-4">
          <SectionTitle title="체험" />
          <div className="grid gap-4 md:grid-cols-3">
            {groupByExperience(spots).map(({ kind, spots: group }) => {
              const Icon = EXPERIENCE_ICON[kind.theme] ?? Haenyeo;
              return (
                <article key={kind.theme} className="space-y-3 rounded-card border border-line p-5">
                  <h3 className="flex items-center gap-2 font-bold">
                    <span className="flex h-9 w-9 items-center justify-center rounded-pill bg-experience/10 text-experience">
                      <Icon size={20} aria-hidden="true" />
                    </span>
                    {kind.title}
                    <span className="text-xs font-normal text-muted">{group.length}곳</span>
                  </h3>
                  <p className="text-sm text-muted">{kind.desc}</p>
                  <ul className="flex flex-wrap gap-1.5">
                    {group.map((spot) => (
                      <li key={spot.id}>
                        <Link
                          href={`/spots/${spot.id}`}
                          className="inline-flex items-center gap-1 rounded-pill border border-line px-3 py-1 text-xs font-semibold hover:border-ink"
                        >
                          {numberById.has(spot.id) && <span className="text-experience">{numberById.get(spot.id)}</span>}
                          {spot.title}
                        </Link>
                      </li>
                    ))}
                  </ul>
                  <Link href={listHref({ theme: kind.theme })} className="inline-block text-sm font-semibold underline underline-offset-4">
                    {kind.title}만 보기
                  </Link>
                </article>
              );
            })}
          </div>
          <p className="text-xs text-muted">{BRAND.lookOnlyNotice} 체험은 업체·마을이 정한 장소와 시간에만 해요.</p>
        </section>
      )}

      <Notice>{BRAND.sampleNotice}</Notice>
    </div>
  );
}
