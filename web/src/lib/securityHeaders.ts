// 모든 화면 응답에 붙일 보안 머리글. next.config.ts 가 부릅니다. (docs/security-review.md #1)
// 왜: 머리글이 없으면 다른 사이트가 우리 화면을 iframe 으로 덮어 누르게 하거나(클릭재킹),
// 혹시 끼어든 스크립트가 localStorage 의 키·세션을 아무 주소로나 보낼 수 있습니다.

/** 주소에서 "https://host:port" 앞부분만. 틀린 글이면 undefined. */
function originOf(raw: string | undefined): string | undefined {
  if (!raw) return undefined;
  try {
    return new URL(raw.trim()).origin;
  } catch {
    return undefined;
  }
}

/**
 * CSP(Content-Security-Policy) 한 줄을 만듭니다.
 * - connect-src: 우리 서버(API)와 Supabase(로그인) 에만 요청할 수 있게 묶습니다.
 * - img-src: 명소 사진은 관리자가 넣은 아무 https 주소일 수 있고, 지도 타일도 https 라서 https: 전체를 엽니다.
 * - script-src 'unsafe-inline': Next.js 가 페이지에 작은 인라인 스크립트를 넣어서 필요합니다(교재라 nonce 는 쓰지 않음).
 *   개발 서버는 빠른 새로 고침에 eval 을 써서 dev 일 때만 'unsafe-eval' 을 더합니다.
 * - style-src 'unsafe-inline': 지도(Leaflet)가 점 위치를 style 속성으로 정합니다.
 */
export function buildCsp(opts: { apiUrl?: string; supabaseUrl?: string; dev?: boolean }): string {
  const api = originOf(opts.apiUrl);
  const supabase = originOf(opts.supabaseUrl);
  const connect = ["'self'", api, supabase, supabase?.replace(/^http/, "ws")].filter(Boolean);
  const script = ["'self'", "'unsafe-inline'", opts.dev ? "'unsafe-eval'" : undefined].filter(Boolean);
  return [
    "default-src 'self'",
    `script-src ${script.join(" ")}`,
    "style-src 'self' 'unsafe-inline'",
    "img-src 'self' data: blob: https:",
    "font-src 'self'",
    `connect-src ${connect.join(" ")}`,
    "frame-ancestors 'none'",
    "base-uri 'self'",
    "form-action 'self'",
    "object-src 'none'",
  ].join("; ");
}

/** next.config.ts 의 headers() 에 그대로 넣는 목록. */
export function securityHeaders(opts: { apiUrl?: string; supabaseUrl?: string; dev?: boolean }) {
  return [
    { key: "Content-Security-Policy", value: buildCsp(opts) },
    { key: "X-Frame-Options", value: "DENY" }, // frame-ancestors 를 모르는 옛 브라우저용
    { key: "X-Content-Type-Options", value: "nosniff" },
    { key: "Referrer-Policy", value: "strict-origin-when-cross-origin" },
    // "가까운 순"에 위치는 우리 화면에서만 씁니다. 카메라·마이크는 쓰지 않습니다.
    { key: "Permissions-Policy", value: "geolocation=(self), camera=(), microphone=()" },
  ];
}
