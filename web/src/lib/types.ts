// 화면에서 쓰는 자료의 모양. 나중에 서버(api)를 만들면 서버 응답도 이 모양에 맞춥니다.

export type Level = "beginner" | "intermediate" | "advanced";

export type SnorkelSpot = {
  id: string;
  name: string;
  city: "제주시" | "서귀포시";
  area: string; // 섬의 어느 쪽인지 ("서쪽 해안" 등)
  address: string;
  lat: number;
  lng: number;
  level: Level;
  depth: string; // 대략적인 수심 ("1~4m")
  summary: string; // 카드에 한 줄로 보여 줄 소개
  description: string;
  sights: string[]; // 물속 볼거리
  facilities: string[]; // 주차장·화장실 같은 시설
  season: string; // 추천 시기
  cautions: string[]; // 안전 주의 사항
  tags: string[]; // 필터 칩과 같은 이름 ("초보 추천" 등)
};
