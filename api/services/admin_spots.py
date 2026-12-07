"""관리자 명소 관리: 찾을 말 다듬기, 선택지 검사, 추가·수정할 줄 만들기.

주소(routers/admin.py)는 받아서 여기로 넘기고, DB 는 repo 함수로만 다룹니다.
"""

import uuid
from datetime import datetime, timezone

from fastapi import HTTPException

from constants import AREAS, CATEGORIES, COMPANIONS, LEVELS, PURPOSES, SIDES, THEMES, WATER_TYPES

# 찾을 말에서 빼는 글자. DB 질의(PostgREST)에서 칸을 나누거나 묶는 데 쓰는 글자라 그대로 두면 질의가 깨집니다.
_SEARCH_BREAKERS = str.maketrans("", "", ',()*{}"\\%:')

# 글자 하나를 고르는 칸 → 고를 수 있는 값
_ONE_OF = {"category": CATEGORIES, "area": AREAS, "side": SIDES, "level": LEVELS, "water_type": WATER_TYPES}
# 여러 개를 고르는 칸 → 고를 수 있는 값
_MANY_OF = {"theme_tags": THEMES, "companions": COMPANIONS, "purposes": PURPOSES}
_NAMES = {
    "category": "분류", "area": "지역", "side": "서쪽/동쪽", "level": "난이도", "water_type": "물 종류",
    "theme_tags": "테마", "companions": "누구랑", "purposes": "뭐할 때",
}
# null 로 지울 수 있는 칸. 나머지는 null 이면 화면이 깨지거나(목록·글자) 뜻이 없어 막습니다.
_NULLABLE = {"lat", "lng", "water_type", "has_parking", "has_toilet", "has_shower", "has_store", "image_url", "image_credit", "image_source_url"}


def clean_query(q: str | None) -> str | None:
    """찾을 말 다듬기. 앞뒤 빈칸과 질의를 깨는 글자를 빼고, 남는 것이 없으면 None(=찾지 않음)."""
    if q is None:
        return None
    q = q.translate(_SEARCH_BREAKERS).strip()
    return q or None


def check_choices(values: dict) -> None:
    """정해 둔 선택지(constants.py) 밖의 값이면 422. 화면의 필터·챗봇 낱말 표와 어긋나지 않게 합니다."""
    for key, allowed in _ONE_OF.items():
        value = values.get(key)
        if value is not None and value not in allowed:
            raise HTTPException(status_code=422, detail=f"{_NAMES[key]}은(는) 정해 둔 목록에서만 고를 수 있습니다.")
    for key, allowed in _MANY_OF.items():
        value = values.get(key)
        if value is not None and any(item not in allowed for item in value):
            raise HTTPException(status_code=422, detail=f"{_NAMES[key]}은(는) 정해 둔 목록에서만 고를 수 있습니다.")


def _now() -> str:
    return datetime.now(timezone.utc).isoformat()


def _dedupe(row: dict) -> dict:
    """목록 칸에 같은 꼬리표가 두 번 들어가지 않게 합니다. (순서는 그대로)"""
    return {key: list(dict.fromkeys(value)) if key in _MANY_OF and value is not None else value for key, value in row.items()}


def new_spot_row(body: dict) -> dict:
    """추가할 줄. 관리자가 손으로 넣은 곳은 source 를 admin 으로 적어 받아 온 데이터와 구분합니다."""
    check_choices(body)
    row = _dedupe(body)
    row.update({"source": "admin", "source_id": uuid.uuid4().hex, "hidden": False, "updated_at": _now()})
    return row


def changes_row(changes: dict) -> dict:
    """고칠 칸만 담은 줄. 보낸 칸이 없으면 400, null 로 못 지우는 칸에 null 이면 422."""
    if not changes:
        raise HTTPException(status_code=400, detail="고칠 내용이 없습니다.")
    blank = [key for key, value in changes.items() if value is None and key not in _NULLABLE]
    if blank:
        raise HTTPException(status_code=422, detail="이 칸은 빈 값(null)으로 고칠 수 없습니다: " + ", ".join(blank))
    check_choices(changes)
    row = _dedupe(changes)
    row["updated_at"] = _now()
    return row


def cursor_page(repo, q: str | None, hidden: bool | None, cursor: int | None, size: int) -> dict:
    """커서 방식 한 쪽: cursor(앞 쪽 마지막 id) 다음부터 size 개 + 다음 커서.

    하나 더(size + 1) 받아 보고, 남는 줄이 있으면 "더 있다"고 봅니다. 그래서 끝 쪽에서 빈 쪽을 한 번 더 부르지 않습니다.
    """
    rows, total = repo.list_spots(after=cursor, limit=size + 1, q=clean_query(q), hidden=hidden)
    items = rows[:size]
    next_cursor = items[-1]["id"] if len(rows) > size else None
    return {"items": items, "total": total, "size": size, "next_cursor": next_cursor}



def get_spot(repo, spot_id: int) -> dict:
    spot = repo.get_spot(spot_id, include_hidden=True)
    if spot is None:
        raise HTTPException(status_code=404, detail="관광지를 찾을 수 없습니다.")
    return spot


def add_spot(repo, body: dict) -> dict:
    return repo.add_spot(new_spot_row(body))


def update_spot(repo, spot_id: int, changes: dict) -> dict:
    row = repo.update_spot(spot_id, changes_row(changes))
    if row is None:
        raise HTTPException(status_code=404, detail="관광지를 찾을 수 없습니다.")
    return row
