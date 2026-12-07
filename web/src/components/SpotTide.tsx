// 명소 상세의 "오늘 물때". 썰물 때 놀기 좋은 곳(용천수·얕은 해변)이 많아 그날 만조·간조 시각을 함께 보여 줍니다.
// 값은 서버 /sea/today(해수면 예보에서 찾은 대략적인 시각)이고, 정확한 물때는 국립해양조사원 링크로 안내합니다.
import type { Result } from "@/lib/api";
import { TIDE_LINKS } from "@/lib/safety-links";
import { koreaTime, nextTide, seaAreaFor } from "@/lib/tide";
import type { SeaToday, Spot } from "@/lib/types";

export function SpotTide({ spot, result }: { spot: Spot; result: Result<SeaToday> }) {
  const sea = result.ok ? seaAreaFor(spot, result.data.areas) : null;
  const next = sea ? nextTide(sea.tides, koreaTime()) : null;
  return (
    <section aria-label="오늘 물때" className="space-y-2 py-6">
      <h2 className="text-xl font-semibold">오늘 물때</h2>
      {!sea ? (
        // 예보 서버가 꺼져 있어도 상세 화면은 그대로 보이게, 이 칸만 안내로 바꿉니다.
        <p className="text-sm text-muted">지금은 물때 예보를 불러오지 못했어요. 아래 링크에서 확인해 주세요.</p>
      ) : (
        <>
          <p className="text-sm text-muted">
            {sea.area} 기준 · 대략 (만조는 물이 가장 높을 때, 간조는 가장 낮을 때)
          </p>
          {sea.tides.length === 0 ? (
            <p className="text-sm">오늘 예보 없음</p>
          ) : (
            <ul className="flex flex-wrap gap-1.5">
              {sea.tides.map((tide) => (
                <li
                  key={tide.time}
                  className={`rounded-pill px-3 py-1.5 text-sm font-semibold ${tide.type === "만조" ? "bg-primary text-white" : "border border-line"} ${tide === next ? "ring-2 ring-secondary ring-offset-1" : ""}`}
                >
                  {tide.type} {tide.time}
                </li>
              ))}
            </ul>
          )}
          {next && <p className="text-sm font-semibold">다음 물때: {next.type} {next.time}</p>}
        </>
      )}
      <a href={TIDE_LINKS[0].href} target="_blank" rel="noreferrer" className="inline-block text-sm font-semibold underline underline-offset-4">
        {TIDE_LINKS[0].by} {TIDE_LINKS[0].title}에서 정확한 물때 보기
      </a>
    </section>
  );
}
