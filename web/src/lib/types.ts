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
};

export type SpotList = { items: Spot[]; total: number; page: number; size: number };
