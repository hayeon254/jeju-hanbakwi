"use client";
// 챗봇 대화 상태: 쌓인 대화, 기다리는 중인지, 오류, 마지막 이용 상태(남은 무료 횟수).
// 화면은 이 훅만 쓰고 서버를 직접 부르지 않습니다. 로그인 토큰·본인 키는 부를 때마다 받아 머리글에 넣습니다.
import { useState } from "react";
import { cleanQuestion, toServerMessages, type ChatTurn } from "@/lib/chat";
import { postChat, type ChatAuth } from "@/lib/chat-api";
import type { ChatUsage } from "@/lib/types";

export function useChat(auth: ChatAuth) {
  const [turns, setTurns] = useState<ChatTurn[]>([]);
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [usage, setUsage] = useState<ChatUsage | null>(null);

  async function ask(history: ChatTurn[]) {
    setLoading(true);
    setError(null);
    const result = await postChat(toServerMessages(history), auth);
    setLoading(false);
    if (result.ok) {
      const { reply, spots, mode, conditions, usage: used } = result.data;
      setTurns([...history, { role: "model", text: reply, spots, mode, conditions, notice: used?.notice ?? null }]);
      if (used) setUsage(used);
    } else {
      // 질문은 화면에 남겨 두고 오류만 보여 줍니다. "다시 보내기"로 같은 질문을 또 보낼 수 있습니다.
      setError(result.message);
    }
  }

  /** 새 질문 보내기. 빈 글이거나 답을 기다리는 중이면 무시합니다. */
  function send(text: string) {
    const question = cleanQuestion(text);
    if (!question || loading) return;
    const history: ChatTurn[] = [...turns, { role: "user", text: question }];
    setTurns(history);
    void ask(history);
  }

  /** 오류가 난 마지막 질문을 다시 보내기 */
  function retry() {
    if (!loading && turns.at(-1)?.role === "user") void ask(turns);
  }

  return { turns, loading, error, usage, send, retry };
}
