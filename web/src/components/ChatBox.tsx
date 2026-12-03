"use client";
// 윤슬 도우미 대화 상자: 말풍선 목록 + 추천 명소 카드 + 입력 칸.
// 상태와 서버 부르기는 useChat 훅이 맡고, 여기서는 그리기만 합니다.
import { useEffect, useRef, useState } from "react";
import Link from "next/link";
import { Bot, MapPin, RotateCcw, Send } from "lucide-react";
import { ChatAccess } from "@/components/ChatAccess";
import { useAiKey } from "@/hooks/useAiKey";
import { useChat } from "@/hooks/useChat";
import { useLogin } from "@/hooks/useLogin";
import { BRAND } from "@/lib/brand";
import { MAX_TEXT, type ChatTurn } from "@/lib/chat";
import { cardHashtags, hashtag, placeLabel } from "@/lib/tags";
import type { Spot } from "@/lib/types";

function SpotLink({ spot }: { spot: Spot }) {
  return (
    <Link
      href={`/spots/${spot.id}`}
      className="flex items-start gap-2 rounded-card border border-line bg-surface p-3 text-sm hover:border-secondary"
    >
      <MapPin size={16} className="mt-0.5 shrink-0 text-secondary" aria-hidden="true" />
      <span className="min-w-0">
        <span className="block font-semibold">{spot.title}</span>
        <span className="block text-xs text-muted">
          {placeLabel(spot)}
        </span>
        <span className="line-clamp-1 block text-xs text-muted">{spot.one_liner}</span>
        {cardHashtags(spot).length > 0 && (
          <span className="line-clamp-1 block text-xs font-semibold text-secondary">{cardHashtags(spot).join(" ")}</span>
        )}
      </span>
    </Link>
  );
}

function Bubble({ turn }: { turn: ChatTurn }) {
  if (turn.role === "user") {
    return (
      <div className="flex justify-end">
        <p className="max-w-[85%] whitespace-pre-wrap rounded-card bg-primary px-4 py-2.5 text-white">{turn.text}</p>
      </div>
    );
  }
  return (
    <div className="flex gap-2">
      <Bot size={28} className="shrink-0 rounded-pill bg-sea-pale p-1 text-primary" aria-label={BRAND.chatName} />
      <div className="max-w-[85%] space-y-2">
        {/* 서버가 정해 둔 낱말로 알아들은 조건. 내가 말한 게 제대로 잡혔는지 바로 보이게 합니다. */}
        {turn.conditions && turn.conditions.length > 0 && (
          <p className="flex flex-wrap items-center gap-1.5 text-xs" aria-label="알아들은 조건">
            <span className="text-muted">알아들은 조건</span>
            {turn.conditions.map((tag) => (
              <span key={tag} className="rounded-pill bg-sea-pale px-2.5 py-0.5 font-semibold text-primary">
                {hashtag(tag)}
              </span>
            ))}
          </p>
        )}
        <p className="whitespace-pre-wrap rounded-card bg-sand px-4 py-2.5">{turn.text}</p>
        {turn.mode === "rule" && (
          <p className="text-xs text-muted">
            <span className="mr-1 rounded-pill border border-line px-2 py-0.5 font-semibold">{BRAND.chatRuleBadge}</span>
            {BRAND.chatRuleHint}
          </p>
        )}
        {/* 서버 안내: 로그인하세요 · 무료를 다 썼어요(키를 넣어 주세요) · 넣은 키를 쓸 수 없어요 */}
        {turn.notice && <p className="text-xs font-semibold text-secondary">{turn.notice}</p>}
        {turn.spots && turn.spots.length > 0 && (
          <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-3">
            {turn.spots.map((spot) => (
              <SpotLink key={spot.id} spot={spot} />
            ))}
          </div>
        )}
      </div>
    </div>
  );
}

export function ChatBox() {
  const login = useLogin();
  const aiKey = useAiKey();
  const { turns, loading, error, usage, send, retry } = useChat({ token: login.token, userKey: aiKey.key });
  const [text, setText] = useState("");
  const endRef = useRef<HTMLDivElement>(null);

  // 새 말풍선이 생기면 맨 아래로 내려 보여 줍니다.
  useEffect(() => {
    endRef.current?.scrollIntoView({ behavior: "smooth", block: "end" });
  }, [turns.length, loading, error]);

  function submit(question: string) {
    if (loading) return;
    send(question);
    setText("");
  }

  return (
    <div className="flex flex-col gap-4">
      <ChatAccess login={login} aiKey={aiKey} usage={usage} />
      <div className="min-h-[320px] space-y-4 rounded-card border border-line bg-surface p-4" aria-live="polite">
        {turns.length === 0 && (
          // 첫 화면(대화 없음): 눌러서 바로 물어볼 수 있는 예시 질문
          <div className="space-y-3">
            <p className="text-muted">무엇이 궁금하세요? 아래를 눌러 바로 물어볼 수도 있어요.</p>
            <div className="flex flex-wrap gap-2">
              {BRAND.chatSuggestions.map((question) => (
                <button
                  key={question}
                  type="button"
                  onClick={() => submit(question)}
                  className="rounded-pill border border-line px-4 py-2 text-sm hover:border-ink"
                >
                  {question}
                </button>
              ))}
            </div>
          </div>
        )}

        {turns.map((turn, index) => (
          <Bubble key={index} turn={turn} />
        ))}

        {loading && (
          <div className="flex items-center gap-2 text-sm text-muted" aria-busy="true">
            <Bot size={28} className="shrink-0 animate-pulse rounded-pill bg-sea-pale p-1 text-primary" aria-hidden="true" />
            답을 찾고 있어요…
          </div>
        )}

        {error && (
          <div role="alert" className="space-y-2 rounded-card border border-primary/40 px-4 py-3 text-sm">
            <p className="font-bold">{BRAND.chatErrorTitle}</p>
            <p className="text-muted">
              {error} {BRAND.errorHint}
            </p>
            <button
              type="button"
              onClick={retry}
              className="inline-flex items-center gap-1 font-semibold text-secondary underline"
            >
              <RotateCcw size={14} aria-hidden="true" /> 다시 보내기
            </button>
          </div>
        )}
        <div ref={endRef} />
      </div>

      <form
        onSubmit={(event) => {
          event.preventDefault();
          submit(text);
        }}
        className="flex gap-2"
      >
        <label htmlFor="chat-input" className="sr-only">
          질문
        </label>
        <input
          id="chat-input"
          value={text}
          onChange={(event) => setText(event.target.value)}
          maxLength={MAX_TEXT}
          placeholder={BRAND.chatPlaceholder}
          autoComplete="off"
          className="min-w-0 flex-1 rounded-pill border border-line bg-surface px-5 py-3 outline-none focus:border-primary"
        />
        <button
          type="submit"
          disabled={loading || !text.trim()}
          className="inline-flex shrink-0 items-center gap-1 rounded-pill bg-primary px-5 py-3 font-semibold text-white hover:bg-primary-dark disabled:opacity-40"
        >
          <Send size={16} aria-hidden="true" /> 보내기
        </button>
      </form>
    </div>
  );
}
