// 개인정보 처리방침과 수집·이용 동의서. 로그인 동의 칸의 "내용 보기"와 바닥글에서 엽니다.
// 앱 스토어(구글 플레이·앱 스토어)에 올릴 때 "개인정보처리방침 주소"로도 이 화면을 씁니다.
// 내용(항목·맡기는 곳)은 lib/privacy.ts 한 곳에 있습니다. 바꾸면 거기의 PRIVACY_VERSION 을 올리세요.
import type { Metadata } from "next";
import { BRAND } from "@/lib/brand";
import { CONSENT_ROWS, PRIVACY_VERSION, PROCESSORS } from "@/lib/privacy";

export const metadata: Metadata = { title: BRAND.privacyTitle };

const card = "space-y-3 rounded-card border border-line bg-surface p-5";

export default function PrivacyPage() {
  return (
    <div className="mx-auto max-w-3xl space-y-6 text-sm leading-relaxed">
      <header className="space-y-2">
        <h1 className="text-2xl font-extrabold">{BRAND.privacyTitle}</h1>
        <p className="text-muted">
          {BRAND.name}(이하 &lsquo;서비스&rsquo;)는 꼭 필요한 정보만 받고, 아래 목적에만 씁니다. 시행일 {PRIVACY_VERSION} ·{" "}
          {BRAND.learningNotice}
        </p>
      </header>

      <section className={card}>
        <h2 className="font-bold">1. 개인정보 수집·이용 동의서</h2>
        <p>구글로 로그인(회원 가입)할 때 아래 내용에 동의를 받습니다.</p>
        <div className="overflow-x-auto">
          <table className="w-full min-w-[32rem] border-collapse text-left">
            <thead>
              <tr className="border-b border-line">
                <th className="py-2 pr-3">수집 항목</th>
                <th className="py-2 pr-3">이용 목적</th>
                <th className="py-2">보유 기간</th>
              </tr>
            </thead>
            <tbody>
              {CONSENT_ROWS.map((row) => (
                <tr key={row.items} className="border-b border-line align-top">
                  <td className="py-2 pr-3">{row.items}</td>
                  <td className="py-2 pr-3">{row.purpose}</td>
                  <td className="py-2">{row.period}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <p className="rounded-card bg-sea-pale p-3">
          <strong>동의하지 않을 권리</strong>: 동의하지 않아도 명소 보기, 안전 안내, 윤슬 도우미의 간단 답변, 내 Gemini 키로 받는 AI
          답변은 그대로 쓸 수 있어요. 로그인과 로그인한 사람의 무료 AI 답변 3번만 쓸 수 없어요.
        </p>
      </section>

      <section className={card}>
        <h2 className="font-bold">2. 저장하지 않는 것</h2>
        <ul className="list-disc space-y-1 pl-5">
          <li>윤슬 도우미에 쓴 질문 글은 서버에 저장하지 않아요. AI 답변을 만들 때만 Google(Gemini)로 보내요.</li>
          <li>내 Gemini 키는 이 브라우저(앱은 이 폰)에만 저장되고, 서버는 질문할 때만 쓰고 저장하지 않아요.</li>
          <li>비밀번호는 받지 않아요. 로그인은 구글 화면에서 직접 해요.</li>
        </ul>
      </section>

      <section className={card}>
        <h2 className="font-bold">3. 처리를 맡기는 곳 (처리 위탁 · 국외 이전)</h2>
        <p>서비스를 돌리기 위해 아래 회사의 서버를 씁니다. 모두 해외(미국 등)에 있는 회사로, 인터넷을 통해 보관·처리됩니다.</p>
        <ul className="list-disc space-y-1 pl-5">
          {PROCESSORS.map((p) => (
            <li key={p.name}>
              <strong>{p.name}</strong> — {p.work}
            </li>
          ))}
        </ul>
      </section>

      <section className={card}>
        <h2 className="font-bold">4. 파기</h2>
        <p>회원 탈퇴(계정 삭제)를 요청하면 회원 정보와 이용 기록을 바로 지웁니다. 다른 법에서 보관하라고 정한 정보는 없습니다.</p>
      </section>

      <section className={card}>
        <h2 className="font-bold">5. 이용자의 권리와 문의</h2>
        <p>
          언제든 내 정보를 보거나, 고치거나, 지우거나, 처리를 멈춰 달라고 요청할 수 있어요. 동의도 언제든 거둘 수 있어요(로그아웃 뒤
          윤슬 도우미의 동의 칸을 풀면 이 브라우저의 동의 기록이 지워져요).
        </p>
        <p>
          개인정보 보호 책임자·문의: <strong>{BRAND.privacyContact}</strong>
        </p>
        <p className="text-muted">개인정보 침해 신고: 개인정보침해신고센터 (국번 없이) 118 · privacy.kisa.or.kr</p>
      </section>
    </div>
  );
}
