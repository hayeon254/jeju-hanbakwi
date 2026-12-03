// 챗봇 서버 주소(POST /chat)를 부르는 곳.
// api.ts 는 서버에서만 도는 함수(next/server)를 써서 브라우저 화면에서 부를 수 없습니다.
// 챗봇은 사용자가 누를 때마다 브라우저에서 서버를 불러야 해서 이 파일로 따로 뺐습니다.
// Gemini 키는 서버(api/.env)에만 있고, 여기서는 우리 서버 주소만 부릅니다.
import type { Result } from "./api";
import type { ChatMessage, ChatReply } from "./types";

const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000";

export async function postChat(messages: ChatMessage[]): Promise<Result<ChatReply>> {
  try {
    const response = await fetch(`${API_URL}/chat`, {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ messages }),
    });
    if (!response.ok) {
      return { ok: false, status: response.status, message: `서버가 ${response.status} 을(를) 돌려줬어요.` };
    }
    return { ok: true, data: (await response.json()) as ChatReply };
  } catch {
    return { ok: false, status: null, message: "서버에 연결하지 못했어요." };
  }
}
