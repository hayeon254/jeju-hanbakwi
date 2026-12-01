// 불러오는 중 · 결과 없음 · 오류 · 안내 상자. 화면마다 같은 모양을 쓰려고 따로 뺐습니다.
import { CloudOff, Info, SearchX } from "lucide-react";
import Link from "next/link";

export function EmptyState({ title, hint, resetHref }: { title: string; hint: string; resetHref?: string }) {
  return (
    <div className="flex flex-col items-center gap-2 rounded-card border border-dashed border-line bg-surface px-6 py-12 text-center">
      <SearchX size={32} className="text-muted" aria-hidden="true" />
      <p className="font-bold">{title}</p>
      <p className="text-sm text-muted">{hint}</p>
      {resetHref && (
        <Link href={resetHref} className="mt-2 text-sm font-semibold text-secondary underline">
          조건 모두 지우기
        </Link>
      )}
    </div>
  );
}

/** 서버가 꺼져 있거나 오류를 돌려줬을 때. 화면 전체가 죽지 않고 이 상자만 보입니다. */
export function ErrorState({ title, hint, detail }: { title: string; hint: string; detail?: string }) {
  return (
    <div
      role="alert"
      className="flex flex-col items-center gap-2 rounded-card border border-primary/40 bg-surface px-6 py-12 text-center"
    >
      <CloudOff size={32} className="text-primary" aria-hidden="true" />
      <p className="font-bold">{title}</p>
      <p className="text-sm text-muted">{hint}</p>
      {detail && <p className="text-xs text-muted">({detail})</p>}
    </div>
  );
}

/** 불러오는 동안 카드 자리를 회색 상자로 채워 둡니다. */
export function CardSkeletons({ count = 3 }: { count?: number }) {
  return (
    <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3" aria-busy="true" aria-label="불러오는 중">
      {Array.from({ length: count }, (_, index) => (
        <div key={index} className="overflow-hidden rounded-card border border-line bg-surface">
          <div className="aspect-[4/3] animate-pulse bg-line" />
          <div className="space-y-2 p-4">
            <div className="h-4 w-1/2 animate-pulse rounded bg-line" />
            <div className="h-3 w-3/4 animate-pulse rounded bg-line" />
          </div>
        </div>
      ))}
    </div>
  );
}

export function Notice({ children }: { children: React.ReactNode }) {
  return (
    <p className="flex items-start gap-2 rounded-card bg-surface px-4 py-3 text-sm text-muted">
      <Info size={16} className="mt-0.5 shrink-0 text-secondary" aria-hidden="true" />
      <span>{children}</span>
    </p>
  );
}
