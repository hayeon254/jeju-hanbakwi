// 개인정보 처리방침·수집 이용 동의서의 내용과, "동의했는지"를 이 브라우저에 보관하는 순수 함수입니다.
// 동의 기록은 서버에 보내지 않고 이 브라우저의 localStorage 에만 둡니다(사용자 결정: 화면에서만 확인).
// 내용을 바꾸면 PRIVACY_VERSION 을 올립니다 → 예전 버전에 동의한 사람은 다시 동의해야 로그인할 수 있습니다.

export type ConsentStorage = Pick<Storage, "getItem" | "setItem" | "removeItem">;

export const PRIVACY_VERSION = "2026-12-04";
export const CONSENT_STORAGE = "jeju-hanbakwi:privacy-consent";

/** 수집·이용 동의서 표 한 줄. 화면(/privacy)과 로그인 동의 칸이 같은 내용을 씁니다. */
export type ConsentRow = { items: string; purpose: string; period: string };

export const CONSENT_ROWS: ConsentRow[] = [
  {
    items: "구글 계정의 이메일, 이름, 프로필 사진 주소, 계정 고유번호",
    purpose: "구글 로그인(회원 가입)과 본인 확인",
    period: "회원 탈퇴(계정 삭제 요청) 때까지",
  },
  {
    items: "윤슬 도우미 이용 기록(사용자 번호, AI·간단 답변 여부, 이용 시각)",
    purpose: "무료 AI 답변 횟수 계산, 짧은 시간 많은 요청 막기",
    period: "회원 탈퇴(계정 삭제 요청) 때까지",
  },
];

/** 개인정보 처리를 맡기는 곳(처리 위탁 · 국외 이전). 모두 해외 회사의 서버입니다. */
export const PROCESSORS: { name: string; work: string }[] = [
  { name: "Supabase", work: "구글 로그인 처리, 회원 정보·이용 기록 보관" },
  { name: "Vercel", work: "웹 화면과 서버 실행" },
  { name: "Google", work: "구글 로그인, AI 답변 만들기(Gemini — 질문 글을 보내 답을 받음)" },
];

/** 이 브라우저에서 지금 버전의 처리방침에 동의했으면 true. 저장소를 쓸 수 없으면 false. */
export function hasConsent(storage: ConsentStorage, version = PRIVACY_VERSION): boolean {
  try {
    const raw = storage.getItem(CONSENT_STORAGE);
    if (!raw) return false;
    return (JSON.parse(raw) as { version?: unknown }).version === version;
  } catch {
    return false;
  }
}

/** 동의한 버전과 시각을 남깁니다. 저장할 수 없으면 false(사생활 보호 창 등). */
export function saveConsent(storage: ConsentStorage, now: Date = new Date(), version = PRIVACY_VERSION): boolean {
  try {
    storage.setItem(CONSENT_STORAGE, JSON.stringify({ version, agreedAt: now.toISOString() }));
    return true;
  } catch {
    return false;
  }
}

export function clearConsent(storage: ConsentStorage): void {
  try {
    storage.removeItem(CONSENT_STORAGE);
  } catch {
    /* 저장소를 쓸 수 없으면 지울 것도 없습니다 */
  }
}
