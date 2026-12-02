// 서비스 이름과 문구를 한 곳에 모았습니다. 브랜드를 바꾸려면 여기만 고치세요.
export const BRAND = {
  name: "윤슬 제주", // 윤슬: 햇빛이나 달빛에 비쳐 반짝이는 잔물결
  tagline: "반짝이는 제주 바다 물놀이 길잡이",
  description: "에메랄드빛 해변부터 해녀·카약·낚시 체험까지, 제주 바다에서 놀기 좋은 곳을 골라 모았어요.",
  // 첫 화면에서는 소개 글을 두 문단으로 끊어 보여 줍니다. 문단 안의 줄 바꿈은 화면 폭에 맞춰 단어 단위로 고르게 됩니다.
  // (앱 brand.dart 의 descriptionParagraphs 와 같은 글이어야 합니다)
  descriptionParagraphs: ["에메랄드빛 해변부터 해녀·카약·낚시 체험까지,", "제주 바다에서 놀기 좋은 곳을 골라 모았어요."],
  greeting: "오늘은 어느 바다가 반짝일까요?",
  searchLabel: "어디로 갈까요?",
  searchPlaceholder: "해변 이름, 지역, 물놀이 종류로 찾기",
  // 수심·난이도 같은 안내 값이 진짜 측정값처럼 보이지 않게 화면에 항상 밝힙니다.
  sampleNotice:
    "이름·주소·전화·시설은 공공 관광 정보에서 확인했고, 수심·난이도·주의 사항은 안내용 예시예요. 개장 기간과 물때는 방문 전에 꼭 확인하세요.",
  emptyTitle: "조건에 맞는 명소가 없어요",
  emptyHint: "지역이나 테마를 바꾸거나 검색어를 지워 보세요.",
  errorTitle: "명소 정보를 불러오지 못했어요",
  errorHint: "서버(api)가 켜져 있는지 확인한 뒤 새로고침해 주세요.",
  notFoundTitle: "명소를 찾을 수 없어요",
  // 해녀 작업장·마을 어장·보호구역은 들어가거나 해산물을 가져가면 안 되는 곳이라, 필요한 곳에 작게 붙입니다.
  lookOnlyNotice:
    "해녀 작업장·마을 어장·보호구역은 눈으로만 봐 주세요. 들어가거나 해산물을 잡아 가져가면 안 돼요.",
  // 모든 화면 맨 아래에 작게 씁니다.
  learningNotice: "학습용 결과물(공식 안내 아님)",
  heroPhotoCredit: "배경 사진: 성산일출봉의 새벽 · Sukkim1996 · CC BY-SA 4.0",
  heroPhotoSource: "https://commons.wikimedia.org/wiki/File:Sunrise_with_Seongsan_Ilchulbong.jpg",
};
