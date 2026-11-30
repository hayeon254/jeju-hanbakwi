// 결과 없음 · 안내 상자. 화면마다 같은 모양을 쓰려고 따로 뺐습니다.
import { Info, SearchX } from "lucide-react";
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

export function Notice({ children }: { children: React.ReactNode }) {
  return (
    <p className="flex items-start gap-2 rounded-card bg-surface px-4 py-3 text-sm text-muted">
      <Info size={16} className="mt-0.5 shrink-0 text-secondary" aria-hidden="true" />
      <span>{children}</span>
    </p>
  );
}
