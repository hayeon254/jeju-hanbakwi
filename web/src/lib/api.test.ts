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
    stubFetch(async () => Response.json({ items: [{ id: 1 }], total: 1, size: 50, next_cursor: null }));
    expect(await fetchSpots()).toEqual({ ok: true, data: [{ id: 1 }] });
  });

  it("next_cursor 를 따라 끝(null)까지 이어 받는다 — 50곳 넘게 있어도 빠지지 않게", async () => {
    const fetchMock = vi.fn(async (url: string) =>
      url.includes("cursor=50")
        ? Response.json({ items: [{ id: 51 }], total: 51, size: 50, next_cursor: null })
        : Response.json({ items: [{ id: 1 }, { id: 50 }], total: 51, size: 50, next_cursor: 50 }),
    );
    vi.stubGlobal("fetch", fetchMock);
    expect(await fetchSpots()).toEqual({ ok: true, data: [{ id: 1 }, { id: 50 }, { id: 51 }] });
    expect(fetchMock.mock.calls.map((c) => c[0])).toEqual([
      expect.stringMatching(/\/spots\?size=50$/),
      expect.stringMatching(/\/spots\?size=50&cursor=50$/),
    ]);
  });

  it("중간 쪽에서 실패하면 받던 것을 버리고 실패 값을 돌려준다", async () => {
    let calls = 0;
    stubFetch(async () => (++calls === 1 ? Response.json({ items: [{ id: 1 }], total: 2, size: 50, next_cursor: 1 }) : Response.json({}, { status: 500 })));
    const result = await fetchSpots();
    expect(result.ok).toBe(false);
  });

  it("서버가 같은 커서를 계속 줘도 끝없이 부르지 않는다", async () => {
    const fetchMock = vi.fn(async () => Response.json({ items: [], total: 0, size: 50, next_cursor: 7 }));
    vi.stubGlobal("fetch", fetchMock);
    await fetchSpots();
    expect(fetchMock).toHaveBeenCalledTimes(20);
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
