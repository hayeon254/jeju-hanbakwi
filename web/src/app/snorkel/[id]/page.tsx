// 상세 화면. 위쪽(사진 묶음 + 핵심 아이콘 요약)은 Airbnb, 아래 기본 정보 칸은 Visit Jeju 를 참고했습니다.
import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { AlertTriangle, ArrowLeft, CalendarDays, Fish, Gauge, Waves } from "lucide-react";
import { JejuMap } from "@/components/JejuMap";
import { SpotVisual } from "@/components/SpotVisual";
import { Notice } from "@/components/States";
import { BRAND } from "@/lib/brand";
import { LEVEL_LABEL, findSpot } from "@/lib/snorkel";
import { SNORKEL_SPOTS } from "@/lib/snorkel-spots";

type Props = { params: Promise<{ id: string }> };

// 명소가 몇 곳뿐이라 빌드할 때 상세 화면을 미리 만들어 둡니다.
export function generateStaticParams() {
  return SNORKEL_SPOTS.map((spot) => ({ id: spot.id }));
}

export async function generateMetadata({ params }: Props): Promise<Metadata> {
  const spot = findSpot(SNORKEL_SPOTS, (await params).id);
  return { title: spot?.name ?? "명소를 찾을 수 없어요" };
}

export default async function SnorkelDetailPage({ params }: Props) {
  const spot = findSpot(SNORKEL_SPOTS, (await params).id);
  if (!spot) notFound();

  const highlights = [
    { icon: Gauge, label: "난이도", value: LEVEL_LABEL[spot.level] },
    { icon: Waves, label: "수심", value: spot.depth },
    { icon: Fish, label: "볼거리", value: spot.sights[0] },
    { icon: CalendarDays, label: "추천 시기", value: spot.season },
  ];
  const basicInfo = [
    { label: "주소", value: spot.address },
    { label: "지역", value: `${spot.city} · ${spot.area}` },
    { label: "시설", value: spot.facilities.join(", ") },
    { label: "볼거리", value: spot.sights.join(", ") },
  ];

  return (
    <article className="space-y-6">
      <Link href="/snorkel" className="inline-flex items-center gap-1 text-sm text-muted hover:text-ink">
        <ArrowLeft size={16} aria-hidden="true" /> 목록으로
      </Link>

      {/* 사진 묶음: 큰 사진 하나 + 작은 사진 둘 (사진이 생기기 전까지는 자리만) */}
      <div className="grid gap-2 overflow-hidden rounded-card md:grid-cols-[2fr_1fr]">
        <SpotVisual name={spot.name} className="aspect-[16/9] md:aspect-auto md:min-h-72" />
        <div className="hidden gap-2 md:grid">
          <SpotVisual name={`${spot.name} 물속`} className="min-h-36" />
          <SpotVisual name={`${spot.name} 주변`} className="min-h-36" />
        </div>
      </div>

      <header className="space-y-2">
        <h1 className="text-3xl font-extrabold">{spot.name}</h1>
        <p className="text-muted">{spot.summary}</p>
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
            <p className="leading-relaxed">{spot.description}</p>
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
          </section>

          <section className="space-y-2 rounded-card border border-primary/40 bg-surface p-4">
            <h2 className="flex items-center gap-2 text-lg font-bold">
              <AlertTriangle size={20} className="text-primary" aria-hidden="true" /> 안전 정보
            </h2>
            <ul className="list-disc space-y-1 pl-5 text-sm">
              {spot.cautions.map((caution) => (
                <li key={caution}>{caution}</li>
              ))}
            </ul>
            <Link href="/safety" className="inline-block text-sm font-semibold text-secondary underline">
              공통 안전 수칙 보기
            </Link>
          </section>
        </div>

        <aside aria-label="위치" className="space-y-2">
          <h2 className="text-lg font-bold">위치</h2>
          <JejuMap spots={SNORKEL_SPOTS} selectedId={spot.id} />
        </aside>
      </div>

      <Notice>{BRAND.sampleNotice}</Notice>
    </article>
  );
}
