import { afterEach, describe, expect, it, vi } from "vitest";
import { adminSpotsPath, fetchAdminSpots, updateAdminSpot } from "./admin-api";

afterEach(() => vi.unstubAllGlobals());

describe("adminSpotsPath", () => {
  it("빈 찾을 말과 '모두'는 보내지 않는다", () => {
    expect(adminSpotsPath({ q: " ", hidden: "", page: 1, size: 20 })).toBe("/admin/spots?page=1&size=20");
  });

  it("찾을 말과 숨김 조건을 서버 쿼리로 바꾼다", () => {
    const path = adminSpotsPath({ q: "협재", hidden: "hidden", page: 2, size: 20 });
    expect(new URL(path, "http://x").searchParams.get("q")).toBe("협재");
    expect(path).toContain("hidden=true");
    expect(adminSpotsPath({ q: "", hidden: "visible", page: 1, size: 20 })).toContain("hidden=false");
  });
});

describe("관리자 주소 부르기", () => {
  it("토큰을 Authorization 머리글로 보낸다", async () => {
    const fetchMock = vi.fn(async () => Response.json({ items: [], total: 0, page: 1, size: 20 }));
    vi.stubGlobal("fetch", fetchMock);
    await fetchAdminSpots("tok", { q: "", hidden: "", page: 1, size: 20 });
    const init = (fetchMock.mock.calls[0] as unknown as [string, RequestInit])[1];
    expect((init.headers as Record<string, string>).Authorization).toBe("Bearer tok");
  });

  it("403 이면 서버의 안내 글을 그대로 돌려준다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => Response.json({ detail: "관리자만 쓸 수 있습니다." }, { status: 403 })));
    expect(await fetchAdminSpots("tok", { q: "", hidden: "", page: 1, size: 20 })).toEqual({ ok: false, status: 403, message: "관리자만 쓸 수 있습니다." });
  });

  it("422 의 목록 detail 은 첫 줄 msg 를 쓴다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => Response.json({ detail: [{ msg: "String should have at least 1 character" }] }, { status: 422 })));
    const result = await updateAdminSpot("tok", 1, { title: "" });
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.message).toBe("String should have at least 1 character");
  });

  it("서버가 꺼져 있으면 예외 대신 실패 값", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => { throw new TypeError("fetch failed"); }));
    const result = await fetchAdminSpots("tok", { q: "", hidden: "", page: 1, size: 20 });
    expect(result).toEqual({ ok: false, status: null, message: "서버에 연결하지 못했어요." });
  });
});
