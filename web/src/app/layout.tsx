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
        {/* 머리말은 깊은 바다 → 얕은 바다 그라데이션, 아래에 물결 한 줄 */}
        <header className="bg-gradient-to-r from-primary via-secondary to-sea text-white">
          <div className="mx-auto flex h-14 max-w-6xl items-center justify-between gap-4 px-4">
            <Link href="/" className="flex items-center gap-2 text-lg font-extrabold">
              <Waves size={22} aria-hidden="true" />
              {BRAND.name}
            </Link>
            <nav aria-label="주요 메뉴" className="flex gap-4 text-sm font-semibold">
              <Link href="/spots" className="opacity-90 hover:opacity-100 hover:underline">
                명소
              </Link>
              <Link href="/safety" className="opacity-90 hover:opacity-100 hover:underline">
                안전·준비물
              </Link>
            </nav>
          </div>
          <svg viewBox="0 0 1200 24" preserveAspectRatio="none" className="block h-3 w-full text-sand" aria-hidden="true">
            <path d="M0 12 Q 75 0 150 12 T 300 12 T 450 12 T 600 12 T 750 12 T 900 12 T 1050 12 T 1200 12 V24 H0 Z" fill="currentColor" />
          </svg>
        </header>
        <main className="mx-auto w-full max-w-6xl px-4 pb-12 pt-6">{children}</main>
        <footer className="border-t border-line py-4 text-center text-xs text-muted">{BRAND.learningNotice}</footer>
      </body>
    </html>
  );
}
