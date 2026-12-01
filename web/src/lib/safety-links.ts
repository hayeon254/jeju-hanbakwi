// 안전·준비물 화면의 "물때·날씨 확인" 바로가기. 주소가 바뀌면 이 파일 한 곳만 고칩니다.
// 공공 기관(국립해양조사원·기상청) 주소를 먼저 두고, 많이 쓰는 민간 물때표는 "민간"이라고 밝혀 둡니다. (2026-12 확인)

export type SafetyLink = { title: string; desc: string; href: string; by: string };

export const TIDE_LINKS: SafetyLink[] = [
  {
    title: "스마트 조석예보",
    desc: "지역을 골라 오늘 밀물·썰물 시각과 물 높이를 봐요.",
    href: "https://www.khoa.go.kr/swtc/main.do",
    by: "국립해양조사원",
  },
  {
    title: "바다누리 해양정보 서비스",
    desc: "조석·수온·파고 같은 바다 관측 정보를 모아 봐요.",
    href: "https://www.khoa.go.kr/oceangrid/khoa/intro.do",
    by: "국립해양조사원",
  },
  {
    title: "바다타임 물때표",
    desc: "제주 지역 물때표를 날짜별로 한눈에 봐요.",
    href: "https://www.badatime.com/",
    by: "민간",
  },
];

export const WEATHER_LINKS: SafetyLink[] = [
  {
    title: "날씨누리 단기예보",
    desc: "제주시·서귀포시의 오늘·내일 날씨와 비 소식을 봐요.",
    href: "https://www.weather.go.kr/w/forecast/overall/short-term.do",
    by: "기상청",
  },
  {
    title: "해상 단기예보",
    desc: "제주도 앞바다 파도 높이와 바람을 봐요. 풍랑 특보가 있으면 들어가지 마세요.",
    href: "https://www.weather.go.kr/w/forecast/ocean/short-term.do",
    by: "기상청",
  },
];
