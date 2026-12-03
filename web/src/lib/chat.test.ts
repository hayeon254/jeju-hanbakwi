import { afterEach, describe, expect, it, vi } from "vitest";
import { MAX_MESSAGES, MAX_TEXT, chatHeaders, cleanQuestion, toServerMessages, usageLabel, type ChatTurn } from "./chat";
import { postChat } from "./chat-api";

afterEach(() => vi.unstubAllGlobals());

const NO_AUTH = { token: null, userKey: null };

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
    const result = await postChat([{ role: "user", text: "안녕" }], NO_AUTH);
    expect(result).toEqual({ ok: true, data: { mode: "ai", reply: "네", spots: [] } });
    const [url, init] = fetchMock.mock.calls[0] as unknown as [string, RequestInit];
    expect(url).toMatch(/\/chat$/);
    expect(init.method).toBe("POST");
    expect(JSON.parse(init.body as string)).toEqual({ messages: [{ role: "user", text: "안녕" }] });
  });

  it("서버가 꺼져 있으면 예외 대신 실패 값을 돌려준다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => { throw new TypeError("fetch failed"); }));
    const result = await postChat([{ role: "user", text: "안녕" }], NO_AUTH);
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.status).toBeNull();
  });

  it("잘못된 요청(422)은 상태 번호로 알려 준다", async () => {
    vi.stubGlobal("fetch", vi.fn(async () => Response.json({ detail: "틀림" }, { status: 422 })));
    const result = await postChat([{ role: "user", text: "안녕" }], NO_AUTH);
    expect(result.ok).toBe(false);
    if (!result.ok) expect(result.status).toBe(422);
  });
});

describe("이용 규칙(로그인 · 본인 키)", () => {
  const usage = { logged_in: true, key_source: "server" as const, free_total: 3, free_left: 2, notice: null };

  it("chatHeaders: 토큰·키가 있을 때만 머리글을 붙인다", () => {
    expect(chatHeaders(null, null)).toEqual({ "Content-Type": "application/json" });
    expect(chatHeaders("tok", "AIzaKey_1234567890abcdef")).toEqual({
      "Content-Type": "application/json",
      Authorization: "Bearer tok",
      "X-Gemini-Key": "AIzaKey_1234567890abcdef",
    });
  });

  it("usageLabel: 키가 있으면 로그인과 상관없이 내 키, 로그인 전엔 없음, 아니면 남은 무료 횟수", () => {
    expect(usageLabel(usage, false, false)).toBeNull();
    expect(usageLabel(null, true, false)).toBe("내 Gemini 키로 AI 답변 중"); // 로그인 없이도 키는 씀
    expect(usageLabel(usage, true, true)).toBe("내 Gemini 키로 AI 답변 중");
    expect(usageLabel(usage, false, true)).toBe("무료 AI 답변 2/3번 남음");
    expect(usageLabel(null, false, true)).toBe("AI 답변 3번 무료");
  });

  it("postChat: 토큰·키를 머리글로 보내고, 429 의 안내 글을 그대로 돌려준다", async () => {
    const fetchMock = vi.fn().mockResolvedValue(new Response(JSON.stringify({ detail: "질문이 너무 잦아요." }), { status: 429 }));
    vi.stubGlobal("fetch", fetchMock);
    const result = await postChat([{ role: "user", text: "안녕" }], { token: "tok", userKey: "AIzaKey_1234567890abcdef" });
    const sent = fetchMock.mock.calls[0][1].headers;
    expect(sent.Authorization).toBe("Bearer tok");
    expect(sent["X-Gemini-Key"]).toBe("AIzaKey_1234567890abcdef");
    expect(result).toEqual({ ok: false, status: 429, message: "질문이 너무 잦아요." });
  });
});
