"use client";
// 관리자 화면 전체: 로그인 확인 → (관리자면) 찾기 · 보기 조건 · 목록 · 추가/수정 폼 · 쪽 넘기기.
// 관리자인지는 서버가 정합니다. 관리자가 아니면 서버가 403 을 주고, 여기서는 그 안내만 보여 줍니다.
import { useState } from "react";
import { LogIn, LogOut, Plus } from "lucide-react";
import { AdminSpotForm } from "./AdminSpotForm";
import { AdminSpotRows } from "./AdminSpotRows";
import { CardSkeletons, EmptyState, ErrorState, Notice } from "@/components/States";
import { chip } from "@/components/ui";
import { useAdminSpots } from "@/hooks/useAdminSpots";
import { useConsent } from "@/hooks/useConsent";
import { useLogin } from "@/hooks/useLogin";
import type { HiddenFilter } from "@/lib/admin-api";
import { BRAND } from "@/lib/brand";
import type { AdminSpot } from "@/lib/types";

const FILTERS: [HiddenFilter, string][] = [["", "모두"], ["visible", "보이는 곳"], ["hidden", "숨긴 곳"]];

export function AdminPanel() {
  const login = useLogin();
  const consent = useConsent();
  const admin = useAdminSpots(login.token);
  const [draft, setDraft] = useState(""); // 찾기 칸에 쓰는 중인 글자
  const [editing, setEditing] = useState<AdminSpot | "new" | null>(null);

  if (login.loading) return <p className="text-muted">로그인 확인 중…</p>;
  if (!login.configured) return <Notice>{BRAND.chatLoginNotReady}</Notice>;
  if (!login.email) {
    return (
      <div className="space-y-3 rounded-card border border-line bg-surface p-4 text-sm">
        <p>{BRAND.adminLoginPitch}</p>
        <label className="flex items-center gap-2">
          <input type="checkbox" checked={consent.agreed} onChange={(e) => consent.setAgreed(e.target.checked)} />
          {BRAND.chatConsentLabel}
        </label>
        <button
          type="button"
          onClick={login.signIn}
          disabled={!consent.agreed}
          className="inline-flex items-center gap-1 rounded-pill bg-primary px-4 py-2 font-semibold text-white hover:bg-primary-dark disabled:cursor-not-allowed disabled:opacity-50"
        >
          <LogIn size={14} aria-hidden="true" /> {BRAND.chatLoginButton}
        </button>
        {!consent.agreed && <p className="text-xs text-muted">{BRAND.chatConsentNeeded}</p>}
      </div>
    );
  }

  const who = (
    <p className="flex flex-wrap items-center gap-2 text-sm">
      <span className="font-semibold">{login.email}</span>
      <button type="button" onClick={login.signOut} className="inline-flex items-center gap-1 rounded-pill border border-line px-3 py-1 hover:border-ink">
        <LogOut size={14} aria-hidden="true" /> 로그아웃
      </button>
    </p>
  );

  if (admin.status === "forbidden") return <div className="space-y-3">{who}<ErrorState title="관리자만 쓸 수 있어요" hint={BRAND.adminForbidden} /></div>;
  if (admin.status === "login") return <div className="space-y-3">{who}<ErrorState title="다시 로그인해 주세요" hint="로그인 정보가 만료됐어요. 로그아웃한 뒤 다시 로그인해 주세요." /></div>;

  const list = admin.list;
  const lastPage = list ? Math.max(1, Math.ceil(list.total / admin.size)) : 1;

  return (
    <div className="space-y-4">
      {who}
      <form
        role="search"
        onSubmit={(e) => {
          e.preventDefault();
          admin.search(draft);
        }}
        className="flex gap-2"
      >
        <input
          className="w-full rounded-pill border border-line bg-surface px-4 py-2 text-sm focus:border-ink"
          placeholder={BRAND.adminSearchPlaceholder}
          aria-label="명소 찾기"
          maxLength={50}
          value={draft}
          onChange={(e) => setDraft(e.target.value)}
        />
        <button type="submit" className="shrink-0 rounded-pill bg-ink px-4 py-2 text-sm font-semibold text-white">찾기</button>
      </form>

      <div className="flex flex-wrap items-center justify-between gap-2">
        <div className="flex gap-2" role="group" aria-label="보기 조건">
          {FILTERS.map(([value, text]) => (
            <button key={value || "all"} type="button" aria-pressed={admin.hidden === value} onClick={() => admin.changeFilter(value)} className={chip(admin.hidden === value)}>
              {text}
            </button>
          ))}
        </div>
        <button
          type="button"
          onClick={() => setEditing("new")}
          disabled={!admin.meta}
          className="inline-flex items-center gap-1 rounded-pill bg-primary px-4 py-2 text-sm font-semibold text-white hover:bg-primary-dark disabled:opacity-50"
        >
          <Plus size={16} aria-hidden="true" /> 명소 추가
        </button>
      </div>

      {editing && admin.meta && (
        <AdminSpotForm
          key={editing === "new" ? "new" : editing.id}
          original={editing === "new" ? null : editing}
          meta={admin.meta}
          onSave={(values) => admin.save(editing === "new" ? null : editing, values)}
          onClose={() => setEditing(null)}
        />
      )}

      {admin.error && admin.status === "ready" && (
        <p role="alert" className="rounded-lg bg-alert/10 px-3 py-2 text-sm text-alert">{admin.error}</p>
      )}

      {admin.status === "loading" ? (
        <CardSkeletons count={3} />
      ) : admin.status === "error" ? (
        <div className="space-y-2">
          <ErrorState title={BRAND.adminErrorTitle} hint={BRAND.errorHint} detail={admin.error ?? undefined} />
          <button type="button" onClick={admin.reload} className="rounded-pill border border-line px-4 py-2 text-sm hover:border-ink">다시 불러오기</button>
        </div>
      ) : !list || list.items.length === 0 ? (
        <EmptyState title={BRAND.adminEmptyTitle} hint={BRAND.adminEmptyHint} />
      ) : (
        <>
          <p className="text-sm text-muted">
            {admin.q ? `"${admin.q}" 찾은 결과 ` : "전체 "}
            {list.total}곳
          </p>
          <AdminSpotRows spots={list.items} busyId={admin.busyId} onEdit={(spot) => setEditing(spot)} onSetHidden={admin.setHidden} />
          {lastPage > 1 && (
            <nav aria-label="쪽 넘기기" className="flex items-center justify-center gap-3 text-sm">
              <button type="button" disabled={admin.page <= 1} onClick={() => admin.goPage(admin.page - 1)} className="rounded-pill border border-line px-3 py-1.5 disabled:opacity-40">이전</button>
              <span>{admin.page} / {lastPage}</span>
              <button type="button" disabled={admin.page >= lastPage} onClick={() => admin.goPage(admin.page + 1)} className="rounded-pill border border-line px-3 py-1.5 disabled:opacity-40">다음</button>
            </nav>
          )}
        </>
      )}
    </div>
  );
}
