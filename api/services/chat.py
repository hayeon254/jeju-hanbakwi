"""윤슬 도우미 챗봇: 물놀이 명소 추천 · 오늘 바다 · 안전 질문에 답합니다. (POST /chat, docs/api.md)

흐름
  1. DB 의 명소 목록과 오늘의 바다 예보를 모읍니다.
  2. 그 자료를 "시스템 지시"에 넣어 Gemini 에게 묻습니다. → AI 는 목록 안에서만 추천합니다.
  3. AI 가 고른 번호 중 DB 에 있는 것만 남깁니다. (지어낸 곳은 버립니다)
  4. 키가 없거나 AI 가 응답하지 않으면 낱말 찾기 규칙으로 답합니다. (mode = "rule")

"남자친구랑 서쪽 드라이브"처럼 정해 둔 낱말(services/conditions.py)이 들어 있으면,
AI 를 쓰든 안 쓰든 먼저 그 조건에 맞는 명소를 서버가 직접 골라 후보로 씁니다. 그래서 추천이 늘 조건에 맞습니다.

AI 부르기(ask_ai)와 예보(get_sea)는 밖에서 넣어 줍니다. 그래서 테스트는 인터넷 없이 가짜로 돌립니다.
"""

import logging
from datetime import datetime
from typing import Callable

from config import settings
from services import chat_limits as limits

from services.conditions import find_spots, labels, read_conditions
from services.gemini import GeminiUnavailable
from services.sea import SeaUnavailable

log = logging.getLogger(__name__)

MAX_SPOTS = 3  # 한 번에 추천하는 명소 수. 많으면 고르기 어렵습니다.
MAX_TURNS = 10  # AI 에게 보내는 최근 대화 수. 길수록 느리고 사용량이 늘어납니다.

LEVEL_KO = {"beginner": "초보", "intermediate": "중급", "advanced": "상급"}


# ---------- AI 에게 줄 자료 ----------
def spot_line(spot: dict) -> str:
    """명소 하나 → AI 가 읽을 한 줄. 꼭 필요한 칸만 넣어 요청을 짧게 유지합니다."""
    amenities = [name for key, name in (("has_parking", "주차"), ("has_toilet", "화장실"), ("has_shower", "샤워"), ("has_store", "매점")) if spot.get(key)]
    parts = [
        f"[{spot['id']}] {spot['title']}",
        f"{spot.get('category', '')} · {spot.get('area', '')} {spot.get('coast', '')}",
        f"난이도 {LEVEL_KO.get(spot.get('level', ''), '초보')}",
        f"수심 {spot['depth']}" if spot.get("depth") else "",
        "테마 " + ", ".join(spot.get("theme_tags") or []),
        "누구랑 " + ", ".join(spot["companions"]) if spot.get("companions") else "",
        "뭐할 때 " + ", ".join(spot["purposes"]) if spot.get("purposes") else "",
        f"한라산 {spot['side']}" if spot.get("side") else "",
        spot.get("water_type") or "",
        "시설 " + ", ".join(amenities) if amenities else "",
        "지정 해수욕장" if spot.get("official_beach") else "",
        spot.get("one_liner", ""),
        "주의: " + " / ".join(spot.get("cautions") or []) if spot.get("cautions") else "",
    ]
    return " | ".join(p for p in parts if p)


def sea_lines(sea: dict | None) -> str:
    """오늘의 바다 예보 → 몇 줄. 예보가 없으면 없다고 적어 AI 가 지어내지 않게 합니다."""
    if not sea:
        return "지금은 바다 예보를 받을 수 없음. 날씨·파도를 물으면 '지금은 예보를 볼 수 없다'고 답할 것."
    lines = [f"예보 시각 {sea['updated_at']} ({sea['source']})"]
    for area in sea["areas"]:
        tides = ", ".join(f"{t['type']} {t['time']}" for t in area["tides"]) or "정보 없음"
        lines.append(
            f"- {area['area']}: {area['weather']['label']} {area['weather']['temp']}°C, "
            f"바람 {area['wind']['direction']}풍 {area['wind']['speed']}m/s({area['wind']['level']}), "
            f"파도 {area['wave']['height']}m({area['wave']['level']}), 물때 {tides}. 한마디: {area['advice']}"
        )
    return "\n".join(lines)


def match_lines(wanted: list[str], found: list[dict], dropped: list[str]) -> str:
    """서버가 낱말 표로 알아들은 조건과 그에 맞는 후보. AI 는 이 후보 안에서 고릅니다."""
    if not wanted:
        return "(알아들은 조건 없음. 대화 흐름을 보고 명소 목록에서 고를 것)"
    lines = ["조건: " + " ".join(f"#{tag}" for tag in wanted)]
    if found:
        lines.append("후보 번호(많이 찾는 순): " + ", ".join(str(s["id"]) for s in found) + " — 이 안에서만 추천할 것")
    if dropped:
        lines.append("맞는 곳이 없어 내려놓은 조건: " + " ".join(f"#{tag}" for tag in dropped) + " — 이 조건은 맞추지 못했다고 말할 것")
    return "\n".join(lines)


def build_system_prompt(spots: list[dict], sea: dict | None, match: str = "(알아들은 조건 없음)") -> str:
    """챗봇이 할 일과 지킬 것, 그리고 답할 때 쓸 자료."""
    spot_text = "\n".join(spot_line(s) for s in spots) or "(명소 자료 없음)"
    return f"""너는 제주 물놀이 명소 안내 서비스 "윤슬 제주"의 챗봇 "윤슬 도우미"야.

할 일
1. 사용자의 조건(지역, 아이와, 스노쿨링, 주차, 해녀·카약·낚시 체험, 드라이브 등)에 맞는 명소를 [명소 목록]에서 골라 추천한다. 최대 {MAX_SPOTS}곳.
2. 오늘 바다(날씨·바람·파도·물때)를 물으면 [오늘의 바다] 예보로 답한다. 예보는 참고용이라고 덧붙인다.
3. 안전·준비물을 물으면 답한다. 파도·바람이 세면 들어가지 말라고 분명히 말한다. 사고·응급은 119, 바다 사고는 해양경찰 122.
4. 물놀이·제주 바다와 상관없는 질문은 한 문장으로 정중히 돌려보내고, 할 수 있는 일을 알려 준다.

지킬 것
- 명소는 [명소 목록]에 있는 곳만 말한다. 목록에 없는 장소·가게·가격·운영 시간은 지어내지 않는다. 모르면 모른다고 한다.
- 해녀 작업장·마을 어장·보호구역은 들어가거나 해산물을 가져가면 안 된다고 알려 준다.
- 수심·난이도는 안내용 예시 값이라 실제와 다를 수 있다.
- 한국어 존댓말(~해요)로, 3~5문장 안으로 짧게 답한다. 마크다운 기호(*, #)는 쓰지 않는다.
- spot_ids 에는 답에서 추천한 명소의 번호만 넣는다. 추천하지 않았으면 빈 목록.

[명소 목록] (형식: [번호] 이름 | 분류·지역 | ...)
{spot_text}

[오늘의 바다]
{sea_lines(sea)}

[이번 질문에서 알아들은 조건]
{match}
"""


def pick_spots(ids: list[int], spots: list[dict]) -> list[dict]:
    """AI 가 고른 번호 → DB 의 명소. 목록에 없는 번호(지어낸 곳)와 겹친 번호는 버립니다."""
    by_id = {s["id"]: s for s in spots}
    picked: list[dict] = []
    for spot_id in ids:
        spot = by_id.get(spot_id)
        if spot and spot not in picked:
            picked.append(spot)
    return picked[:MAX_SPOTS]


# ---------- AI 를 쓸 수 없을 때: 낱말 찾기 규칙 ----------
# 질문 낱말 → 명소의 테마 태그
TAG_WORDS = {
    "아이": "아이와", "가족": "아이와", "얕": "아이와",
    "스노": "스노쿨링", "물고기": "스노쿨링",
    "주차": "주차 편한",
    "해녀": "해녀 체험",
    "카약": "카약·배 체험", "배 타": "카약·배 체험", "요트": "카약·배 체험", "잠수함": "카약·배 체험", "유람선": "카약·배 체험", "제트보트": "카약·배 체험",
    "낚시": "낚시 체험",
    "풍경": "바다 풍경", "경치": "바다 풍경", "절경": "바다 풍경",
    "드라이브": "드라이브", "해안도로": "드라이브",
    "해수욕": "해수욕", "수영": "해수욕",
}
PLACE_WORDS = ["제주시", "서귀포", "동쪽", "서쪽", "남쪽", "북쪽"]
SEA_WORDS = ["파도", "바람", "날씨", "물때", "만조", "간조", "기온", "바다 상태"]
SAFETY_WORDS = ["안전", "위험", "준비물", "구명", "해파리", "사고", "응급", "다쳤"]


def score_spot(question: str, spot: dict) -> int:
    """질문과 명소가 얼마나 맞는지 점수. 이름이 나오면 크게, 테마·지역이 맞으면 조금."""
    score = 0
    name = spot["title"].replace("해수욕장", "").replace("해변", "")
    if spot["title"] in question or (len(name) >= 2 and name in question):
        score += 5
    tags = set(spot.get("theme_tags") or [])
    score += 2 * len({tag for word, tag in TAG_WORDS.items() if word in question and tag in tags})
    place = f"{spot.get('area', '')} {spot.get('coast', '')}"
    score += sum(1 for word in PLACE_WORDS if word in question and word in place)
    return score


def hashtags(tags: list[str]) -> str:
    return " ".join(f"#{tag}" for tag in tags)


def rule_reply(question: str, spots: list[dict], sea: dict | None, match: tuple[list[str], list[dict], list[str]] = ([], [], [])) -> dict:
    """AI 없이 답하기. 알아들은 조건이 있으면 그 조건에 맞는 곳, 없으면 낱말 점수 순.
    날씨·안전 낱말이 있으면 그 안내를 덧붙입니다. match = (알아들은 조건, 맞는 명소, 내려놓은 조건)"""
    wanted, found, dropped = match
    lines = []
    if wanted:
        ranked = found[:MAX_SPOTS]
        if ranked:
            lines.append(f"{hashtags(wanted)} 조건으로 찾은 곳이에요: " + ", ".join(s["title"] for s in ranked) + ".")
        if dropped:
            lines.append(f"{hashtags(dropped)} 조건까지 맞는 곳은 없어서, 그 조건은 빼고 찾았어요.")
    else:
        scored = [(score_spot(question, s), s.get("search_count") or 0, s) for s in spots]
        ranked = [s for score, _, s in sorted(scored, key=lambda x: (-x[0], -x[1])) if score > 0][:MAX_SPOTS]
        if ranked:
            lines.append("말씀하신 조건으로 찾아본 곳이에요: " + ", ".join(s["title"] for s in ranked) + ".")
    if any(word in question for word in SEA_WORDS):
        if sea:
            lines.extend(f"{a['area']}는 파도 {a['wave']['height']}m, 바람 {a['wind']['speed']}m/s예요. {a['advice']}" for a in sea["areas"])
        else:
            lines.append("지금은 바다 예보를 볼 수 없어요. 기상청 해양 날씨를 확인해 주세요.")
    if any(word in question for word in SAFETY_WORDS):
        lines.append("구명조끼와 아쿠아슈즈를 챙기고, 혼자 들어가지 마세요. 사고가 나면 119, 바다 사고는 해양경찰 122예요.")
    if not lines:
        lines.append("누구랑, 뭐 하러 가세요? '남자친구랑 서쪽 드라이브', '아이랑 동쪽 물놀이', '오늘 파도 어때?'처럼 물어보세요.")
    return {"reply": " ".join(lines), "spot_ids": [s["id"] for s in ranked]}


# ---------- 답하기 ----------
AskAi = Callable[[str, list[dict]], dict]


def recent_turns(messages: list[dict]) -> list[dict]:
    """최근 대화만 남깁니다. 앞쪽이 챗봇 말로 시작하면 빼서 늘 사람 질문으로 시작하게 합니다(Gemini 가 그 순서를 기대합니다)."""
    recent = messages[-MAX_TURNS:]
    while recent and recent[0]["role"] != "user":
        recent = recent[1:]
    return recent


def answer(messages: list[dict], spots: list[dict], sea: dict | None, ask_ai: AskAi | None) -> dict:
    """대화 → {"mode", "reply", "conditions", "spots"}. AI 가 안 되면 규칙으로 바꿔 답합니다(화면이 비지 않게)."""
    question = messages[-1]["text"]
    conditions = read_conditions(question)
    wanted = labels(conditions)
    found, dropped = find_spots(spots, conditions) if wanted else ([], [])
    if ask_ai is not None:
        try:
            prompt = build_system_prompt(spots, sea, match_lines(wanted, found, dropped))
            result = ask_ai(prompt, recent_turns(messages))
            picked = pick_spots(result["spot_ids"], found or spots)  # 조건이 있으면 후보 밖의 곳은 버립니다
            if wanted and found and not picked:
                picked = found[:MAX_SPOTS]  # AI 가 고르지 않았어도 조건에 맞는 곳은 보여 줍니다
            return {"mode": "ai", "reply": result["reply"], "conditions": wanted, "spots": picked}
        except GeminiUnavailable as error:
            # 화면은 규칙 답으로 이어 가지만, 왜 AI 를 못 썼는지는 서버 기록(Vercel Logs)에 남깁니다.
            # 메시지에는 상태 번호·모양 오류만 있고 키는 들어 있지 않습니다(services/gemini.py).
            log.warning("Gemini 를 쓰지 못해 규칙으로 답합니다: %s", error)
    # ask_ai 가 None 이면 로그인 안 함·무료 다 씀 등 정해진 이유라 기록하지 않습니다(services/chat_limits.py).
    result = rule_reply(question, spots, sea, (wanted, found, dropped))
    return {"mode": "rule", "reply": result["reply"], "conditions": wanted, "spots": pick_spots(result["spot_ids"], spots)}


def chat(
    messages: list[dict],
    repo,
    get_sea: Callable[[], dict],
    ask_ai: Callable[..., dict],
    user_id: str | None = None,
    user_key: str | None = None,
    ip: str = "unknown",
    now: datetime | None = None,
) -> dict:
    """주소(/chat)가 부르는 곳. 횟수를 확인하고 쓸 키를 정한 뒤, 자료를 모아 answer 에 넘깁니다.

    ask_ai(system, messages, api_key) — api_key 가 None 이면 서버 키로 묻습니다.
    """
    now = now or limits.now_utc()
    if user_id is None:
        limits.check_ip_rate(ip)
    else:
        limits.check_user_rate(repo, user_id, now)
    plan = limits.decide(repo, user_id, user_key, has_server_key=bool(settings.gemini_api_key), now=now)
    source = plan["key_source"]

    bound = None
    if source != "none":
        key = user_key if source == "user" else None
        bound = lambda system, turns: ask_ai(system, turns, key)  # noqa: E731 — 이번 질문에 쓸 키를 묶어 둡니다

    spots, _ = repo.list_spots(page=1, size=200)  # 명소가 100곳이 안 되어 한 번에 받습니다
    try:
        sea = get_sea()
    except SeaUnavailable:
        sea = None  # 예보가 없어도 명소 추천은 할 수 있습니다
    result = answer(messages, spots, sea, bound)

    limits.record(repo, user_id, source, result["mode"])
    used = source if result["mode"] == "ai" else "none"  # AI 를 부르지 못했으면 키를 쓰지 않은 것
    left, notice = plan["free_left"], plan["notice"]
    if used == "server" and left is not None:
        left -= 1
    if source == "user" and used == "none":
        notice = limits.BAD_USER_KEY
    result["usage"] = {
        "logged_in": user_id is not None,
        "key_source": used,
        "free_total": limits.FREE_CHATS,
        "free_left": left,
        "notice": notice,
    }
    return result
