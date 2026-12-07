// 사용자가 윤슬 도우미에 넣은 자기 AI(Gemini) 키를 이 브라우저에 보관하는 순수 함수입니다.
// 키는 이 브라우저의 localStorage(계속) 또는 sessionStorage(이번만)에만 두고, 질문할 때 X-Gemini-Key 헤더로 서버에 보냅니다.
// 서버는 그 요청에만 쓰고 저장하지 않습니다(docs/api.md). 저장소는 인자로 받아 테스트에서 가짜를 넣습니다.

/** localStorage 중 이 파일이 쓰는 3가지 함수만 요구합니다. */
export type KeyStorage = Pick<Storage, "getItem" | "setItem" | "removeItem">;

export const AI_KEY_STORAGE = "jeju-hanbakwi:ai-key";

/** 서버가 받는 모양과 같습니다: 영문 · 숫자 · _ · - · . 20~200자(마침표는 새 형식의 키에 들어 있습니다). 맞는 키인지는 Gemini 가 판단합니다(틀리면 답 아래에 안내가 나옵니다). */
export function isKeyShape(key: string): boolean {
  return /^[A-Za-z0-9_.-]{20,200}$/.test(key);
}

/** 화면에 보여 줄 때는 앞 4자와 뒤 4자만. 키 전체를 화면에 다시 그리지 않습니다. */
export function maskKey(key: string): string {
  return key.length >= 12 ? `${key.slice(0, 4)}…${key.slice(-4)}` : "…";
}

/** 보관한 키를 읽습니다. 없거나, 모양이 틀렸거나, 저장소를 쓸 수 없으면 null. */
export function loadKey(storage: KeyStorage): string | null {
  try {
    const value = storage.getItem(AI_KEY_STORAGE);
    return value && isKeyShape(value) ? value : null;
  } catch {
    return null;
  }
}

export type SaveResult = { ok: true } | { ok: false; message: string };

/** 앞뒤 공백을 떼고 보관합니다. 모양이 틀리면 보관하지 않고 까닭을 돌려줍니다. */
export function saveKey(storage: KeyStorage, raw: string): SaveResult {
  const key = raw.trim();
  if (!key) return { ok: false, message: "키를 넣어 주세요." };
  if (!isKeyShape(key)) return { ok: false, message: "키 모양이 맞지 않아요. 공백 없이 통째로 붙여 넣었는지 확인해 주세요." };
  try {
    storage.setItem(AI_KEY_STORAGE, key);
    return { ok: true };
  } catch {
    return { ok: false, message: "이 브라우저에 저장할 수 없어요. 사생활 보호 창이면 일반 창에서 열어 주세요." };
  }
}

/** 여러 저장소를 차례로 보고 처음 찾은 키. ("이번만"(sessionStorage) 을 먼저, "계속"(localStorage) 을 나중에) */
export function loadKeyFirst(storages: KeyStorage[]): string | null {
  for (const storage of storages) {
    const key = loadKey(storage);
    if (key) return key;
  }
  return null;
}

/**
 * 키를 "계속"(remember=true → localStorage) 또는 "이번만"(sessionStorage, 탭을 닫으면 사라짐) 보관합니다.
 * 왜: localStorage 는 브라우저를 껐다 켜도 남아 공용 PC 에서는 다음 사람이 쓸 수 있습니다. (docs/security-review.md #2)
 * 한쪽에 저장하면 다른 쪽의 예전 키는 지워 두 키가 섞이지 않게 합니다.
 */
export function saveKeyTo(remember: boolean, stores: { local: KeyStorage; session: KeyStorage }, raw: string): SaveResult {
  const [target, other] = remember ? [stores.local, stores.session] : [stores.session, stores.local];
  const result = saveKey(target, raw);
  if (result.ok) clearKey(other);
  return result;
}

export function clearKey(storage: KeyStorage): void {
  try {
    storage.removeItem(AI_KEY_STORAGE);
  } catch {
    /* 저장소를 쓸 수 없으면 지울 것도 없습니다 */
  }
}
