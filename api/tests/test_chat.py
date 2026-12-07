"""윤슬 도우미 챗봇: 자료 만들기·지어낸 곳 버리기·규칙 답·주소. (진짜 Gemini 는 부르지 않습니다)"""

import json

import httpx
import pytest

import main
from auth import get_optional_user
from config import settings as main_settings
from deps import get_chat_ai, get_sea_service
from schemas import User
from services import chat_limits as limits
from services import gemini
from services.chat import answer, build_system_prompt, pick_spots, rule_reply, sea_lines, spot_line
from services.gemini import GeminiUnavailable, build_request, read_reply
from services.sea import SeaUnavailable
from tests.fakes import SPOTS

SEA = {
    "updated_at": "2026-12-03T10:00",
    "source": "Open-Meteo 날씨·해양 예보 (참고용)",
    "areas": [
        {
            "area": "제주시 앞바다",
            "weather": {"label": "맑음", "icon": "sun", "temp": 12.0},
            "wind": {"speed": 3.1, "gust": 5.0, "direction": "북", "level": "약함"},
            "wave": {"height": 0.4, "period": 5.0, "level": "잔잔"},
            "tides": [{"time": "04:00", "type": "만조", "height": 0.4}],
            "advice": "잔잔한 편이에요. 그래도 구명조끼는 꼭 챙기세요.",
        }
    ],
}


def ask(text: str) -> list[dict]:
    return [{"role": "user", "text": text}]


# ---------- AI 에게 줄 자료 ----------
def test_spot_line_has_id_and_key_facts():
    line = spot_line(SPOTS[3])  # 김녕해수욕장
    assert line.startswith("[4] 김녕해수욕장")
    assert "아이와" in line and "초보" in line and "주차" in line and "지정 해수욕장" in line


def test_system_prompt_contains_all_spots_and_sea():
    prompt = build_system_prompt(SPOTS, SEA)
    assert all(f"[{s['id']}] {s['title']}" in prompt for s in SPOTS)
    assert "파도 0.4m(잔잔)" in prompt and "만조 04:00" in prompt
    assert "목록에 없는 장소" in prompt  # 지어내지 말라는 규칙


def test_sea_lines_without_forecast_says_so():
    assert "예보를 받을 수 없음" in sea_lines(None)


# ---------- 지어낸 곳 버리기 ----------
def test_pick_spots_drops_unknown_and_duplicate_ids():
    picked = pick_spots([4, 999, 4, 8, 1, 3], SPOTS)
    assert [s["id"] for s in picked] == [4, 8, 1]  # 999 는 DB 에 없음, 겹친 4 는 한 번, 최대 3곳


def test_answer_with_ai_keeps_only_db_spots():
    def fake_ai(system, messages):
        assert "[명소 목록]" in system
        return {"reply": "김녕해수욕장을 추천해요.", "spot_ids": [4, 12345]}

    result = answer(ask("아이랑 갈 곳"), SPOTS, SEA, fake_ai)
    assert result["mode"] == "ai"
    assert [s["id"] for s in result["spots"]] == [4]


def test_answer_sends_only_recent_turns():
    seen = {}

    def fake_ai(system, messages):
        seen["messages"] = messages
        return {"reply": "네", "spot_ids": []}

    history = [{"role": "user" if i % 2 == 0 else "model", "text": f"말 {i}"} for i in range(15)]
    answer(history, SPOTS, None, fake_ai)
    # 최근 10개 중 맨 앞의 챗봇 말은 빼서 사람 질문으로 시작합니다
    assert [m["text"] for m in seen["messages"]] == [f"말 {i}" for i in range(6, 15)]


def test_answer_falls_back_to_rule_when_ai_fails():
    def broken_ai(system, messages):
        raise GeminiUnavailable("429")

    result = answer(ask("아이랑 갈 해수욕장"), SPOTS, SEA, broken_ai)
    assert result["mode"] == "rule"
    assert result["spots"]  # 그래도 추천은 나옵니다


def test_answer_logs_why_ai_was_not_used(caplog):
    def broken_ai(system, messages):
        raise GeminiUnavailable("Gemini 가 404 을(를) 돌려줬습니다.")

    with caplog.at_level("WARNING"):
        answer(ask("안녕"), SPOTS, None, broken_ai)
    assert "404" in caplog.text  # 배포 서버 기록에서 원인을 볼 수 있게


# ---------- 규칙 답 (키가 없을 때) ----------
def test_rule_reply_matches_theme_and_place():
    result = rule_reply("서귀포에서 스노쿨링 할 곳", SPOTS, None)
    ids = result["spot_ids"]
    assert ids[0] in (2, 11)  # 서귀포 + 스노쿨링 둘 다 맞는 곳이 먼저
    assert set(ids[:2]) == {2, 11}


def test_rule_reply_finds_spot_by_name():
    assert rule_reply("함덕 어때요?", SPOTS, None)["spot_ids"][0] == 8


def test_rule_reply_sea_and_safety():
    reply = rule_reply("오늘 파도 어때? 준비물도 알려줘", SPOTS, SEA)["reply"]
    assert "파도 0.4m" in reply and "122" in reply
    assert "볼 수 없어요" in rule_reply("오늘 파도 어때?", SPOTS, None)["reply"]


def test_rule_reply_unknown_question_gives_help():
    result = rule_reply("안녕", SPOTS, None)
    assert result["spot_ids"] == [] and "물어보세요" in result["reply"]


# ---------- Gemini 요청·응답 모양 ----------
def test_build_request_maps_roles_and_asks_json():
    body = build_request("지시", [{"role": "user", "text": "안녕"}, {"role": "model", "text": "네"}])
    assert body["systemInstruction"]["parts"][0]["text"] == "지시"
    assert [c["role"] for c in body["contents"]] == ["user", "model"]
    assert body["generationConfig"]["responseMimeType"] == "application/json"
    assert body["generationConfig"]["thinkingConfig"] == {"thinkingLevel": "low"}  # 20초 안에 답하게


def test_read_reply_skips_thought_parts():
    body = {"candidates": [{"content": {"parts": [
        {"text": "생각 중...", "thought": True},
        {"text": json.dumps({"reply": "추천해요", "spot_ids": [4]})},
    ]}}]}
    assert read_reply(body) == {"reply": "추천해요", "spot_ids": [4]}


@pytest.mark.parametrize("body", [{}, {"candidates": []}, {"candidates": [{"content": {"parts": [{"text": "그냥 글"}]}}]}])
def test_read_reply_rejects_bad_shapes(body):
    with pytest.raises(GeminiUnavailable):
        read_reply(body)


def test_ask_gemini_sends_key_in_header_not_url(monkeypatch):
    seen = {}

    def handler(request: httpx.Request):
        seen["url"] = str(request.url)
        seen["key"] = request.headers.get("x-goog-api-key")
        text = json.dumps({"reply": "네", "spot_ids": []})
        return httpx.Response(200, json={"candidates": [{"content": {"parts": [{"text": text}]}}]})

    monkeypatch.setattr(gemini.settings, "gemini_api_key", "test-key")
    monkeypatch.setattr(gemini, "_http", httpx.Client(transport=httpx.MockTransport(handler)))
    assert gemini.ask_gemini("지시", ask("안녕"))["reply"] == "네"
    assert seen["key"] == "test-key" and "test-key" not in seen["url"]


def test_ask_gemini_error_status_becomes_unavailable(monkeypatch):
    monkeypatch.setattr(gemini, "_http", httpx.Client(transport=httpx.MockTransport(lambda r: httpx.Response(429))))
    with pytest.raises(GeminiUnavailable, match="429"):
        gemini.ask_gemini("지시", ask("안녕"))


# ---------- 주소 POST /chat ----------
@pytest.fixture
def no_sea():
    def broken():
        raise SeaUnavailable("꺼짐")

    main.app.dependency_overrides[get_sea_service] = lambda: broken
    yield
    main.app.dependency_overrides.pop(get_sea_service, None)


def test_chat_without_login_uses_rule(client, no_sea):
    response = client.post("/chat", json={"messages": ask("아이랑 갈 해수욕장 알려줘")})
    assert response.status_code == 200
    body = response.json()
    assert body["mode"] == "rule"
    assert 1 <= len(body["spots"]) <= 3
    assert "아이와" in body["spots"][0]["theme_tags"]
    assert body["usage"]["logged_in"] is False and "로그인" in body["usage"]["notice"]


def test_chat_with_fake_ai(client, no_sea, monkeypatch):
    monkeypatch.setattr(main_settings, "gemini_api_key", "server-key")
    main.app.dependency_overrides[get_chat_ai] = lambda: lambda system, messages, key: {"reply": "판포포구요.", "spot_ids": [1]}
    main.app.dependency_overrides[get_optional_user] = lambda: User(id="u1")
    try:
        body = client.post("/chat", json={"messages": ask("스노쿨링")}).json()
    finally:
        main.app.dependency_overrides.pop(get_chat_ai, None)
        main.app.dependency_overrides.pop(get_optional_user, None)
    assert body["mode"] == "ai" and body["reply"] == "판포포구요."
    assert body["spots"][0]["title"] == "판포포구"
    assert body["usage"] == {"logged_in": True, "key_source": "server", "free_total": 3, "free_left": 2, "notice": None}


@pytest.mark.parametrize(
    "messages",
    [
        [],
        [{"role": "user", "text": ""}],
        [{"role": "user", "text": "가" * 501}],
        [{"role": "user", "text": "안녕"}, {"role": "model", "text": "네"}],  # 마지막이 사람 질문이 아님
        [{"role": "admin", "text": "안녕"}],
        [{"role": "user", "text": "안녕"}] * 21,
    ],
)
def test_chat_rejects_bad_requests(client, messages):
    assert client.post("/chat", json={"messages": messages}).status_code == 422


def test_spoofed_forwarded_for_does_not_bypass_ip_limit(client, no_sea, monkeypatch):
    # 직접 실행(behind_proxy=False)에서는 X-Forwarded-For 를 매번 바꿔도 같은 사람으로 셉니다. (보안 진단 #4)
    monkeypatch.setattr(main_settings, "behind_proxy", False)
    body = {"messages": ask("판포포구 어때?")}
    for i in range(limits.PER_MINUTE):
        assert client.post("/chat", json=body, headers={"X-Forwarded-For": f"9.9.9.{i}"}).status_code == 200
    assert client.post("/chat", json=body, headers={"X-Forwarded-For": "9.9.9.99"}).status_code == 429
