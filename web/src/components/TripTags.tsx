// 상세 화면의 여행 꼬리표: "누구랑 #연인과 #친구와" 처럼 묶음마다 한 줄.
// 누구랑은 물빛 바탕, 나머지는 옅은 회색 바탕으로 나눠 한눈에 구분되게 합니다.
import type { Spot } from "@/lib/types";
import { tagGroups } from "@/lib/tags";

export function TripTags({ spot }: { spot: Spot }) {
  const groups = tagGroups(spot);
  if (groups.length === 0) return null;
  return (
    <dl className="space-y-2" aria-label="여행 꼬리표">
      {groups.map(({ label, tags }) => (
        <div key={label} className="flex flex-wrap items-center gap-1.5">
          <dt className="w-14 shrink-0 text-xs font-semibold text-muted">{label}</dt>
          {tags.map((tag) => (
            <dd
              key={tag}
              className={`rounded-pill px-3 py-1 text-sm font-medium ${label === "누구랑" ? "bg-sea-pale text-primary" : "bg-sand text-ink"}`}
            >
              {tag}
            </dd>
          ))}
        </div>
      ))}
    </dl>
  );
}
