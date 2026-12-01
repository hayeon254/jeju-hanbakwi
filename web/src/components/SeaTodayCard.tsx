// 홈의 "오늘의 제주 바다" 카드: 북쪽(제주시)·남쪽(서귀포) 앞바다의 날씨·바람·파도·물때.
// 값은 서버(GET /sea/today)가 Open-Meteo 예보로 만든 참고용입니다. 받지 못하면 공식 사이트 링크로 안내합니다.
import { Cloud, CloudFog, CloudRain, CloudSnow, Sun, Waves, Wind, type LucideIcon } from "lucide-react";
import type { Result } from "@/lib/api";
import { TIDE_LINKS, WEATHER_LINKS } from "@/lib/safety-links";
import type { SeaArea, SeaToday } from "@/lib/types";

const WEATHER_ICON: Record<SeaArea["weather"]["icon"], LucideIcon> = {
  sun: Sun,
  cloud: Cloud,
  rain: CloudRain,
  snow: CloudSnow,
  fog: CloudFog,
};

function Row({ icon: Icon, label, value, sub }: { icon: LucideIcon; label: string; value: string; sub?: string }) {
  return (
    <div className="flex items-start gap-3">
      <Icon size={22} strokeWidth={1.7} className="mt-0.5 shrink-0 text-secondary" aria-hidden="true" />
      <div className="min-w-0">
        <p className="text-xs text-muted">{label}</p>
        <p className="font-semibold">{value}</p>
        {sub && <p className="text-xs text-muted">{sub}</p>}
      </div>
    </div>
  );
}

function AreaPanel({ area }: { area: SeaArea }) {
  return (
    <article className="space-y-4 rounded-card bg-surface/90 p-5">
      <h3 className="font-bold">{area.area}</h3>
      <div className="grid grid-cols-2 gap-4">
        <Row icon={WEATHER_ICON[area.weather.icon] ?? Cloud} label="날씨" value={`${area.weather.label} ${area.weather.temp}°`} />
        <Row
          icon={Wind}
          label="바람"
          value={`${area.wind.direction}풍 ${area.wind.speed}m/s`}
          sub={`${area.wind.level} · 순간 ${area.wind.gust}m/s`}
        />
        <Row icon={Waves} label="파도" value={`${area.wave.height}m`} sub={`${area.wave.level} · 주기 ${area.wave.period}초`} />
      </div>
      {/* 물때는 하루 네 번쯤이라 한 줄을 따로 씁니다. 만조 = 물이 가장 많이 들어온 때, 간조 = 가장 많이 빠진 때 */}
      <div className="space-y-1.5">
        <p className="text-xs text-muted">물때 (대략 · 만조는 물이 가장 높을 때, 간조는 가장 낮을 때)</p>
        <ul className="flex flex-wrap gap-1.5">
          {area.tides.length === 0 && <li className="text-sm">오늘 예보 없음</li>}
          {area.tides.map((tide) => (
            <li
              key={tide.time}
              className={`rounded-pill px-2.5 py-1 text-xs font-semibold ${
                tide.type === "만조" ? "bg-primary text-white" : "border border-line"
              }`}
            >
              {tide.type} {tide.time}
            </li>
          ))}
        </ul>
      </div>
      <p className="rounded-[10px] bg-sea-pale px-3 py-2 text-sm">{area.advice}</p>
    </article>
  );
}

export function SeaTodayCard({ result }: { result: Result<SeaToday> }) {
  return (
    <section aria-label="오늘의 제주 바다" className="space-y-3 rounded-[24px] bg-gradient-to-br from-sea-pale to-surface p-5 md:p-7">
      <div className="flex flex-wrap items-end justify-between gap-2">
        <h2 className="text-xl font-bold tracking-tight">오늘의 제주 바다</h2>
        {result.ok && <p className="text-xs text-muted">{result.data.updated_at.replace("T", " ")} 기준</p>}
      </div>

      {result.ok ? (
        <>
          <div className="grid gap-4 md:grid-cols-2">
            {result.data.areas.map((area) => (
              <AreaPanel key={area.area} area={area} />
            ))}
          </div>
          <p className="text-xs text-muted">
            {result.data.source}. 바다에 들어가기 전에는{" "}
            <a href={TIDE_LINKS[0].href} target="_blank" rel="noreferrer" className="underline">
              {TIDE_LINKS[0].by} {TIDE_LINKS[0].title}
            </a>
            와{" "}
            <a href={WEATHER_LINKS[1].href} target="_blank" rel="noreferrer" className="underline">
              {WEATHER_LINKS[1].by} {WEATHER_LINKS[1].title}
            </a>
            로 꼭 다시 확인하세요.
          </p>
        </>
      ) : (
        // 예보 서버가 멈춰도 홈 화면은 그대로 보이게, 공식 사이트로 안내합니다.
        <p className="text-sm text-muted">
          지금은 바다 예보를 불러오지 못했어요.{" "}
          <a href={WEATHER_LINKS[1].href} target="_blank" rel="noreferrer" className="underline">
            기상청 해상예보
          </a>
          와{" "}
          <a href={TIDE_LINKS[0].href} target="_blank" rel="noreferrer" className="underline">
            국립해양조사원 조석예보
          </a>
          에서 확인해 주세요.
        </p>
      )}
    </section>
  );
}
