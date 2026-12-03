"""주고받는 자료의 모양. docs/api.md 와 같아야 합니다."""

from typing import Literal

from pydantic import BaseModel, Field, model_validator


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
    # ---- 여행 꼬리표 (supabase/migrations/006_trip_tags.sql)
    companions: list[str] = []       # 누구랑: 부모님과 · 아이랑 · 가족과 · 연인과 · 친구와
    purposes: list[str] = []         # 뭐할 때: 드라이브 · 물놀이 · 해수욕 · 산책 · 스노쿨링 · 해녀체험 · 낚시체험 · 카약체험 · 계곡
    side: str = ""                   # 한라산 기준 서쪽 · 동쪽
    water_type: str | None = None    # 해수 · 담수 · 해수+담수. 드라이브는 None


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


# ---- 윤슬 도우미 챗봇 (POST /chat, docs/api.md)
class ChatMessage(BaseModel):
    role: Literal["user", "model"]  # user = 사람, model = 챗봇
    text: str = Field(min_length=1, max_length=500)


class ChatRequest(BaseModel):
    # 화면이 지난 대화를 들고 있다가 함께 보냅니다. 너무 길면 느려지고 사용량이 늘어 20개로 막습니다.
    messages: list[ChatMessage] = Field(min_length=1, max_length=20)

    @model_validator(mode="after")
    def last_is_user(self):
        if self.messages[-1].role != "user":
            raise ValueError("마지막 메시지는 사람(user)의 질문이어야 합니다.")
        return self


class User(BaseModel):
    id: str
    email: str | None = None


class ChatUsage(BaseModel):
    logged_in: bool
    key_source: Literal["server", "user", "none"]  # 이번 답에 쓴 키: 서버 키 · 본인 키 · 안 씀(낱말 찾기)
    free_total: int
    free_left: int | None = None  # 로그인 안 했거나 셀 수 없으면 None
    notice: str | None = None     # 화면이 답 아래 보여 줄 안내


class ChatReply(BaseModel):
    mode: Literal["ai", "rule"]
    reply: str
    conditions: list[str] = []  # 질문에서 알아들은 조건 (예: 연인과, 드라이브, 서쪽)
    spots: list[Spot]
    usage: ChatUsage
