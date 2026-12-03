import { afterEach, describe, expect, it, vi } from "vitest";
import { MAX_MESSAGES, MAX_TEXT, cleanQuestion, toServerMessages, type ChatTurn } from "./chat";
import { postChat } from "./chat-api";

afterEach(() => vi.unstubAllGlobals());

describe("cleanQuestion", () => {
  it("앞뒤 빈칸을 지우고, 빈 글이면 보내지 않는다", () => {
    expect(cleanQuestion("  함덕 어때?  ")).toBe("함덕 어때?");
    expect(cleanQuestion("   ")).toBeNull();
  });

  it("서버 한도(500자)보다 길면 자른다", () => {
    expect(cleanQuestion("가".repeat(MAX_TEXT + 10))?.length).toBe(MAX_TEXT);
  });
});

describe("toServerMessages", () => {
  it("화면용 칸(추천 명소·방식)은 빼고 role·text 만 보낸다", () => {
    const turns: ChatTurn[] = [
      { role: "user", text: "스노쿨링" },
      { role: "model", text: "판포포구요", spots: [], mode: "ai" },
      { role: "user", text: "주차는?" },
    ];
    expect(toServerMessages(turns)).toEqual([
      { role: "user", text: "스노쿨링" },
      { role: "model", text: "판포포구요" },
      { role: "user", text: "주차는?" },
    ]);
  });

  it("최근 20개만 보내고, 사람 질문으로 시작하게 앞의 챗봇 말은 뺀다", () => {
    const turns: ChatTurn[] = Array.from({ length: 25 }, (_, i) => ({ role: i % 2 === 0 ? "user" : "model", text: `말 ${i}` }));
    const sent = toServerMessages(turns);
    expect(sent.length).toBeLessThanOrEqual(MAX_MESSAGES);
    expect(sent[0]).toEqual({ role: "user", text: "말 6" });
    expect(sent.at(-1)).toEqual({ role: "user", text: "말 24" });
  });
});

describe("postChat", () => {
  it("대화를 POST /chat 본문에 담아 보내고 답을 돌려준다", async () => {
    const fetchMock = vi.fn(async () => Response.json({ mode: "ai", reply: "네", spots: [] }));
    vi.stubGlobal("fetch", fetchMock);
    const result = await postChat([{ role: "user", text: "안녕" }]);
    expect(result).toEqual({ ok: true, data: { mode: "ai", reply: "네", spots: [] } });
    const [url, init] = fetchMock.mock.calls[0] as unknown as [string, RequestInit];
    expect(url).toMatch(/\/chat$/);
    expect(init.method).toBe("POST");
    expect(JSON.parse(init.body as string)).toEqual({ messages: [{ role: "user", text: "안녕" }] });
  });

  it("서버가 꺼져 있으면 예외 대신 실패 값을 돌려준다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => { throw new TypeError("fetch failed"); }));
    const result = await postChat([{ role: "user", text: "안녕" }]);
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.status).toBeNull();
  });

  it("잘못된 요청(422)은 상태 번호로 알려 준다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => Response.json({ detail: "틀림" }, { status: 422 })));
    const result = await postChat([{ role: "user", text: "안녕" }]);
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.status).toBe(422);
  });
});
