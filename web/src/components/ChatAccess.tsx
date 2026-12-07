"use client";
// 윤슬 도우미 위쪽 막대: 로그인 상태 · 남은 무료 횟수 · 내 Gemini 키 넣기.
// 상태는 부모(ChatBox)가 훅에서 받아 넘겨 주고, 여기서는 그리기와 입력만 합니다.
// 로그인(회원 가입) 전 필수 동의만은 이 막대 안에서 끝나는 일이라 useConsent 를 여기서 씁니다.
import { useState } from "react";
import Link from "next/link";
import { KeyRound, LogIn, LogOut } from "lucide-react";
import { useConsent } from "@/hooks/useConsent";
import { BRAND } from "@/lib/brand";
import { usageLabel } from "@/lib/chat";
import type { SaveResult } from "@/lib/aiKey";
import type { ChatUsage } from "@/lib/types";

type Props = {
  login: { configured: boolean; loading: boolean; email: string | null; signIn: () => void; signOut: () => void };
  aiKey: { masked: string | null; save: (raw: string, remember: boolean) => SaveResult; clear: () => void };
  usage: ChatUsage | null;
};

export function ChatAccess({ login, aiKey, usage }: Props) {
  const [open, setOpen] = useState(false);
  const [draft, setDraft] = useState("");
  const [remember, setRemember] = useState(true); // 예전처럼 "계속 저장"이 기본. 공용 PC 면 풀게 안내합니다
  const [message, setMessage] = useState<string | null>(null);
  const [consentError, setConsentError] = useState(false);
  const consent = useConsent();
  const loggedIn = login.email !== null;
  const showConsent = login.configured && !login.loading && !loggedIn;
  const label = usageLabel(usage, aiKey.masked !== null, loggedIn);

  function saveDraft() {
    const result = aiKey.save(draft, remember);
    const saved = remember ? "저장했어요. 다음 질문부터 내 키로 물어봐요." : "이 탭을 닫을 때까지만 내 키로 물어봐요.";
    setMessage(result.ok ? saved : result.message);
    if (result.ok) setDraft(""); // 넣은 키를 입력 칸에 남겨 두지 않습니다
  }

  return (
    <section aria-label="AI 이용" className="space-y-3 rounded-card border border-line bg-surface p-4 text-sm">
      <div className="flex flex-wrap items-center justify-between gap-2">
        {login.loading ? (
          <p className="text-muted">로그인 확인 중…</p>
        ) : !login.configured ? (
          <p className="text-muted">{BRAND.chatLoginNotReady}</p>
        ) : loggedIn ? (
          <p>
            <span className="font-semibold">{login.email}</span>
            {label && <span className="ml-2 rounded-pill bg-sea-pale px-2.5 py-0.5 font-semibold text-primary">{label}</span>}
          </p>
        ) : label ? (
          <p>
            <span className="rounded-pill bg-sea-pale px-2.5 py-0.5 font-semibold text-primary">{label}</span>
          </p>
        ) : (
          <p className="text-muted">{BRAND.chatLoginPitch}</p>
        )}

        <div className="flex gap-2">
          {login.configured && !login.loading && (
            loggedIn ? (
              <button type="button" onClick={login.signOut} className="inline-flex items-center gap-1 rounded-pill border border-line px-3 py-1.5 hover:border-ink">
                <LogOut size={14} aria-hidden="true" /> 로그아웃
              </button>
            ) : (
              <button
                type="button"
                onClick={login.signIn}
                disabled={!consent.agreed}
                className="inline-flex items-center gap-1 rounded-pill bg-primary px-3 py-1.5 font-semibold text-white hover:bg-primary-dark disabled:cursor-not-allowed disabled:opacity-50"
              >
                <LogIn size={14} aria-hidden="true" /> {BRAND.chatLoginButton}
              </button>
            )
          )}
          <button
            type="button"
            onClick={() => setOpen(!open)}
            aria-expanded={open}
            className="inline-flex items-center gap-1 rounded-pill border border-line px-3 py-1.5 hover:border-ink"
          >
            <KeyRound size={14} aria-hidden="true" /> {BRAND.chatKeyTitle}
            {aiKey.masked && <span className="text-muted">({aiKey.masked})</span>}
          </button>
        </div>
      </div>

      {showConsent && (
        <div className="flex flex-wrap items-center gap-x-3 gap-y-1 border-t border-line pt-3">
          <label className="inline-flex cursor-pointer items-center gap-2">
            <input
              type="checkbox"
              checked={consent.agreed}
              onChange={(e) => {
                setConsentError(!consent.setAgreed(e.target.checked));
              }}
              className="size-4 accent-primary"
            />
            {BRAND.chatConsentLabel}
          </label>
          <Link href="/privacy" className="font-semibold text-secondary underline">
            내용 보기
          </Link>
          {consentError ? (
            <span className="text-alert">이 브라우저에 동의를 저장할 수 없어요. 사생활 보호 창이면 일반 창에서 열어 주세요.</span>
          ) : (
            !consent.agreed && <span className="text-muted">{BRAND.chatConsentNeeded}</span>
          )}
        </div>
      )}

      {open && (
        <div className="space-y-2 border-t border-line pt-3">
          <p className="text-muted">
            {BRAND.chatKeyHelp}{" "}
            <a href={BRAND.chatKeyLink} target="_blank" rel="noreferrer" className="font-semibold text-secondary underline">
              키 받으러 가기
            </a>
          </p>
          {aiKey.masked ? (
            <p className="flex items-center gap-2">
              저장한 키 <span className="font-mono">{aiKey.masked}</span>
              <button
                type="button"
                onClick={() => {
                  aiKey.clear();
                  setMessage("이 브라우저에서 키를 지웠어요.");
                }}
                className="font-semibold text-secondary underline"
              >
                지우기
              </button>
            </p>
          ) : (
            <form
              onSubmit={(event) => {
                event.preventDefault();
                saveDraft();
              }}
              className="flex gap-2"
            >
              <label htmlFor="gemini-key" className="sr-only">
                Gemini 키
              </label>
              {/* password: 옆 사람이 화면으로 키를 보지 않게 가립니다 */}
              <input
                id="gemini-key"
                type="password"
                value={draft}
                onChange={(event) => setDraft(event.target.value)}
                placeholder="AI Studio 에서 받은 키 붙여 넣기"
                autoComplete="off"
                className="min-w-0 flex-1 rounded-pill border border-line bg-surface px-4 py-2 outline-none focus:border-primary"
              />
              <button type="submit" disabled={!draft.trim()} className="shrink-0 rounded-pill bg-primary px-4 py-2 font-semibold text-white disabled:opacity-40">
                저장
              </button>
            </form>
          )}
          {!aiKey.masked && (
            <>
              <label className="inline-flex cursor-pointer items-center gap-2">
                <input type="checkbox" checked={remember} onChange={(e) => setRemember(e.target.checked)} className="size-4 accent-primary" />
                {BRAND.chatKeyRemember}
              </label>
              <p className="text-muted">{BRAND.chatKeySharedPc}</p>
            </>
          )}
          {message && (
            <p role="status" className="text-muted">
              {message}
            </p>
          )}
        </div>
      )}
    </section>
  );
}
