"""질문 속 낱말 → 명소 조건(누구랑 · 뭐할 때 · 서쪽/동쪽 · 제주시/서귀포시 · 해수/담수).

AI 가 아니라 정해 둔 낱말 표로 알아듣습니다. 그래서 늘 같은 낱말이면 같은 조건이 나오고, AI 키가 없어도 됩니다.
  "남자친구랑 서쪽 드라이브하고 싶어" → 연인과 · 드라이브 · 서쪽

알아듣지 못하는 말이 있으면 아래 표에 낱말 한 줄을 더합니다. (규칙을 복잡하게 만들지 않습니다)
"""

# 꼬리표 → 그 꼬리표로 알아들을 낱말들. 앞에 있는 낱말이 질문 안에 들어 있으면 그 꼬리표로 봅니다.
COMPANION_WORDS = {
    "부모님과": ["부모님", "엄마", "아빠", "어머니", "아버지", "어르신", "효도"],
    "아이랑": ["아이", "애들", "아기", "어린이", "키즈", "유아", "초등"],
    "가족과": ["가족", "식구"],
    "연인과": ["연인", "남자친구", "여자친구", "남친", "여친", "애인", "데이트", "커플", "신혼", "남편", "아내", "와이프"],
    "친구와": ["친구", "동창", "동기", "우정"],
}
PURPOSE_WORDS = {
    "드라이브": ["드라이브", "해안도로", "차 타고", "차타고"],
    "물놀이": ["물놀이"],
    "해수욕": ["해수욕", "수영"],
    "산책": ["산책", "걷기", "걷고", "걸을"],
    "스노쿨링": ["스노쿨링", "스노클링", "스노클", "물고기"],
    "해녀체험": ["해녀"],
    "낚시체험": ["낚시"],
    "카약체험": ["카약", "배 타", "테우"],
    "계곡": ["계곡"],
}
SIDE_WORDS = {"서쪽": ["서쪽", "서부"], "동쪽": ["동쪽", "동부"]}
AREA_WORDS = {"제주시": ["제주시"], "서귀포시": ["서귀포"]}
WATER_WORDS = {"담수": ["담수", "민물", "용천수"], "해수": ["해수", "바닷물"]}

# '친구'가 '남자친구'·'여자친구' 안에도 들어 있어, 연인 낱말이 있으면 친구 낱말로 보지 않습니다.
_LOVER_WORDS_WITH_FRIEND = ["남자친구", "여자친구"]


def _find(text: str, table: dict[str, list[str]]) -> list[str]:
    """표에서 질문에 낱말이 들어 있는 꼬리표들 (표에 적은 순서대로)."""
    return [tag for tag, words in table.items() if any(word in text for word in words)]


def read_conditions(text: str) -> dict[str, list[str]]:
    """질문 → {"companions", "purposes", "side", "area", "water"}. 알아들은 것이 없으면 빈 목록."""
    plain = text
    for word in _LOVER_WORDS_WITH_FRIEND:
        plain = plain.replace(word, "연인")
    return {
        "companions": _find(plain, COMPANION_WORDS),
        "purposes": _find(plain, PURPOSE_WORDS),
        "side": _find(plain, SIDE_WORDS),
        "area": _find(plain, AREA_WORDS),
        "water": _find(plain, WATER_WORDS),
    }


def labels(conditions: dict[str, list[str]]) -> list[str]:
    """화면에 #꼬리표로 보여 줄 순서: 누구랑 → 뭐할 때 → 쪽 → 시 → 물."""
    return [tag for key in ("companions", "purposes", "side", "area", "water") for tag in conditions.get(key, [])]


def _spot_value(spot: dict, key: str) -> list[str]:
    """명소에서 조건과 견줄 값들."""
    if key == "companions":
        return spot.get("companions") or []
    if key == "purposes":
        return spot.get("purposes") or []
    if key == "side":
        return [spot.get("side") or ""]
    if key == "area":
        return [spot.get("area") or ""]
    water = spot.get("water_type") or ""
    return ["해수", "담수"] if water == "해수+담수" else [water]  # 민물과 바닷물이 만나는 곳은 둘 다 맞음


def _matches(spot: dict, conditions: dict[str, list[str]]) -> bool:
    """조건 종류마다 하나라도 맞아야 합니다. (예: '서쪽' 이면서 '드라이브')"""
    return all(
        not wanted or any(tag in _spot_value(spot, key) for tag in wanted)
        for key, wanted in conditions.items()
    )


# 딱 맞는 곳이 없을 때 덜 중요한 조건부터 하나씩 내려놓습니다. 뭐할 때는 끝까지 지킵니다.
# 숙소가 있는 쪽을 벗어나면 가기 어려워서, 위치(시·쪽)는 누구랑보다 늦게 내려놓습니다.
RELAX_ORDER = ["water", "companions", "area", "side"]


def find_spots(spots: list[dict], conditions: dict[str, list[str]]) -> tuple[list[dict], list[str]]:
    """조건에 맞는 명소들과, 맞추지 못해 내려놓은 조건(#꼬리표). 많이 찾는 곳이 앞에 옵니다."""
    wanted = {key: list(tags) for key, tags in conditions.items()}
    dropped: list[str] = []
    for key in [None, *RELAX_ORDER]:
        if key is not None and wanted.get(key):
            dropped.extend(wanted[key])
            wanted[key] = []
        found = [s for s in spots if _matches(s, wanted)]
        if found:
            found.sort(key=lambda s: -(s.get("search_count") or 0))
            return found, dropped
    return [], labels(conditions)
