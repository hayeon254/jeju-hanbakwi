import { describe, expect, it } from "vitest";
import { toProjectUrl } from "./supabase";

describe("toProjectUrl", () => {
  it("뒤에 붙은 /rest/v1/ 같은 꼬리를 떼고 프로젝트 주소만 쓴다", () => {
    expect(toProjectUrl("https://abcd.supabase.co")).toBe("https://abcd.supabase.co");
    expect(toProjectUrl("https://abcd.supabase.co/rest/v1/")).toBe("https://abcd.supabase.co");
    expect(toProjectUrl(" https://abcd.supabase.co/rest ")).toBe("https://abcd.supabase.co");
  });

  it("비었거나 주소가 아니면 undefined (로그인 기능만 꺼짐)", () => {
    expect(toProjectUrl(undefined)).toBeUndefined();
    expect(toProjectUrl("")).toBeUndefined();
    expect(toProjectUrl("주소 아님")).toBeUndefined();
  });
});
