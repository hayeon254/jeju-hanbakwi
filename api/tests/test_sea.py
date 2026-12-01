"""오늘의 제주 바다: 예보를 우리 모양으로 바꾸는 규칙과 주소. (진짜 예보 서버는 부르지 않습니다)"""

import main
from deps import get_sea_service
from services.sea import (
    SeaUnavailable,
    advice,
    build_area,
    find_tides,
    wave_level,
    wind_direction,
    wind_level,
)

WEATHER = {
    "current": {
        "time": "2026-12-01T16:15",
        "temperature_2m": 16.14,
        "weather_code": 0,
        "wind_speed_10m": 2.62,
        "wind_direction_10m": 18,
        "wind_gusts_10m": 5.1,
    }
}
MARINE = {
    "current": {"time": "2026-12-01T16:15", "wave_height": 0.62, "wave_period": 5.15},
    "hourly": {
        "time": ["2026-12-01T00:00", "2026-12-01T01:00", "2026-12-01T02:00", "2026-12-01T03:00", "2026-12-01T04:00", "2026-12-02T00:00"],
        "sea_level_height_msl": [0.1, 0.4, 0.2, -0.3, -0.1, 0.0],
    },
}


def test_wind_direction_and_level():
    assert wind_direction(0) == "북"
    assert wind_direction(18) == "북"
    assert wind_direction(90) == "동"
    assert wind_direction(225) == "남서"
    assert wind_direction(350) == "북"
    assert [wind_level(s) for s in (2, 4, 9, 14)] == ["약함", "보통", "강함", "매우 강함"]


def test_wave_level_and_advice():
    assert [wave_level(h) for h in (0.3, 0.5, 1.0, 1.5)] == ["잔잔", "보통", "조금 높음", "높음"]
    assert "들어가지 마세요" in advice(1.6, 2)
    assert "들어가지 마세요" in advice(0.3, 10)
    assert "일행" in advice(1.1, 2)
    assert "구명조끼" in advice(0.4, 3)


def test_find_tides_only_today():
    times = MARINE["hourly"]["time"]
    heights = MARINE["hourly"]["sea_level_height_msl"]
    assert find_tides(times, heights, "2026-12-01") == [
        {"time": "01:00", "type": "만조", "height": 0.4},
        {"time": "03:00", "type": "간조", "height": -0.3},
    ]
    # 값이 빈 시각은 건너뜁니다
    assert find_tides(times, [0.1, None, 0.2, -0.3, -0.1, 0.0], "2026-12-01") == [{"time": "03:00", "type": "간조", "height": -0.3}]


def test_build_area():
    area = build_area("제주시 앞바다", WEATHER, MARINE)
    assert area["weather"] == {"label": "맑음", "icon": "sun", "temp": 16.1}
    assert area["wind"] == {"speed": 2.6, "gust": 5.1, "direction": "북", "level": "약함"}
    assert area["wave"] == {"height": 0.6, "period": 5.2, "level": "보통"}
    assert [t["type"] for t in area["tides"]] == ["만조", "간조"]
    assert "구명조끼" in area["advice"]


def test_sea_today_route(client):
    value = {"updated_at": "2026-12-01T16:15", "source": "test", "areas": [build_area("제주시 앞바다", WEATHER, MARINE)]}
    main.app.dependency_overrides[get_sea_service] = lambda: (lambda: value)
    body = client.get("/sea/today").json()
    assert body["areas"][0]["wave"]["level"] == "보통"


def test_sea_today_unavailable(client):
    def broken():
        raise SeaUnavailable("timeout")

    main.app.dependency_overrides[get_sea_service] = lambda: broken
    response = client.get("/sea/today")
    assert response.status_code == 503
