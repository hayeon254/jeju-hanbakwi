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
  moreButton: "더 보기", // 명소 목록 아래: 20곳씩 더 보여 주기
  nearButton: "내 위치에서 가까운 순", // 명소 목록 위: 거리순으로 다시 늘어놓기
  nearOff: "기본 순서로",
  nearLoading: "위치를 찾는 중이에요...",
  nearError: "위치를 알 수 없어요. 브라우저에서 위치 권한을 허용했는지 확인해 주세요.",
  errorTitle: "명소 정보를 불러오지 못했어요",
  errorHint: "서버(api)가 켜져 있는지 확인한 뒤 새로고침해 주세요.",
  notFoundTitle: "명소를 찾을 수 없어요",
  // 해녀 작업장·마을 어장·보호구역은 들어가거나 해산물을 가져가면 안 되는 곳이라, 필요한 곳에 작게 붙입니다.
  lookOnlyNotice:
    "해녀 작업장·마을 어장·보호구역은 눈으로만 봐 주세요. 들어가거나 해산물을 잡아 가져가면 안 돼요.",
  // 윤슬 도우미 챗봇(/chat)
  chatName: "윤슬 도우미",
  chatIntro: "누구랑 · 뭐 하러 · 어느 쪽으로 가는지 말해 주세요. 우리 명소 목록 안에서 골라 드려요. 오늘 바다 상태와 안전·준비물도 물어볼 수 있어요.",
  chatPlaceholder: "예) 친구랑 서귀포에서 스노쿨링",
  // 처음 화면에서 눌러 바로 물어볼 수 있는 질문
  // 누구랑(남자친구·부모님·아이…) · 뭐할 때(드라이브·물놀이…) · 서쪽/동쪽 같은 낱말을 넣으면 그 조건으로 찾아 줍니다.
  chatSuggestions: ["남자친구랑 서쪽 드라이브하고 싶어", "아이랑 동쪽에서 물놀이할 곳", "부모님과 산책하기 좋은 바다", "오늘 제주 바다 파도 어때?"],
  chatRuleBadge: "간단 답변",
  chatRuleHint: "AI 대신 낱말 찾기로 답했어요.",
  // 이용 규칙: 로그인하면 AI 3번 무료, 그 뒤는 본인 Gemini 키
  chatLoginButton: "구글로 로그인",
  chatLoginPitch: "로그인하면 AI 답변을 3번 무료로 써 볼 수 있어요.",
  chatLoginNotReady: "로그인 준비 중이에요. 지금은 간단 답변(낱말 찾기)으로 답해요.",
  // 개인정보: 로그인(회원 가입) 전에 받는 필수 동의와 처리방침 화면(/privacy)
  chatConsentLabel: "[필수] 개인정보 수집·이용에 동의합니다",
  chatConsentNeeded: "로그인하려면 먼저 개인정보 수집·이용에 동의해 주세요.",
  privacyTitle: "개인정보 처리방침",
  // 이용자가 열람·삭제를 요청할 곳. 배포 전에 운영자 연락처(이메일 등)로 바꿔 주세요.
  privacyContact: "운영자 연락처 준비 중",
  chatKeyTitle: "내 Gemini 키",
  chatKeyHelp: "내 키를 넣으면 로그인하지 않아도 바로 AI 답변을 받아요. 키는 이 브라우저에만 저장되고, 서버는 질문할 때만 쓰고 저장하지 않아요.",
  chatKeyLink: "https://aistudio.google.com/apikey",
  chatKeyRemember: "이 브라우저에 계속 저장 (풀면 이 탭을 닫을 때 지워져요)",
  chatKeySharedPc: "PC방·학교처럼 여럿이 쓰는 컴퓨터라면 체크를 풀어 이번만 쓰세요.",
  chatErrorTitle: "답을 받지 못했어요",
  chatNotice: "AI 답은 틀릴 수 있어요. 개장 기간·물때·통제 여부는 방문 전에 꼭 확인하세요. 사고·응급은 119, 바다 사고는 122.",
  // 모든 화면 맨 아래에 작게 씁니다.
  learningNotice: "학습용 결과물(공식 안내 아님)",
  heroPhotoCredit: "배경 사진: 성산일출봉의 새벽 · Sukkim1996 · CC BY-SA 4.0",
  heroPhotoSource: "https://commons.wikimedia.org/wiki/File:Sunrise_with_Seongsan_Ilchulbong.jpg",
  // 관리자 화면(/admin). 메뉴는 관리자에게만 보이지만, 실제로 막는 일은 서버가 합니다.
  adminName: "명소 관리",
  adminMenu: "관리자", // 머리말 메뉴 이름 (관리자에게만 보임)
  adminIntro: "명소를 찾고, 새로 넣고, 고치고, 숨길 수 있어요. 숨긴 명소는 일반 화면과 윤슬 도우미 추천에서 빠지고, 언제든 다시 보이게 할 수 있어요.",
  adminLoginPitch: "관리자 이메일로 구글 로그인해 주세요.",
  adminForbidden: "이 계정은 관리자가 아니에요. 관리자 이메일로 다시 로그인해 주세요.",
  adminSearchPlaceholder: "이름 · 주소 · 분류 · 지역 · 꼬리표로 찾기",
  adminEmptyTitle: "찾는 명소가 없어요",
  adminEmptyHint: "찾을 말이나 보기 조건을 바꿔 보세요.",
  adminErrorTitle: "명소 목록을 불러오지 못했어요",
};
