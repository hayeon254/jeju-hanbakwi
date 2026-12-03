// 챗봇 화면의 계산(순수 함수). 화면 없이 테스트합니다.
import type { ChatMessage, ChatReply } from "./types";

/** 서버(docs/api.md)가 받는 한도: 글 500자, 대화 20개 */
export const MAX_TEXT = 500;
export const MAX_MESSAGES = 20;

/** 화면에 쌓이는 대화 한 줄. 챗봇 답에는 추천 명소·답한 방식·알아들은 조건이 붙습니다. */
export type ChatTurn = ChatMessage & { spots?: ChatReply["spots"]; mode?: ChatReply["mode"]; conditions?: string[] };

/** 입력 칸 글 → 보낼 질문. 빈 글이면 null (보내지 않음), 너무 길면 자릅니다. */
export function cleanQuestion(text: string): string | null {
  const trimmed = text.trim();
  return trimmed ? trimmed.slice(0, MAX_TEXT) : null;
}

/**
 * 화면의 대화 → 서버에 보낼 대화.
 * 최근 20개만 보내고, 맨 앞이 챗봇 말이면 빼서 늘 사람 질문으로 시작하게 합니다.
 * 추천 명소 같은 화면용 칸은 빼고 role·text 만 보냅니다.
 */
export function toServerMessages(turns: ChatTurn[]): ChatMessage[] {
  let recent = turns.slice(-MAX_MESSAGES).map(({ role, text }) => ({ role, text }));
  while (recent.length > 0 && recent[0].role !== "user") recent = recent.slice(1);
  return recent;
}
