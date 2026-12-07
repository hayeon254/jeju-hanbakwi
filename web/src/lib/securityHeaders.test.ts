import { describe, expect, it } from "vitest";
import { buildCsp, securityHeaders } from "./securityHeaders";

describe("buildCsp", () => {
  it("API·Supabase 주소의 앞부분만 connect-src 에 넣고, Supabase 는 wss 도 엽니다", () => {
    const csp = buildCsp({ apiUrl: "https://api.example.com/x/", supabaseUrl: "https://abcd.supabase.co/rest/v1/" });
    expect(csp).toContain("connect-src 'self' https://api.example.com https://abcd.supabase.co wss://abcd.supabase.co");
  });

  it("설정이 비어 있거나 틀려도 'self' 만으로 만들어집니다", () => {
    expect(buildCsp({ apiUrl: "틀린 주소" })).toContain("connect-src 'self';");
  });

  it("dev 일 때만 unsafe-eval 을 엽니다", () => {
    expect(buildCsp({ dev: true })).toContain("'unsafe-eval'");
    expect(buildCsp({ dev: false })).not.toContain("'unsafe-eval'");
  });

  it("iframe 으로 감싸기를 막고 사진·지도용 https 이미지는 엽니다", () => {
    const csp = buildCsp({});
    expect(csp).toContain("frame-ancestors 'none'");
    expect(csp).toContain("img-src 'self' data: blob: https:");
    expect(csp).toContain("object-src 'none'");
  });
});

describe("securityHeaders", () => {
  it("다섯 가지 머리글을 돌려줍니다", () => {
    const keys = securityHeaders({}).map((h) => h.key);
    expect(keys).toEqual([
      "Content-Security-Policy",
      "X-Frame-Options",
      "X-Content-Type-Options",
      "Referrer-Policy",
      "Permissions-Policy",
    ]);
  });
});
