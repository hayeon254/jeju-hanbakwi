"""시드 자료(supabase/seed_*.sql)의 좌표 검사.

공공 자료 좌표가 호텔·주차장·마을 안을 가리켜 지도에 엉뚱하게 찍힌 일이 있었습니다(2026-12-07).
인터넷 없이 돌도록 SQL 글자만 읽어서, 좌표가 제주 땅 범위 안인지, 다른 곳과 겹치지 않는지,
바로잡은 곳이 다시 틀어지지 않았는지 확인합니다.
"""

import math
import re
from pathlib import Path

SEED_DIR = Path(__file__).resolve().parents[2] / "supabase"

# ('water', 'gwakji', '곽지해수욕장', '해수욕장', '제주시', '주소', 33.4509, 126.3047, ...
ROW = re.compile(r"\('(water|sea|drive)', '([^']+)', '([^']+)', '[^']*', '[^']*', '[^']*', (-?[0-9.]+), (-?[0-9.]+),")

# 제주도 땅과 우도를 감싸는 네모. 웹 SpotMap.tsx 의 JEJU_LAND 와 같은 값입니다.
LAT_RANGE = (33.1, 33.57)
LNG_RANGE = (126.15, 126.98)

# 같은 선착장에서 출발하는 체험은 좌표가 같아도 됩니다.
SAME_PLACE = {frozenset({"jungmun-yacht", "jungmun-jetboat"}), frozenset({"seogwipo-submarine", "seogwipo-cruise"})}

# 바로잡은 곳: OpenStreetMap 의 해변·항구 지점. 150m 넘게 벗어나면 다시 틀어진 것입니다.
FIXED = {
    "sagye-port": (33.2275, 126.3068),
    "gimnyeong": (33.5576, 126.7592),
    "sinyang": (33.4348, 126.9233),
    "pyoseon": (33.3278, 126.8386),
    "gwakji": (33.4509, 126.3047),
    "jungmun": (33.2448, 126.4103),
}


def load_rows():
    rows = []
    for path in sorted(SEED_DIR.glob("seed_*.sql")):
        for source, source_id, title, lat, lng in ROW.findall(path.read_text(encoding="utf-8")):
            rows.append({"source": source, "id": source_id, "title": title, "lat": float(lat), "lng": float(lng)})
    return rows


def meters(a, b):
    """두 좌표 사이 거리(m). 제주 안처럼 가까운 거리는 평면으로 셈해도 충분합니다."""
    dy = math.radians(b[0] - a[0])
    dx = math.radians(b[1] - a[1]) * math.cos(math.radians(a[0]))
    return 6371000 * math.hypot(dx, dy)


def test_seed_rows_are_read():
    rows = load_rows()
    assert len(rows) >= 48  # 물놀이 26 + 바다 12 + 드라이브 10
    assert len({r["id"] for r in rows}) == len(rows), "source_id 가 겹칩니다"


def test_every_spot_is_inside_jeju():
    outside = [r["title"] for r in load_rows()
               if not (LAT_RANGE[0] <= r["lat"] <= LAT_RANGE[1] and LNG_RANGE[0] <= r["lng"] <= LNG_RANGE[1])]
    assert outside == []


def test_different_places_do_not_share_a_point():
    rows = load_rows()
    too_close = []
    for i, a in enumerate(rows):
        for b in rows[i + 1:]:
            if frozenset({a["id"], b["id"]}) in SAME_PLACE:
                continue
            if meters((a["lat"], a["lng"]), (b["lat"], b["lng"])) < 30:
                too_close.append((a["title"], b["title"]))
    assert too_close == []


def test_fixed_spots_stay_on_the_beach():
    by_id = {r["id"]: r for r in load_rows()}
    for source_id, point in FIXED.items():
        row = by_id[source_id]
        assert meters((row["lat"], row["lng"]), point) < 150, row["title"]
