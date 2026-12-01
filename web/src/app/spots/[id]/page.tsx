// 상세 화면. 위쪽(사진 + 핵심 아이콘 요약)은 Airbnb, 아래 기본 정보 칸은 Visit Jeju 를 참고했습니다.
import type { Metadata } from "next";
import Link from "next/link";
import { AlertTriangle, ArrowLeft, CalendarDays, Gauge, LifeBuoy, Waves } from "lucide-react";
import { SpotMapView } from "@/components/SpotMapView";
import { SpotVisual } from "@/components/SpotVisual";
import { EmptyState, ErrorState, Notice } from "@/components/States";
import { fetchSpot } from "@/lib/api";
import { BRAND } from "@/lib/brand";
import { needsLookOnlyNotice } from "@/lib/experiences";
import { LEVEL_LABEL, parseId } from "@/lib/water";

type Props = { params: Promise<{ id: string }> };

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

  const highlights = [
    { icon: Gauge, label: "난이도", value: LEVEL_LABEL[spot.level] },
    { icon: Waves, label: "수심", value: spot.depth || "정보 없음" },
    { icon: LifeBuoy, label: "안전 요원", value: spot.official_beach ? "개장 기간에 있음" : "없음" },
    { icon: CalendarDays, label: "시기", value: spot.season || "정보 없음" },
  ];
  const basicInfo = [
    { label: "종류", value: spot.category },
    { label: "주소", value: spot.address },
    { label: "지역", value: `${spot.area} · ${spot.coast}` },
    { label: "물놀이", value: spot.activities.join(", ") },
    { label: "시설", value: spot.facilities.join(", ") },
    { label: "문의", value: spot.phone },
  ].filter((row) => row.value);

  return (
    <article className="space-y-6">
      <Link href="/spots" className="inline-flex items-center gap-1 text-sm text-muted hover:text-ink">
        <ArrowLeft size={16} aria-hidden="true" /> 목록으로
      </Link>

      <figure className="space-y-1">
        <SpotVisual
          name={spot.title}
          src={spot.image_url}
          credit={spot.image_credit}
          sizes="(min-width: 1152px) 1152px, 100vw"
          className="aspect-[16/9] rounded-card md:aspect-[21/9]"
        />
        {spot.image_source_url && (
          <figcaption className="text-right text-xs text-muted">
            <a href={spot.image_source_url} target="_blank" rel="noreferrer" className="underline">
              사진 원본 · 라이선스 보기 (위키미디어 공용)
            </a>
          </figcaption>
        )}
      </figure>

      <header className="space-y-2">
        <h1 className="text-3xl font-extrabold">{spot.title}</h1>
        <p className="text-muted">{spot.one_liner}</p>
      </header>

      <ul className="grid grid-cols-2 gap-3 md:grid-cols-4">
        {highlights.map(({ icon: Icon, label, value }) => (
          <li key={label} className="flex items-center gap-3 rounded-card border border-line bg-surface p-3">
            <Icon size={22} className="shrink-0 text-secondary" aria-hidden="true" />
            <div>
              <p className="text-xs text-muted">{label}</p>
              <p className="font-semibold">{value}</p>
            </div>
          </li>
        ))}
      </ul>

      <div className="grid gap-6 lg:grid-cols-[1fr_380px]">
        <div className="space-y-6">
          <section className="space-y-2">
            <h2 className="text-lg font-bold">소개</h2>
            <p className="leading-relaxed">{spot.overview}</p>
          </section>

          <section className="space-y-2">
            <h2 className="text-lg font-bold">기본 정보</h2>
            <dl className="divide-y divide-line rounded-card border border-line bg-surface">
              {basicInfo.map(({ label, value }) => (
                <div key={label} className="flex gap-4 px-4 py-3 text-sm">
                  <dt className="w-16 shrink-0 text-muted">{label}</dt>
                  <dd>{value}</dd>
                </div>
              ))}
            </dl>
            {spot.info_url && (
              <a href={spot.info_url} target="_blank" rel="noreferrer" className="text-xs text-muted underline">
                정보 출처 보기
              </a>
            )}
          </section>

          <section className="space-y-2 rounded-card border border-alert/40 bg-surface p-4">
            <h2 className="flex items-center gap-2 text-lg font-bold">
              <AlertTriangle size={20} className="text-alert" aria-hidden="true" /> 안전 정보
            </h2>
            <ul className="list-disc space-y-1 pl-5 text-sm">
              {spot.cautions.map((caution) => (
                <li key={caution}>{caution}</li>
              ))}
            </ul>
            {/* 포구·바위 해안·해녀·낚시 체험처럼 마을 어장이 가까운 곳에만 작게 붙입니다. */}
            {needsLookOnlyNotice(spot) && <p className="text-xs text-muted">※ {BRAND.lookOnlyNotice}</p>}
            <Link href="/safety" className="inline-block text-sm font-semibold text-secondary underline">
              공통 안전 수칙 보기
            </Link>
          </section>
        </div>

        <aside aria-label="위치" className="space-y-2">
          <h2 className="text-lg font-bold">위치</h2>
          {spot.lat != null && spot.lng != null ? (
            <SpotMapView spots={[spot]} selectedId={spot.id} className="h-72" />
          ) : (
            <p className="rounded-card border border-dashed border-line bg-surface p-4 text-sm text-muted">
              공공 자료에 좌표가 없어 지도에 표시하지 않았어요. 주소 안내를 참고해 주세요.
            </p>
          )}
        </aside>
      </div>

      <Notice>{BRAND.sampleNotice}</Notice>
    </article>
  );
}
