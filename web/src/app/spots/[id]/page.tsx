// 상세 화면. 위쪽(사진 + 핵심 아이콘 요약)은 Airbnb, 아래 기본 정보 칸은 Visit Jeju 를 참고했습니다.
import type { Metadata } from "next";
import Link from "next/link";
import {
  AlertTriangle,
  ArrowLeft,
  CalendarDays,
  Car,
  Check,
  Gauge,
  LifeBuoy,
  ShowerHead,
  Store,
  Toilet,
  Waves,
  type LucideIcon,
} from "lucide-react";
import { SpotMapView } from "@/components/SpotMapView";
import { SpotVisual } from "@/components/SpotVisual";
import { EmptyState, ErrorState, Notice } from "@/components/States";
import { fetchSeaToday, fetchSpot } from "@/lib/api";
import { SpotTide } from "@/components/SpotTide";
import { amenityRows, recommendFor } from "@/lib/amenities";
import { BRAND } from "@/lib/brand";
import { needsLookOnlyNotice } from "@/lib/experiences";
import { LEVEL_LABEL, isDry, parseId } from "@/lib/water";
import { TripTags } from "@/components/TripTags";

type Props = { params: Promise<{ id: string }> };

const AMENITY_ICON: Record<string, LucideIcon> = { parking: Car, toilet: Toilet, shower: ShowerHead, store: Store };

async function load(params: Props["params"]) {
  const id = parseId((await params).id);
  return id === null ? null : fetchSpot(id);
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const result = await load(params);
  return { title: result?.ok ? result.data.title : BRAND.notFoundTitle };
}

export default async function SpotDetailPage({ params }: Props) {
  const result = await load(params);

  // 번호가 아니거나 서버가 404 면 "없음", 서버가 꺼져 있으면 "오류" 상자를 보여 줍니다.
  if (result === null || (!result.ok && result.status === 404)) {
    return <EmptyState title={BRAND.notFoundTitle} hint="목록에서 다시 골라 주세요." resetHref="/spots" />;
  }
  if (!result.ok) {
    return <ErrorState title={BRAND.errorTitle} hint={BRAND.errorHint} detail={result.message} />;
  }
  const spot = result.data;
  // 물에 들어가지 않는 곳(해안도로·풍경)은 물때가 필요 없어 바다 예보를 부르지 않습니다.
  const sea = isDry(spot) ? null : await fetchSeaToday();

  // 해안도로·바다 풍경은 물에 들어가는 곳이 아니라 난이도·수심·안전 요원 대신 추천 시간만 보여 줍니다.
  const drive = isDry(spot);
  const highlights = drive
    ? [{ icon: CalendarDays, label: "추천 시간", value: spot.season || "정보 없음" }]
    : [
        { icon: Gauge, label: "난이도", value: LEVEL_LABEL[spot.level] },
        { icon: Waves, label: "수심", value: spot.depth || "정보 없음" },
        { icon: LifeBuoy, label: "안전 요원", value: spot.official_beach ? "개장 기간에 있음" : "없음" },
        { icon: CalendarDays, label: "시기", value: spot.season || "정보 없음" },
      ];
  const basicInfo = [
    { label: "종류", value: spot.category },
    { label: "주소", value: spot.address },
    { label: "지역", value: `${spot.area} · ${spot.coast}` },
    { label: drive ? "즐길 거리" : "물놀이", value: spot.activities.join(", ") },
    { label: "시설", value: spot.facilities.join(", ") },
    { label: "문의", value: spot.phone },
  ].filter((row) => row.value);

  return (
    <article className="space-y-6">
      <Link href="/spots" className="inline-flex items-center gap-1 text-sm text-muted hover:text-ink">
        <ArrowLeft size={16} aria-hidden="true" /> 목록으로
      </Link>

      {/* 제목이 사진 위에 오고, 그 아래 큰 사진 (숙소 상세 화면 느낌) */}
      <header className="space-y-1">
        <h1 className="text-2xl font-bold tracking-tight md:text-3xl">{spot.title}</h1>
        <p className="text-sm text-muted">
          {spot.category} · {spot.area} · {spot.coast}
        </p>
        {/* 누구랑 · 뭐할 때 · 위치 · 물을 제목 바로 아래에 두어 "나한테 맞는 곳인지" 먼저 보이게 합니다 */}
        <div className="pt-2">
          <TripTags spot={spot} />
        </div>
      </header>

      <figure className="space-y-1">
        <SpotVisual
          name={spot.title}
          src={spot.image_url}
          credit={spot.image_credit}
          sizes="(min-width: 1280px) 1280px, 100vw"
          className="aspect-[16/9] rounded-[20px] md:aspect-[21/9]"
        />
        {spot.image_source_url && (
          <figcaption className="text-right text-xs text-muted">
            <a href={spot.image_source_url} target="_blank" rel="noreferrer" className="underline">
              사진 원본 보기
            </a>
          </figcaption>
        )}
      </figure>

      <div className="grid gap-10 lg:grid-cols-[1fr_360px]">
        <div className="divide-y divide-line">
          <section className="space-y-1 pb-6">
            <h2 className="text-xl font-semibold">{spot.one_liner}</h2>
          </section>

          {/* 핵심 네 가지: 아이콘 + 이름 + 값 (편의 시설 목록 느낌) */}
          <ul className="grid gap-5 py-6 sm:grid-cols-2">
            {highlights.map(({ icon: Icon, label, value }) => (
              <li key={label} className="flex items-start gap-4">
                <Icon size={26} strokeWidth={1.6} className="mt-0.5 shrink-0" aria-hidden="true" />
                <div>
                  <p className="font-semibold">{label}</p>
                  <p className="text-sm text-muted">{value}</p>
                </div>
              </li>
            ))}
          </ul>

          {/* 편의시설: 공공 관광 정보에 있다고 적힌 것만 "있음". 없다고 단정하지 않고 "확인 필요"로 둡니다. */}
          <section className="space-y-3 py-6">
            <h2 className="text-xl font-semibold">편의시설</h2>
            <ul className="grid grid-cols-2 gap-3 sm:grid-cols-4">
              {amenityRows(spot).map(({ key, label, status }) => {
                const Icon = AMENITY_ICON[key];
                const ok = status === "있음";
                return (
                  <li
                    key={key}
                    className={`flex flex-col items-center gap-1.5 rounded-card border p-4 text-center ${
                      ok ? "border-line" : "border-dashed border-line text-muted"
                    }`}
                  >
                    <Icon size={26} strokeWidth={1.6} aria-hidden="true" />
                    <span className="text-sm font-semibold">{label}</span>
                    <span className={`text-xs ${ok ? "font-semibold text-secondary" : ""}`}>{status}</span>
                  </li>
                );
              })}
            </ul>
            {spot.amenity_note && <p className="text-sm text-muted">※ {spot.amenity_note}</p>}
            <p className="text-xs text-muted">공공 관광 정보(TourAPI)에 적힌 것만 ‘있음’으로 표시했어요. ‘확인 필요’는 없다는 뜻이 아니에요.</p>
          </section>

          {recommendFor(spot).length > 0 && (
            <section className="space-y-3 py-6">
              <h2 className="text-xl font-semibold">이런 분께 추천해요</h2>
              <ul className="flex flex-wrap gap-2">
                {recommendFor(spot).map((who) => (
                  <li key={who} className="inline-flex items-center gap-1.5 rounded-pill bg-sea-pale px-3.5 py-2 text-sm font-medium">
                    <Check size={16} className="text-secondary" aria-hidden="true" />
                    {who}
                  </li>
                ))}
              </ul>
            </section>
          )}

          <section className="space-y-2 py-6">
            <h2 className="text-xl font-semibold">소개</h2>
            <p className="leading-relaxed">{spot.overview}</p>
          </section>

          <section className="space-y-2 py-6">
            <h2 className="flex items-center gap-2 text-xl font-semibold">
              <AlertTriangle size={22} className="text-alert" aria-hidden="true" /> 안전 정보
            </h2>
            <ul className="list-disc space-y-1 pl-5">
              {spot.cautions.map((caution) => (
                <li key={caution}>{caution}</li>
              ))}
            </ul>
            {/* 포구·바위 해안·해녀·낚시 체험처럼 마을 어장이 가까운 곳에만 작게 붙입니다. */}
            {needsLookOnlyNotice(spot) && <p className="text-xs text-muted">※ {BRAND.lookOnlyNotice}</p>}
            <Link href="/safety" className="inline-block text-sm font-semibold underline underline-offset-4">
              공통 안전 수칙 보기
            </Link>
          </section>

          {sea && <SpotTide spot={spot} result={sea} />}

          <section aria-label="위치" className="space-y-3 py-6">
            <h2 className="text-xl font-semibold">위치</h2>
            <p className="text-sm text-muted">{spot.address}</p>
            {spot.lat != null && spot.lng != null ? (
              <SpotMapView spots={[spot]} selectedId={spot.id} className="h-80" />
            ) : (
              <p className="rounded-card border border-dashed border-line p-4 text-sm text-muted">
                공공 자료에 좌표가 없어 지도에 표시하지 않았어요. 주소 안내를 참고해 주세요.
              </p>
            )}
          </section>
        </div>

        {/* 오른쪽에 붙어 따라오는 정보 카드 (예약 상자 자리) */}
        <aside aria-label="기본 정보" className="lg:sticky lg:top-24 lg:self-start">
          <div className="space-y-4 rounded-card border border-line p-6 shadow-[0_6px_16px_rgba(0,0,0,0.12)]">
            <h2 className="text-lg font-semibold">기본 정보</h2>
            <dl className="space-y-2 text-sm">
              {basicInfo.map(({ label, value }) => (
                <div key={label} className="flex gap-3">
                  <dt className="w-14 shrink-0 text-muted">{label}</dt>
                  <dd>{value}</dd>
                </div>
              ))}
            </dl>
            {spot.phone && (
              <a
                href={`tel:${spot.phone}`}
                className="block rounded-[10px] bg-primary py-3 text-center font-semibold text-white hover:bg-primary-dark"
              >
                전화로 문의하기
              </a>
            )}
            {spot.info_url && (
              <a
                href={spot.info_url}
                target="_blank"
                rel="noreferrer"
                className="block rounded-[10px] border border-ink py-3 text-center text-sm font-semibold hover:bg-sand"
              >
                정보 출처 보기 (공공 관광 정보)
              </a>
            )}
          </div>
        </aside>
      </div>

      <Notice>{BRAND.sampleNotice}</Notice>
    </article>
  );
}
