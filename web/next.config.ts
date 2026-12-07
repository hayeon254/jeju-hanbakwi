import type { NextConfig } from "next";
import { securityHeaders } from "./src/lib/securityHeaders";

// 교재용으로 설정을 최소로 유지합니다.
const nextConfig: NextConfig = {
  // "X-Powered-By: Next.js" 로 쓰는 도구를 알리지 않습니다. (docs/security-review.md #7)
  poweredByHeader: false,
  // 모든 화면에 보안 머리글(CSP 등)을 붙입니다. (docs/security-review.md #1)
  async headers() {
    const headers = securityHeaders({
      apiUrl: process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000",
      supabaseUrl: process.env.NEXT_PUBLIC_SUPABASE_URL,
      dev: process.env.NODE_ENV !== "production",
    });
    return [{ source: "/:path*", headers }];
  },
  // Tailwind CSS v4 를 Turbopack 에서 처리하는 설정 (create-next-app 이 만들어 준 그대로)
  turbopack: {
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
};

export default nextConfig;
