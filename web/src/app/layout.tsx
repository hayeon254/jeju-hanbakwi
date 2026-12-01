import type { Metadata, Viewport } from "next";
import { Gowun_Batang, Gowun_Dodum } from "next/font/google";
import "./globals.css";
import Link from "next/link";
import { Waves } from "lucide-react";
import { BRAND } from "@/lib/brand";

// 글꼴: 제목은 고운바탕(부드러운 명조), 본문은 고운돋움(둥근 고딕). 둘 다 무료 글꼴(OFL)입니다.
// next/font 가 빌드할 때 받아 우리 서버에서 내주므로, 보는 사람의 브라우저는 구글에 요청하지 않습니다.
// 한글은 글자가 많아 미리 받지 않고(preload: false) 필요한 글자 묶음만 그때그때 받습니다.
const bodyFont = Gowun_Dodum({ weight: "400", variable: "--font-gowun-dodum", preload: false, display: "swap" });
const titleFont = Gowun_Batang({ weight: ["400", "700"], variable: "--font-gowun-batang", preload: false, display: "swap" });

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
          <div className="mx-auto flex h-16 max-w-7xl items-center justify-between gap-4 px-4 md:px-8">
            <Link href="/" className="flex shrink-0 items-center gap-2 whitespace-nowrap text-primary">
              <span className="flex h-9 w-9 items-center justify-center rounded-pill bg-gradient-to-br from-primary to-sea text-white">
                <Waves size={20} strokeWidth={2.4} aria-hidden="true" />
              </span>
              <span className="font-title text-lg font-bold sm:text-xl">{BRAND.name}</span>
            </Link>
            <nav aria-label="주요 메뉴" className="flex gap-0.5 whitespace-nowrap text-[13px] font-semibold sm:gap-1 sm:text-sm">
              <Link href="/spots" className="rounded-pill px-2 py-2 hover:bg-sand sm:px-3">
                명소 둘러보기
              </Link>
              <Link href="/safety" className="rounded-pill px-2 py-2 hover:bg-sand sm:px-3">
                안전·준비물
              </Link>
            </nav>
          </div>
        </header>
        <main className="mx-auto w-full max-w-7xl px-4 pb-16 pt-6 md:px-8">{children}</main>
        <footer className="border-t border-line bg-sand">
          <div className="mx-auto flex max-w-7xl flex-col gap-1 px-4 py-6 text-xs text-muted md:flex-row md:justify-between md:px-8">
            <span>
              {BRAND.name} · {BRAND.tagline}
            </span>
            <span>{BRAND.learningNotice}</span>
          </div>
        </footer>
      </body>
    </html>
  );
}
