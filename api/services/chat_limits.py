"""윤슬 도우미를 누가 · 어떤 키로 · 얼마나 쓸 수 있는지 정합니다. (docs/api.md 의 POST /chat 표)

  본인 키 있음(로그인 무관)   → 본인 키로 AI (무료 횟수 안 줄어듦)
  로그인 안 함                → 낱말 찾기 + 로그인 안내
  로그인 + 무료 남음(3번)     → 서버 키로 AI
  무료 다 씀 · 서버 하루 한도 → 낱말 찾기 + 키 입력 안내

무료 횟수는 DB 의 chat_usage 표에서 "서버 키로 AI 가 답한 줄"을 세어 압니다.
DB 를 읽지 못하면 셀 수 없으니 서버 키는 쓰지 않습니다(무료가 끝없이 쓰이는 것을 막으려고).
"""

import logging
import time
from collections import defaultdict, deque
from datetime import datetime, timedelta, timezone

from fastapi import HTTPException

from config import settings

log = logging.getLogger("chat")

FREE_CHATS = 3        # 1인 무료 AI 답 횟수 (평생)
PER_MINUTE = 10       # 한 사람(또는 IP)이 1분에 보낼 수 있는 질문 수
KOREA = timezone(timedelta(hours=9))
EPOCH = "2000-01-01T00:00:00+00:00"  # "처음부터" 셀 때 쓰는 시각

NEED_LOGIN = "로그인하면 AI 답변을 3번 무료로 써 볼 수 있어요."
NEED_KEY = "무료 AI 답변 3번을 다 썼어요. 본인 Gemini 키를 넣으면 계속 AI 로 답해 드려요."
DAILY_FULL = "오늘 준비한 무료 AI 답변이 모두 소진됐어요. 본인 Gemini 키를 넣거나 내일 다시 써 주세요."
CANNOT_COUNT = "지금은 사용 횟수를 확인할 수 없어 간단 답변으로 답했어요."
BAD_USER_KEY = "넣은 Gemini 키로 AI 를 부르지 못했어요. 키를 다시 확인해 주세요."
TOO_MANY = "질문이 너무 잦아요. 1분 뒤에 다시 물어봐 주세요."

# 로그인 안 한 사람은 DB 에 누구인지 남지 않아 IP 로 셉니다. 서버 메모리에만 있어
# 서버가 여러 개로 늘거나 다시 켜지면 초기화됩니다(대충 막는 용도. AI 를 쓰지 않아 비용은 없습니다).
_recent_by_ip: dict[str, deque] = defaultdict(deque)


def now_utc() -> datetime:
    return datetime.now(timezone.utc)


def korea_midnight(now: datetime) -> str:
    """오늘(한국 날짜) 0시를 DB 에 물을 글자로."""
    day = now.astimezone(KOREA).date()
    return datetime(day.year, day.month, day.day, tzinfo=KOREA).astimezone(timezone.utc).isoformat()


def client_ip(headers, host: str | None, behind_proxy: bool) -> str:
    """요청한 곳의 IP. headers 는 요청 머리글(소문자 이름으로 .get 할 수 있는 것).

    behind_proxy=True(Vercel 배포): Vercel 이 직접 채우는 x-vercel-forwarded-for · x-real-ip 를 먼저 봅니다.
    x-forwarded-for 는 보내는 사람이 아무 값이나 넣을 수 있어 마지막 수단으로만 씁니다.
    behind_proxy=False(내 컴퓨터에서 직접 실행): 앞단이 없어 머리글은 모두 위조될 수 있으므로 연결한 곳(host)만 믿습니다.
    왜: 머리글만 바꿔 1분 제한을 피하지 못하게 하려고. (docs/security-review.md #4)
    """
    if behind_proxy:
        for name in ("x-vercel-forwarded-for", "x-real-ip", "x-forwarded-for"):
            value = headers.get(name)
            if value and value.split(",")[0].strip():
                return value.split(",")[0].strip()
    return host or "unknown"


def check_ip_rate(ip: str, clock=time.monotonic) -> None:
    """로그인 안 한 사람: 같은 IP 에서 1분에 PER_MINUTE 번을 넘으면 429."""
    now = clock()
    recent = _recent_by_ip[ip]
    while recent and now - recent[0] > 60:
        recent.popleft()
    if len(recent) >= PER_MINUTE:
        raise HTTPException(status_code=429, detail=TOO_MANY)
    recent.append(now)


def check_user_rate(repo, user_id: str, now: datetime) -> None:
    """로그인한 사람: 최근 1분 동안 남긴 줄이 PER_MINUTE 개 이상이면 429. 셀 수 없으면 막지 않습니다."""
    try:
        count = repo.count_chat_usage((now - timedelta(minutes=1)).isoformat(), user_id=user_id)
    except Exception as error:
        log.warning("1분 횟수를 세지 못했습니다: %s", error)
        return
    if count >= PER_MINUTE:
        raise HTTPException(status_code=429, detail=TOO_MANY)


def free_left(repo, user_id: str) -> int:
    """남은 무료 횟수. DB 를 읽지 못하면 예외가 그대로 올라갑니다."""
    used = repo.count_chat_usage(EPOCH, user_id=user_id, key_source="server", mode="ai")
    return max(0, FREE_CHATS - used)


def server_key_full(repo, now: datetime) -> bool:
    """서버 키의 오늘 전체 한도가 찼는가."""
    used = repo.count_chat_usage(korea_midnight(now), key_source="server", mode="ai")
    return used >= settings.chat_server_daily_limit


def decide(repo, user_id: str | None, user_key: str | None, has_server_key: bool, now: datetime) -> dict:
    """이번 질문에 쓸 키를 정합니다. → {"key_source", "free_left", "notice"}

    key_source: "user"(본인 키) · "server"(서버 키) · "none"(AI 안 씀, 낱말 찾기)
    """
    if user_id is None:
        # 본인 키는 우리 비용이 들지 않아 로그인 없이도 씁니다(1분 10번 제한은 IP 로 그대로).
        if user_key:
            return {"key_source": "user", "free_left": None, "notice": None}
        return {"key_source": "none", "free_left": None, "notice": NEED_LOGIN}
    try:
        left = free_left(repo, user_id)
    except Exception as error:
        log.warning("무료 횟수를 세지 못했습니다(chat_usage 표 확인): %s", error)
        if user_key:
            return {"key_source": "user", "free_left": None, "notice": None}
        return {"key_source": "none", "free_left": None, "notice": CANNOT_COUNT}
    if user_key:
        return {"key_source": "user", "free_left": left, "notice": None}
    if left <= 0 or not has_server_key:
        return {"key_source": "none", "free_left": left, "notice": NEED_KEY}
    try:
        full = server_key_full(repo, now)
    except Exception as error:
        log.warning("서버 키 하루 사용량을 세지 못했습니다: %s", error)
        return {"key_source": "none", "free_left": left, "notice": CANNOT_COUNT}
    if full:
        return {"key_source": "none", "free_left": left, "notice": DAILY_FULL}
    return {"key_source": "server", "free_left": left, "notice": None}


def record(repo, user_id: str | None, key_source: str, mode: str) -> None:
    """사용 기록 한 줄. 적지 못해도 답은 그대로 돌려줍니다. (질문 글·키는 적지 않습니다)"""
    try:
        repo.add_chat_usage({"user_id": user_id, "key_source": key_source, "mode": mode})
    except Exception as error:
        log.warning("챗봇 사용 기록 실패(답은 그대로 돌려줍니다): %s", error)
