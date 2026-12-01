"""오늘의 제주 바다: Open-Meteo(무료, 키 없음)의 날씨·해양 예보를 받아 화면에 맞는 모양으로 바꿉니다.

북쪽(제주시)과 남쪽(서귀포) 바다는 바람과 파도가 다를 때가 많아 두 곳을 따로 봅니다.
숫자를 바꾸는 규칙(바람 세기, 파도 높이, 물때 찾기)은 모두 순수 함수라 인터넷 없이 테스트합니다.
"""

import time

import httpx

# (이름, 날씨 볼 곳, 바다 볼 곳). 해양 예보는 바다 위 좌표여야 값이 나옵니다.
AREAS = [
    ("제주시 앞바다", (33.4996, 126.5312), (33.53, 126.53)),
    ("서귀포 앞바다", (33.2541, 126.5600), (33.22, 126.56)),
]

WEATHER_URL = "https://api.open-meteo.com/v1/forecast"
MARINE_URL = "https://marine-api.open-meteo.com/v1/marine"
SOURCE = "Open-Meteo 날씨·해양 예보 (참고용)"
CACHE_SECONDS = 600  # 10분 동안은 다시 묻지 않습니다 (속도 + 상대 서버 배려)
_cache: dict = {"at": 0.0, "value": None}

# 응답이 5초 넘게 없으면 포기합니다. 바다 정보가 없어도 화면의 다른 부분은 보여야 하기 때문입니다.
_http = httpx.Client(timeout=5)


class SeaUnavailable(Exception):
    """예보 서비스가 응답하지 않을 때."""


def describe_weather(code: int) -> tuple[str, str]:
    """날씨 번호(WMO 코드) → (한글 이름, 아이콘 이름). 강사 코드 services/weather.py 와 같은 규칙입니다."""
    if code == 0:
        return "맑음", "sun"
    if code == 1:
        return "대체로 맑음", "sun"
    if code == 2:
        return "구름 조금", "cloud"
    if code == 3:
        return "흐림", "cloud"
    if code in (45, 48):
        return "안개", "fog"
    if 51 <= code <= 57:
        return "이슬비", "rain"
    if 61 <= code <= 67 or 80 <= code <= 82:
        return "비", "rain"
    if 71 <= code <= 77 or code in (85, 86):
        return "눈", "snow"
    if code >= 95:
        return "뇌우", "rain"
    return "흐림", "cloud"


DIRECTIONS = ["북", "북동", "동", "남동", "남", "남서", "서", "북서"]


def wind_direction(degrees: float) -> str:
    """바람이 불어오는 방향(0° = 북쪽에서 불어옴) → 8방위 한글."""
    return DIRECTIONS[round(degrees % 360 / 45) % 8]


def wind_level(speed: float) -> str:
    """풍속(m/s) → 느낌. 기상청 안내(약한 바람 4 m/s 미만, 강한 바람 9 m/s 이상 등)를 쉽게 줄였습니다."""
    if speed < 4:
        return "약함"
    if speed < 9:
        return "보통"
    if speed < 14:
        return "강함"
    return "매우 강함"


def wave_level(height: float) -> str:
    """파도 높이(m) → 느낌."""
    if height < 0.5:
        return "잔잔"
    if height < 1.0:
        return "보통"
    if height < 1.5:
        return "조금 높음"
    return "높음"


def advice(wave_height: float, wind_speed: float) -> str:
    """파도·바람으로 오늘 물놀이 한마디."""
    if wave_height >= 1.5 or wind_speed >= 9:
        return "파도와 바람이 세요. 오늘은 바다에 들어가지 마세요."
    if wave_height >= 1.0 or wind_speed >= 6:
        return "조금 거칠어요. 얕은 곳에서만, 꼭 일행과 함께 놀아요."
    return "잔잔한 편이에요. 그래도 구명조끼는 꼭 챙기세요."


def find_tides(times: list[str], heights: list[float | None], day: str) -> list[dict]:
    """한 시간 간격 해수면 높이에서 그날의 만조(가장 높은 때)·간조(가장 낮은 때)를 찾습니다.

    앞뒤보다 높으면 만조, 낮으면 간조입니다. 값이 비어 있는 시각은 건너뜁니다.
    """
    tides = []
    for i in range(1, len(times) - 1):
        before, now, after = heights[i - 1], heights[i], heights[i + 1]
        if None in (before, now, after) or not times[i].startswith(day):
            continue
        if now > before and now >= after:
            kind = "만조"
        elif now < before and now <= after:
            kind = "간조"
        else:
            continue
        tides.append({"time": times[i][11:16], "type": kind, "height": round(now, 2)})
    return tides


def build_area(name: str, weather: dict, marine: dict) -> dict:
    """Open-Meteo 응답 두 개(날씨, 해양) → 우리 화면 모양 한 지역."""
    now = weather["current"]
    label, icon = describe_weather(int(now["weather_code"]))
    wave = marine["current"]
    hourly = marine["hourly"]
    today = now["time"][:10]
    return {
        "area": name,
        "weather": {"label": label, "icon": icon, "temp": round(now["temperature_2m"], 1)},
        "wind": {
            "speed": round(now["wind_speed_10m"], 1),
            "gust": round(now["wind_gusts_10m"], 1),
            "direction": wind_direction(now["wind_direction_10m"]),
            "level": wind_level(now["wind_speed_10m"]),
        },
        "wave": {
            "height": round(wave["wave_height"], 1),
            "period": round(wave["wave_period"], 1),
            "level": wave_level(wave["wave_height"]),
        },
        "tides": find_tides(hourly["time"], hourly["sea_level_height_msl"], today),
        "advice": advice(wave["wave_height"], now["wind_speed_10m"]),
    }


def _get(url: str, params: dict) -> dict:
    response = _http.get(url, params={**params, "timezone": "Asia/Seoul"})
    response.raise_for_status()
    return response.json()


def get_sea_today() -> dict:
    """제주시·서귀포 앞바다의 지금 날씨·바람·파도와 오늘 물때."""
    if _cache["value"] and time.time() - _cache["at"] < CACHE_SECONDS:
        return _cache["value"]
    areas = []
    try:
        for name, (lat, lng), (sea_lat, sea_lng) in AREAS:
            weather = _get(
                WEATHER_URL,
                {
                    "latitude": lat,
                    "longitude": lng,
                    "current": "temperature_2m,weather_code,wind_speed_10m,wind_direction_10m,wind_gusts_10m",
                    "wind_speed_unit": "ms",
                },
            )
            marine = _get(
                MARINE_URL,
                {
                    "latitude": sea_lat,
                    "longitude": sea_lng,
                    "current": "wave_height,wave_period",
                    "hourly": "sea_level_height_msl",
                    "forecast_days": 2,
                },
            )
            areas.append(build_area(name, weather, marine))
    except (httpx.HTTPError, KeyError, ValueError, TypeError) as error:
        raise SeaUnavailable(str(error)) from error
    value = {"updated_at": _now_label(), "source": SOURCE, "areas": areas}
    _cache.update(at=time.time(), value=value)
    return value


def _now_label() -> str:
    """응답에 적을 '언제 받은 값인지' (한국 시각, 분까지)."""
    return time.strftime("%Y-%m-%dT%H:%M", time.gmtime(time.time() + 9 * 3600))
