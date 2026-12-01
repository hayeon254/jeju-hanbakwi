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
