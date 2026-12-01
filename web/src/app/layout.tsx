import type { Metadata, Viewport } from "next";
import "./globals.css";
import Link from "next/link";
import { Waves } from "lucide-react";
import { BRAND } from "@/lib/brand";

export const metadata: Metadata = {
  title: { default: `${BRAND.name} - ${BRAND.tagline}`, template: `%s | ${BRAND.name}` },
  description: BRAND.description,
};

export const viewport: Viewport = { themeColor: "#0369A1" };

export default function RootLayout({ children }: { children: React.ReactNode }) {
  return (
    <html lang="ko">
      <head>
        {/* Pretendard 글꼴. 불러오지 못하면 globals.css 의 시스템 글꼴로 대체됩니다. */}
        <link
          rel="stylesheet"
          href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css"
        />
      </head>
      <body className="min-h-screen antialiased">
        {/* 머리말: 흰 바탕에 왼쪽 로고, 오른쪽 메뉴. 스크롤해도 위에 붙어 있습니다. (지도보다 위에 오도록 z-index 를 크게) */}
        <header className="sticky top-0 z-[1100] border-b border-line bg-surface/95 backdrop-blur">
          <div className="mx-auto flex h-16 max-w-7xl items-center justify-between gap-4 px-4 md:px-8">
            <Link href="/" className="flex items-center gap-2 text-primary">
              <span className="flex h-9 w-9 items-center justify-center rounded-pill bg-gradient-to-br from-primary to-sea text-white">
                <Waves size={20} strokeWidth={2.4} aria-hidden="true" />
              </span>
              <span className="text-xl font-extrabold tracking-tight">{BRAND.name}</span>
            </Link>
            <nav aria-label="주요 메뉴" className="flex gap-1 text-sm font-semibold">
              <Link href="/spots" className="rounded-pill px-3 py-2 hover:bg-sand">
                명소 둘러보기
              </Link>
              <Link href="/safety" className="rounded-pill px-3 py-2 hover:bg-sand">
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
