"""주고받는 자료의 모양. docs/api.md 와 같아야 합니다."""

from pydantic import BaseModel, Field


class Spot(BaseModel):
    id: int
    title: str
    category: str
    area: str
    address: str = ""
    lat: float | None = None
    lng: float | None = None
    image_url: str | None = None
    image_credit: str | None = None       # 사진 출처 표시 (저작자 · 라이선스)
    image_source_url: str | None = None   # 사진 원본 설명 쪽 주소
    overview: str = ""
    one_liner: str = ""
    theme_tags: list[str] = []
    indoor: bool = False
    # ---- 물놀이 명소에만 있는 칸 (supabase/migrations/003_water_spots.sql)
    coast: str = ""                  # 섬의 어느 쪽 해안
    level: str = "beginner"          # beginner · intermediate · advanced
    depth: str = ""                  # 대략적인 수심
    activities: list[str] = []       # 할 수 있는 물놀이
    facilities: list[str] = []       # 시설
    season: str = ""                 # 개장·추천 시기
    cautions: list[str] = []         # 안전 주의 사항
    official_beach: bool = False     # 지정 해수욕장인가
    phone: str = ""                  # 문의 전화
    info_url: str = ""               # 정보를 확인한 공공 자료 주소
    search_count: int | None = None  # 2025년 T map 검색 건수(한국관광 데이터랩). 순위권 밖이면 None
    # ---- 편의시설 (supabase/migrations/005_amenities.sql): True = 자료에 있음, None = 확인 필요
    has_parking: bool | None = None
    has_toilet: bool | None = None
    has_shower: bool | None = None
    has_store: bool | None = None
    amenity_note: str = ""


class SpotList(BaseModel):
    items: list[Spot]
    total: int
    page: int
    size: int


class Meta(BaseModel):
    themes: list[str]
    areas: list[str]
    categories: list[str]
    levels: list[str]


# ---- 오늘의 제주 바다 (GET /sea/today, docs/api.md)
class SeaWeather(BaseModel):
    label: str
    icon: str
    temp: float


class SeaWind(BaseModel):
    speed: float  # m/s
    gust: float  # 순간 최대 m/s
    direction: str  # 불어오는 쪽
    level: str


class SeaWave(BaseModel):
    height: float  # m
    period: float  # 초
    level: str


class Tide(BaseModel):
    time: str  # "HH:MM" (한국 시각, 대략)
    type: str  # 만조 · 간조
    height: float  # 평균 해수면 기준 m


class SeaArea(BaseModel):
    area: str
    weather: SeaWeather
    wind: SeaWind
    wave: SeaWave
    tides: list[Tide]
    advice: str


class SeaToday(BaseModel):
    updated_at: str
    source: str
    areas: list[SeaArea]
