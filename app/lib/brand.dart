/// 서비스 이름과 화면 문구. 웹의 web/src/lib/brand.ts 와 같은 글을 씁니다. 바꿀 때는 둘 다 고치세요.
class Brand {
  static const String name = '윤슬 제주'; // 윤슬: 햇빛이나 달빛에 비쳐 반짝이는 잔물결
  static const String tagline = '반짝이는 제주 바다 물놀이 길잡이';
  static const String description = '에메랄드빛 해변부터 해녀·카약·낚시 체험까지, 제주 바다에서 놀기 좋은 곳을 골라 모았어요.';
  // 앱은 인사말을 크게 쓰므로 웹의 휴대폰 화면처럼 "오늘은 어느 / 바다가 반짝일까요?"로 끊습니다.
  static const String greeting = '오늘은 어느\n바다가 반짝일까요?';

  /// 첫 화면 소개 글: 문단 2개, 문단마다 끊어도 되는 구절들. (웹 brand.ts 의 descriptionParagraphs 와 같은 글)
  /// 문단이 한 줄에 들어가면 한 줄로, 넘치면 구절 경계에서만 줄을 바꿉니다(hero_text.dart).
  static const List<List<String>> descriptionParagraphs = [
    ['에메랄드빛 해변부터', '해녀·카약·낚시 체험까지,'],
    ['제주 바다에서 놀기 좋은 곳을', '골라 모았어요.'],
  ];
  static const String searchHint = '해변 이름, 지역, 물놀이 종류로 찾기';

  // 수심·난이도 같은 안내 값이 진짜 측정값처럼 보이지 않게 화면에 항상 밝힙니다.
  static const String sampleNotice =
      '이름·주소·전화·시설은 공공 관광 정보에서 확인했고, 수심·난이도·주의 사항은 안내용 예시예요. 개장 기간과 물때는 방문 전에 꼭 확인하세요.';
  static const String emptyTitle = '조건에 맞는 명소가 없어요';
  static const String emptyHint = '지역이나 테마를 바꾸거나 검색어를 지워 보세요.';
  static const String moreButton = '더 보기'; // 명소 목록 아래: 20곳씩 더 보여 주기
  static const String nearButton = '내 위치에서 가까운 순'; // 명소 목록 위: 거리순으로 다시 늘어놓기
  static const String nearOff = '기본 순서로';
  static const String nearLoading = '위치를 찾는 중이에요...';
  static const String nearError = '위치를 알 수 없어요. 위치 권한과 위치 켜짐을 확인해 주세요.';
  static const String errorTitle = '명소 정보를 불러오지 못했어요';
  static const String notFoundTitle = '명소를 찾을 수 없어요';

  // 해녀 작업장·마을 어장·보호구역은 들어가거나 해산물을 가져가면 안 되는 곳이라, 필요한 곳에 작게 붙입니다.
  static const String lookOnlyNotice = '해녀 작업장·마을 어장·보호구역은 눈으로만 봐 주세요. 들어가거나 해산물을 잡아 가져가면 안 돼요.';

  // 윤슬 도우미 챗봇 (웹 brand.ts 의 chat… 문구와 같습니다)
  static const String chatName = '윤슬 도우미';
  static const String chatIntro =
      '누구랑 · 뭐 하러 · 어느 쪽으로 가는지 말해 주세요. 우리 명소 목록 안에서 골라 드려요. 오늘 바다 상태와 안전·준비물도 물어볼 수 있어요.';
  static const String chatPlaceholder = '예) 친구랑 서귀포에서 스노쿨링';
  // 누구랑(남자친구·부모님·아이…) · 뭐할 때(드라이브·물놀이…) · 서쪽/동쪽 같은 낱말을 넣으면 그 조건으로 찾아 줍니다.
  static const List<String> chatSuggestions = [
    '남자친구랑 서쪽 드라이브하고 싶어',
    '아이랑 동쪽에서 물놀이할 곳',
    '부모님과 산책하기 좋은 바다',
    '오늘 제주 바다 파도 어때?',
  ];
  static const String chatRuleBadge = '간단 답변';
  static const String chatRuleHint = 'AI 대신 낱말 찾기로 답했어요.';
  // 내 Gemini 키 (웹 brand.ts 의 chatKey… 와 같은 뜻. 앱에는 로그인이 없어 키로만 AI 를 씁니다)
  static const String chatKeyTitle = '내 Gemini 키';
  static const String chatKeyPitch = '내 Gemini 키를 넣으면 AI 로 답해 드려요.';
  static const String chatKeyHelp = '키는 이 폰에만 암호화해 저장되고, 서버는 질문할 때만 쓰고 저장하지 않아요.';
  static const String chatKeyLink = 'https://aistudio.google.com/apikey';
  static const String chatErrorTitle = '답을 받지 못했어요';
  static const String chatNotice = 'AI 답은 틀릴 수 있어요. 개장 기간·물때·통제 여부는 방문 전에 꼭 확인하세요. 사고·응급은 119, 바다 사고는 122.';

  // 모든 화면 맨 아래에 작게 씁니다.
  static const String learningNotice = '학습용 결과물(공식 안내 아님)';

  // 첫 화면 사진. 파일은 웹(web/public/photos)에 있고, 출처 표기는 꼭 함께 보여 줍니다.
  static const String heroPhotoPath = '/photos/hero-seongsan-dawn.jpg';
  static const String heroPhotoCredit = '배경 사진: 성산일출봉의 새벽 · Sukkim1996 · CC BY-SA 4.0';
  static const String heroPhotoSource = 'https://commons.wikimedia.org/wiki/File:Sunrise_with_Seongsan_Ilchulbong.jpg';

  static const String popularityNote =
      '한국관광 데이터랩 인기 관광지 Top100 의 T map 내비게이션 검색 건수(2025년 1~12월) 순서예요. 순위권 밖인 곳은 뒤에 와요.';

  // 관리자 화면 (웹 brand.ts 의 admin… 문구와 같습니다). 탭은 관리자에게만 보이고, 실제로 막는 일은 서버가 합니다.
  static const String adminMenu = '관리자';
  static const String adminName = '명소 관리';
  static const String adminEntry = '관리자 로그인';
  static const String adminIntro = '명소를 찾고, 새로 넣고, 고치고, 숨길 수 있어요. 숨긴 명소는 일반 화면과 윤슬 도우미 추천에서 빠지고, 언제든 다시 보이게 할 수 있어요.';
  static const String adminLoginPitch = '관리자 이메일로 구글 로그인해 주세요.';
  static const String adminForbidden = '이 계정은 관리자가 아니에요. 관리자 이메일로 다시 로그인해 주세요.';
  static const String adminSearchHint = '이름 · 주소 · 분류 · 지역 · 꼬리표로 찾기';
  static const String adminEmptyTitle = '찾는 명소가 없어요';
  static const String adminEmptyHint = '찾을 말이나 보기 조건을 바꿔 보세요.';
  static const String adminErrorTitle = '명소 목록을 불러오지 못했어요';
  static const String loginButton = '구글로 로그인';
  static const String loginNotReady = '로그인 준비 중이에요. (앱에 Supabase 설정 값이 없어요)';
  static const String consentLabel = '[필수] 개인정보 수집·이용에 동의합니다';
  static const String consentNeeded = '로그인하려면 먼저 개인정보 수집·이용에 동의해 주세요.';
  static const String privacyTitle = '개인정보 처리방침 보기';
}
