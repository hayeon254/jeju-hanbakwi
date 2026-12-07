// 서버(api)가 돌려주는 자료의 모양. docs/api.md 의 "Spot (물놀이 명소)" 와 같아야 합니다.
// 서버가 파이썬이라 이름이 snake_case(image_url) 입니다. 화면에서도 그대로 씁니다.

export type Level = "beginner" | "intermediate" | "advanced";

export type Spot = {
  id: number;
  title: string;
  category: string; // 해수욕장 · 해변 · 포구 · 바위 해안 · 용천수 물놀이장
  area: string; // 제주시 · 서귀포시
  address: string;
  lat: number | null;
  lng: number | null;
  image_url: string | null; // 지금은 웹 기준 경로("/photos/gwakji.jpg")
  image_credit: string | null; // "저작자 · 라이선스"
  image_source_url: string | null;
  overview: string;
  one_liner: string;
  theme_tags: string[];
  indoor: boolean;
  coast: string; // 섬의 어느 쪽 해안
  level: Level;
  depth: string;
  activities: string[];
  facilities: string[];
  season: string;
  cautions: string[];
  official_beach: boolean; // 지정 해수욕장(개장 때 안전 요원 있음)
  phone: string;
  info_url: string; // 정보를 확인한 공공 자료 주소
  search_count: number | null; // 2025년 T map 검색 건수(한국관광 데이터랩). 순위권 밖이면 null
  // 편의시설: true = 공공 관광 정보에 있다고 적힘, null = 자료에 없음(확인 필요)
  has_parking: boolean | null;
  has_toilet: boolean | null;
  has_shower: boolean | null;
  has_store: boolean | null;
  amenity_note: string;
  // 여행 꼬리표 (docs/api.md): 누구랑 · 뭐할 때 · 한라산 기준 서쪽/동쪽 · 물
  companions: string[]; // 부모님과 · 아이랑 · 가족과 · 연인과 · 친구와
  purposes: string[]; // 드라이브 · 물놀이 · 해수욕 · 산책 · 스노쿨링 · 해녀체험 · 낚시체험 · 카약체험 · 계곡
  side: string; // 서쪽 · 동쪽
  water_type: "해수" | "담수" | "해수+담수" | null; // 드라이브는 null
};

// 커서 방식 한 쪽(docs/api.md): 다음 쪽은 ?cursor=next_cursor, 끝이면 null. total 은 조건에 맞는 전체 개수.
export type SpotList = { items: Spot[]; total: number; size: number; next_cursor: number | null };

// GET /sea/today — 오늘의 제주 바다 (docs/api.md)
export type SeaArea = {
  area: string; // "제주시 앞바다" · "서귀포 앞바다"
  weather: { label: string; icon: "sun" | "cloud" | "rain" | "snow" | "fog"; temp: number };
  wind: { speed: number; gust: number; direction: string; level: string };
  wave: { height: number; period: number; level: string };
  tides: { time: string; type: "만조" | "간조"; height: number }[];
  advice: string;
};

export type SeaToday = { updated_at: string; source: string; areas: SeaArea[] };

// POST /chat — 윤슬 도우미 챗봇 (docs/api.md)
export type ChatRole = "user" | "model"; // user = 사람, model = 챗봇
export type ChatMessage = { role: ChatRole; text: string };
/** 이번 답에 쓴 키와 남은 무료 횟수 (docs/api.md POST /chat) */
export type ChatUsage = {
  logged_in: boolean;
  key_source: "server" | "user" | "none";
  free_total: number;
  free_left: number | null;
  notice: string | null;
};
// usage 는 이용 규칙이 생긴 뒤의 서버만 줍니다. 옛 서버와도 화면이 죽지 않게 선택 칸으로 둡니다.
export type ChatReply = { mode: "ai" | "rule"; reply: string; conditions: string[]; spots: Spot[]; usage?: ChatUsage };

// GET /meta — 화면에서 쓰는 선택지 (관리자 폼이 이 목록에서만 고르게 합니다)
export type Meta = {
  themes: string[];
  areas: string[];
  categories: string[];
  levels: Level[];
  sides: string[];
  companions: string[];
  purposes: string[];
  water_types: string[];
};

// 관리자 (/admin/spots, docs/api.md): Spot 의 칸 + 숨김 여부 · 고친 시각
export type AdminSpot = Spot & { hidden: boolean; updated_at: string | null };
export type AdminSpotList = { items: AdminSpot[]; total: number; size: number; next_cursor: number | null };
