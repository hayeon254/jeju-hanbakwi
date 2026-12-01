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
};

export type SpotList = { items: Spot[]; total: number; page: number; size: number };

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
