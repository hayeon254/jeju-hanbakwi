"""윤슬 도우미 이용 규칙: 로그인 · 무료 3번 · 본인 키 · 1분 10번 · 서버 하루 한도. (진짜 Gemini·DB 는 부르지 않습니다)"""

from datetime import datetime, timezone

import pytest
from fastapi import HTTPException

import main
from auth import get_optional_user
from config import settings
from deps import get_chat_ai, get_sea_service
from schemas import User
from services import chat_limits as limits
from services.chat import chat
from services.gemini import GeminiUnavailable
from services.sea import SeaUnavailable
from tests.fakes import FakeRepo

NOW = datetime(2026, 12, 3, 5, 0, tzinfo=timezone.utc)  # 한국 14시
USER_KEY = "AIzaUserOwnKey_1234567890abcdef"


def ask(text="스노쿨링 할 곳"):
    return [{"role": "user", "text": text}]


def no_sea():
    raise SeaUnavailable("꺼짐")


class FakeAi:
    """부를 때 받은 키를 적어 두는 가짜 AI. fail=True 면 Gemini 가 멈춘 것처럼."""

    def __init__(self, fail=False):
        self.keys = []
        self.fail = fail

    def __call__(self, system, messages, key):
        self.keys.append(key)
        if self.fail:
            raise GeminiUnavailable("Gemini 가 400 을(를) 돌려줬습니다.")
        return {"reply": "판포포구요.", "spot_ids": [1]}


@pytest.fixture
def server_key(monkeypatch):
    monkeypatch.setattr(settings, "gemini_api_key", "server-key")


def run(repo, ai, user_id="u1", user_key=None, ip="1.2.3.4"):
    return chat(ask(), repo, no_sea, ai, user_id=user_id, user_key=user_key, ip=ip, now=NOW)


# ---------- 누가 어떤 키로 ----------
def test_not_logged_in_never_calls_ai(server_key):
    repo, ai = FakeRepo(), FakeAi()
    result = run(repo, ai, user_id=None)
    assert result["mode"] == "rule" and ai.keys == []
    assert result["usage"]["notice"] == limits.NEED_LOGIN and result["usage"]["free_left"] is None


def test_user_key_works_without_login(server_key):
    repo, ai = FakeRepo(), FakeAi()
    result = run(repo, ai, user_id=None, user_key=USER_KEY)
    assert ai.keys == [USER_KEY] and result["mode"] == "ai"
    assert result["usage"]["key_source"] == "user" and result["usage"]["logged_in"] is False


def test_three_free_answers_then_asks_for_key(server_key):
    repo, ai = FakeRepo(), FakeAi()
    lefts = [run(repo, ai)["usage"]["free_left"] for _ in range(3)]
    assert lefts == [2, 1, 0]
    assert ai.keys == [None, None, None]  # None = 서버 키

    fourth = run(repo, ai)
    assert fourth["mode"] == "rule" and len(ai.keys) == 3  # 4번째는 AI 를 부르지 않음
    assert fourth["usage"]["notice"] == limits.NEED_KEY and fourth["usage"]["key_source"] == "none"


def test_free_count_is_per_user(server_key):
    repo, ai = FakeRepo(), FakeAi()
    for _ in range(3):
        run(repo, ai, user_id="u1")
    assert run(repo, ai, user_id="u2")["usage"]["free_left"] == 2


def test_user_key_is_used_and_does_not_spend_free(server_key):
    repo, ai = FakeRepo(), FakeAi()
    result = run(repo, ai, user_key=USER_KEY)
    assert ai.keys == [USER_KEY]
    assert result["mode"] == "ai" and result["usage"]["key_source"] == "user"
    assert result["usage"]["free_left"] == 3


def test_user_key_works_after_free_is_gone(server_key):
    repo, ai = FakeRepo(), FakeAi()
    for _ in range(3):
        run(repo, ai)
    assert run(repo, ai, user_key=USER_KEY)["mode"] == "ai"


def test_bad_user_key_falls_back_with_notice(server_key):
    repo = FakeRepo()
    result = run(repo, FakeAi(fail=True), user_key=USER_KEY)
    assert result["mode"] == "rule" and result["usage"]["notice"] == limits.BAD_USER_KEY


def test_failed_server_ai_does_not_spend_free(server_key):
    repo = FakeRepo()
    result = run(repo, FakeAi(fail=True))
    assert result["mode"] == "rule" and result["usage"]["free_left"] == 3


def test_no_server_key_asks_for_user_key():
    result = run(FakeRepo(), FakeAi())  # 서버에 GEMINI_API_KEY 없음
    assert result["mode"] == "rule" and result["usage"]["notice"] == limits.NEED_KEY


def test_server_daily_limit(server_key, monkeypatch):
    monkeypatch.setattr(settings, "chat_server_daily_limit", 2)
    repo, ai = FakeRepo(), FakeAi()
    run(repo, ai, user_id="a")
    run(repo, ai, user_id="b")
    result = run(repo, ai, user_id="c")  # c 는 무료가 남았지만 오늘 전체 한도가 참
    assert result["mode"] == "rule" and result["usage"]["notice"] == limits.DAILY_FULL


def test_usage_rows_have_no_text_or_key(server_key):
    repo = FakeRepo()
    run(repo, FakeAi(), user_key=USER_KEY)
    assert set(repo.chat_usage[0]) == {"user_id", "key_source", "mode", "created_at"}


def test_db_unreadable_means_no_server_key(server_key):
    class BrokenRepo(FakeRepo):
        def count_chat_usage(self, *args, **kwargs):
            raise RuntimeError("chat_usage 표 없음")

    repo, ai = BrokenRepo(), FakeAi()
    result = run(repo, ai)
    assert result["mode"] == "rule" and ai.keys == [] and result["usage"]["notice"] == limits.CANNOT_COUNT
    assert run(repo, ai, user_key=USER_KEY)["mode"] == "ai"  # 본인 키는 그래도 씀


# ---------- 1분 10번 ----------
def test_ip_rate_limit():
    clock = iter(range(100)).__next__  # 1초씩 흐르는 시계
    for _ in range(limits.PER_MINUTE):
        limits.check_ip_rate("9.9.9.9", clock)
    with pytest.raises(HTTPException) as error:
        limits.check_ip_rate("9.9.9.9", clock)
    assert error.value.status_code == 429
    limits.check_ip_rate("8.8.8.8", clock)  # 다른 IP 는 따로


def test_user_rate_limit(server_key):
    repo, ai = FakeRepo(), FakeAi()
    for _ in range(limits.PER_MINUTE):
        run(repo, ai, user_key=USER_KEY)
    with pytest.raises(HTTPException) as error:
        chat(ask(), repo, no_sea, ai, user_id="u1", user_key=USER_KEY)  # 지금 시각 기준 최근 1분
    assert error.value.status_code == 429


def test_client_ip_behind_vercel_prefers_vercel_headers():
    headers = {"x-forwarded-for": "6.6.6.6", "x-real-ip": "4.4.4.4", "x-vercel-forwarded-for": "3.3.3.3, 10.0.0.1"}
    assert limits.client_ip(headers, "10.0.0.1", behind_proxy=True) == "3.3.3.3"
    assert limits.client_ip({"x-real-ip": "4.4.4.4", "x-forwarded-for": "6.6.6.6"}, "10.0.0.1", behind_proxy=True) == "4.4.4.4"
    assert limits.client_ip({"x-forwarded-for": "5.5.5.5, 10.0.0.1"}, "10.0.0.1", behind_proxy=True) == "5.5.5.5"
    assert limits.client_ip({}, "10.0.0.1", behind_proxy=True) == "10.0.0.1"


def test_client_ip_without_proxy_ignores_spoofable_headers():
    # 직접 실행이면 머리글을 바꿔도 연결한 곳의 IP 로 셉니다(제한 피하기 막기)
    spoofed = {"x-forwarded-for": "1.2.3.4", "x-real-ip": "1.2.3.4", "x-vercel-forwarded-for": "1.2.3.4"}
    assert limits.client_ip(spoofed, "127.0.0.1", behind_proxy=False) == "127.0.0.1"
    assert limits.client_ip({}, None, behind_proxy=False) == "unknown"


def test_korea_midnight():
    assert limits.korea_midnight(NOW) == "2026-12-02T15:00:00+00:00"


# ---------- 주소 POST /chat ----------
@pytest.fixture
def logged_in():
    main.app.dependency_overrides[get_optional_user] = lambda: User(id="u1")
    main.app.dependency_overrides[get_sea_service] = lambda: no_sea
    yield
    main.app.dependency_overrides.clear()


def test_endpoint_passes_user_key_header(client, logged_in):
    ai = FakeAi()
    main.app.dependency_overrides[get_chat_ai] = lambda: ai
    body = client.post("/chat", json={"messages": ask()}, headers={"X-Gemini-Key": USER_KEY}).json()
    assert ai.keys == [USER_KEY] and body["usage"]["key_source"] == "user"


def test_endpoint_rejects_bad_key_shape(client, logged_in):
    response = client.post("/chat", json={"messages": ask()}, headers={"X-Gemini-Key": "short-key"})
    assert response.status_code == 422


def test_endpoint_returns_429_when_too_many(client):
    main.app.dependency_overrides[get_sea_service] = lambda: no_sea
    codes = [client.post("/chat", json={"messages": ask("안녕")}).status_code for _ in range(limits.PER_MINUTE + 1)]
    assert codes[:-1] == [200] * limits.PER_MINUTE and codes[-1] == 429
