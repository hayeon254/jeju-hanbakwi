// 윤슬 도우미(챗봇) 화면. 대화는 브라우저에서 우리 서버(POST /chat)로 보내고, 서버가 Gemini 에게 묻습니다.
import type { Metadata } from "next";
import { ChatBox } from "@/components/ChatBox";
import { Notice } from "@/components/States";
import { BRAND } from "@/lib/brand";

export const metadata: Metadata = { title: BRAND.chatName };

export default function ChatPage() {
  return (
    <div className="mx-auto max-w-3xl space-y-4">
      <header className="space-y-2">
        <h1 className="font-title text-2xl font-bold">{BRAND.chatName}</h1>
        <p className="text-muted">{BRAND.chatIntro}</p>
      </header>
      <ChatBox />
      <Notice>{BRAND.chatNotice}</Notice>
    </div>
  );
}
