import { afterEach, describe, expect, it, vi } from "vitest";

// 테스트에서는 Next.js 요청 처리가 없으니 connection() 을 아무 일도 안 하게 바꿉니다.
vi.mock("next/server", () => ({ connection: async () => {} }));

const { fetchSeaToday, fetchSpot, fetchSpots } = await import("./api");

afterEach(() => vi.unstubAllGlobals());

function stubFetch(impl: () => Promise<Response>) {
  vi.stubGlobal("fetch", vi.fn(impl));
}

describe("fetchSpots", () => {
  it("목록 응답에서 items 만 꺼낸다", async () => {
    stubFetch(async () => Response.json({ items: [{ id: 1 }], total: 1, page: 1, size: 50 }));
    expect(await fetchSpots()).toEqual({ ok: true, data: [{ id: 1 }] });
  });

  it("서버가 꺼져 있으면 예외 대신 실패 값을 돌려준다", async () => {
    stubFetch(async () => {
      throw new TypeError("fetch failed");
    });
    const result = await fetchSpots();
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.status).toBeNull();
  });
});

describe("fetchSpot", () => {
  it("없는 명소는 status 404 로 알려 준다", async () => {
    stubFetch(async () => Response.json({ detail: "없음" }, { status: 404 }));
    const result = await fetchSpot(9999);
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.status).toBe(404);
  });
});

describe("fetchSeaToday", () => {
  it("예보 서버가 멈추면(503) 실패 값으로 알려 준다", async () => {
    stubFetch(async () => Response.json({ detail: "잠시 안 됨" }, { status: 503 }));
    const result = await fetchSeaToday();
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.status).toBe(503);
  });
});
