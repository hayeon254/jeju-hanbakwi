"""테스트용 가짜 DB. repo.SupabaseRepo 와 같은 함수를 메모리 안에서 흉내 냅니다."""

from datetime import datetime, timezone


def make_spot(spot_id: int, title: str, category: str, area: str, theme_tags: list[str], level: str, official_beach: bool) -> dict:
    """필드는 schemas.Spot 과 같습니다. (물놀이 명소)"""
    return {
        "id": spot_id,
        "title": title,
        "category": category,
        "area": area,
        "address": f"{area} {title}",
        "lat": 33.4,
        "lng": 126.5,
        "image_url": None,
        "image_credit": None,
        "image_source_url": None,
        "overview": f"{title} 소개 글입니다.",
        "one_liner": f"{title} 한 줄 소개입니다.",
        "theme_tags": theme_tags,
        "indoor": False,
        "coast": "서쪽 해안",
        "level": level,
        "depth": "1~3m",
        "activities": ["해수욕"],
        "facilities": ["주차장", "화장실"],
        "season": "7~8월",
        "cautions": ["혼자 들어가지 마세요"],
        "official_beach": official_beach,
        "phone": "",
        "info_url": "",
        "search_count": None,
        "has_parking": True,
        "has_toilet": None,
        "has_shower": None,
        "has_store": None,
        "amenity_note": "",
        "companions": [],
        "purposes": [],
        "side": "",
        "water_type": "해수",
        "hidden": False,                 # 관리자가 숨겼는가 (008_spot_hidden.sql)
        "updated_at": "2026-12-01T00:00:00+00:00",
    }


# 테스트 안에 직접 적은 물놀이 명소 14건
SPOTS = [
    make_spot(1, "판포포구", "포구", "제주시", ["스노쿨링", "주차 편한"], "beginner", False),
    make_spot(2, "법환포구", "포구", "서귀포시", ["스노쿨링"], "intermediate", False),
    make_spot(3, "삼양해수욕장", "해수욕장", "제주시", ["해수욕", "주차 편한"], "beginner", True),
    make_spot(4, "김녕해수욕장", "해수욕장", "제주시", ["해수욕", "아이와"], "beginner", True),
    make_spot(5, "세기알해변", "해수욕장", "제주시", ["스노쿨링", "아이와"], "beginner", False),
    make_spot(6, "곽지해수욕장", "해수욕장", "제주시", ["해수욕", "주차 편한"], "beginner", True),
    make_spot(7, "협재해수욕장", "해수욕장", "제주시", ["해수욕", "아이와"], "beginner", True),
    make_spot(8, "함덕해수욕장", "해수욕장", "제주시", ["해수욕", "아이와"], "beginner", True),
    make_spot(9, "금능해수욕장", "해수욕장", "제주시", ["해수욕", "아이와"], "beginner", True),
    make_spot(10, "이호테우해수욕장", "해수욕장", "제주시", ["해수욕", "주차 편한"], "beginner", True),
    make_spot(11, "황우지해안", "바위 해안", "서귀포시", ["스노쿨링"], "advanced", False),
    make_spot(12, "논짓물", "용천수 물놀이장", "서귀포시", ["아이와"], "beginner", False),
    make_spot(13, "돈내코", "계곡", "서귀포시", ["주차 편한"], "intermediate", False),
    make_spot(14, "하도어촌체험마을", "물놀이 체험", "제주시", ["해녀 체험"], "beginner", False),
]
# 여행 꼬리표 (누구랑, 뭐할 때, 쪽, 물). 조건 찾기 테스트에 씁니다. 실제 값과 달라도 됩니다.
TAGS = {
    1: (["친구와", "아이랑"], ["스노쿨링", "물놀이"], "서쪽", "해수"),
    3: (["부모님과", "가족과"], ["해수욕", "산책"], "동쪽", "해수"),
    4: (["가족과", "아이랑"], ["해수욕", "스노쿨링"], "동쪽", "해수"),
    6: (["친구와", "연인과"], ["해수욕", "물놀이"], "서쪽", "해수"),
    7: (["가족과", "연인과"], ["해수욕", "산책"], "서쪽", "해수"),
    11: (["친구와"], ["스노쿨링"], "동쪽", "해수"),
    12: (["아이랑", "가족과"], ["물놀이"], "서쪽", "담수"),
    13: (["가족과", "친구와"], ["계곡", "물놀이"], "동쪽", "담수"),
    # 9·10 은 테스트에서 드라이브 코스처럼 씁니다
    9: (["연인과", "친구와"], ["드라이브", "산책"], "서쪽", None),
    10: (["부모님과", "연인과"], ["드라이브"], "동쪽", None),
}
for spot in SPOTS:
    spot["companions"], spot["purposes"], spot["side"], spot["water_type"] = TAGS.get(spot["id"], ([], [], "", "해수"))

# 검색 건수는 순위권 안인 곳만 숫자, 나머지는 None (함덕: 2025년 T map 검색 건수)
SPOTS[7]["search_count"] = 121832


def _matches(spot, q):
    """repo.SEARCH_TEXT 칸에 들어 있거나 SEARCH_TAGS 칸에 같은 꼬리표가 있으면 찾은 것. (ilike 처럼 대소문자 무시)"""
    from repo import SEARCH_TAGS, SEARCH_TEXT

    low = q.lower()
    return any(low in (spot.get(col) or "").lower() for col in SEARCH_TEXT) or any(q in spot.get(col, []) for col in SEARCH_TAGS)


class FakeRepo:
    def __init__(self):
        self.spots = [dict(spot) for spot in SPOTS]
        self.chat_usage: list[dict] = []  # 줄마다 created_at(지금 시각)을 붙입니다

    def list_spots(self, after=None, limit=20, q=None, hidden=False):
        rows = sorted((s for s in self.spots if hidden is None or s["hidden"] == hidden), key=lambda s: s["id"])
        if q:
            rows = [s for s in rows if _matches(s, q)]
        total = len(rows)  # 커서와 상관없는 전체 개수
        if after is not None:
            rows = [s for s in rows if s["id"] > after]
        return rows[:limit], total

    def get_spot(self, spot_id, include_hidden=False):
        return next((s for s in self.spots if s["id"] == spot_id and (include_hidden or not s["hidden"])), None)

    def add_spot(self, row):
        spot = {**make_spot(0, "", "", "", [], "beginner", False), "hidden": False, **row}
        spot["id"] = max(s["id"] for s in self.spots) + 1
        self.spots.append(spot)
        return spot

    def update_spot(self, spot_id, changes):
        spot = next((s for s in self.spots if s["id"] == spot_id), None)
        if spot is not None:
            spot.update(changes)
        return spot

    # ---------- 챗봇 사용 기록 ----------
    def add_chat_usage(self, row):
        self.chat_usage.append({**row, "created_at": datetime.now(timezone.utc).isoformat()})

    def count_chat_usage(self, since, user_id=None, key_source=None, mode=None):
        rows = self.chat_usage
        return sum(
            1
            for r in rows
            if r["created_at"] >= since
            and (user_id is None or r["user_id"] == user_id)
            and (key_source is None or r["key_source"] == key_source)
            and (mode is None or r["mode"] == mode)
        )
