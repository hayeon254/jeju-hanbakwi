import type { Metadata, Viewport } from "next";
import { Gowun_Batang, Gowun_Dodum } from "next/font/google";
import "./globals.css";
import Link from "next/link";
import { BRAND } from "@/lib/brand";
import { AdminNavLink } from "@/components/admin/AdminNavLink";

// 글꼴: 제목은 고운바탕(부드러운 명조), 본문은 고운돋움(둥근 고딕). 둘 다 무료 글꼴(OFL)입니다.
// next/font 가 빌드할 때 받아 우리 서버에서 내주므로, 보는 사람의 브라우저는 구글에 요청하지 않습니다.
// 한글은 글자가 많아 미리 받지 않고(preload: false) 필요한 글자 묶음만 그때그때 받습니다.
// display "block": 글자 묶음을 받는 동안 기본 글꼴(맑은 고딕 등)을 먼저 보여 주지 않고 잠깐 기다립니다.
// ("swap" 이었을 때는 기본 글꼴이 보였다가 고운 글꼴로 바뀌어, 글꼴이 자꾸 바뀌는 것처럼 보였습니다)
const bodyFont = Gowun_Dodum({ weight: "400", variable: "--font-gowun-dodum", preload: false, display: "block" });
const titleFont = Gowun_Batang({ weight: ["400", "700"], variable: "--font-gowun-batang", preload: false, display: "block" });

export const metadata: Metadata = {
  title: { default: `${BRAND.name} - ${BRAND.tagline}`, template: `%s | ${BRAND.name}` },
  description: BRAND.description,
};

export const viewport: Viewport = { themeColor: "#0369A1" };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ko" className={`${bodyFont.variable} ${titleFont.variable}`}>
      <body className="min-h-screen antialiased">
        {/* 머리말: 흰 바탕에 왼쪽 로고, 오른쪽 메뉴. 스크롤해도 위에 붙어 있습니다. (지도보다 위에 오도록 z-index 를 크게) */}
        <header className="sticky top-0 z-[1100] border-b border-line bg-surface/95 backdrop-blur">
          {/* 폰 폭(640px 미만)에서는 메뉴 4개가 로고 옆에 다 들어가지 않아(관리자 메뉴가 화면 밖으로 밀림) 메뉴를 로고 아래 줄로 내립니다. */}
          <div className="mx-auto flex max-w-7xl flex-wrap items-center justify-between gap-x-4 px-4 py-2 sm:h-16 sm:flex-nowrap sm:py-0 md:px-8">
            <Link href="/" className="flex shrink-0 items-center gap-2 whitespace-nowrap text-primary">
              {/* 로고: 한라산과 윤슬(public/logo.svg). 이름 글자가 바로 옆에 있어 그림은 화면 읽기에서 숨깁니다. */}
              <img src="/logo.svg" alt="" width={36} height={36} className="h-9 w-9" />
              <span className="font-title text-lg font-bold sm:text-xl">{BRAND.name}</span>
            </Link>
            <nav aria-label="주요 메뉴" className="-mx-1.5 flex w-full overflow-x-auto whitespace-nowrap text-[13px] font-semibold sm:mx-0 sm:w-auto sm:gap-1 sm:overflow-visible sm:text-sm">
              <Link href="/spots" className="rounded-pill px-1.5 py-2 hover:bg-sand sm:px-3">
                명소 둘러보기
              </Link>
              <Link href="/safety" className="rounded-pill px-1.5 py-2 hover:bg-sand sm:px-3">
                안전·준비물
              </Link>
              {/* 앱 아래 탭과 같은 순서(명소 → 안전 → 도우미)로 둬서 웹·앱을 오가도 헷갈리지 않게 합니다. */}
              <Link href="/chat" className="rounded-pill px-1.5 py-2 hover:bg-sand sm:px-3">
                {BRAND.chatName}
              </Link>
              <AdminNavLink />
            </nav>
          </div>
        </header>
        <main className="mx-auto w-full max-w-7xl px-4 pb-16 pt-6 md:px-8">{children}</main>
        <footer className="border-t border-line bg-sand">
          <div className="mx-auto flex max-w-7xl flex-col gap-1 px-4 py-6 text-xs text-muted md:flex-row md:justify-between md:px-8">
            <span>
              {BRAND.name} · {BRAND.tagline}
            </span>
            <span>
              <Link href="/privacy" className="font-semibold underline">
                {BRAND.privacyTitle}
              </Link>{" "}
              · {BRAND.learningNotice}
            </span>
          </div>
        </footer>
      </body>
    </html>
  );
}
