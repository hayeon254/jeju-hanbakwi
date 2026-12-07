"use client";
// 이 브라우저에 보관한 내 Gemini 키를 읽고 · 저장하고 · 지우는 훅. 보관 규칙은 lib/aiKey.ts 에 있습니다.
// 다른 탭에서 키가 바뀌어도 따라가도록 useSyncExternalStore 로 localStorage 를 구독합니다.
import { useCallback, useSyncExternalStore } from "react";
import { clearKey, loadKeyFirst, maskKey, saveKeyTo, type SaveResult } from "@/lib/aiKey";

const CHANGED = "jeju-hanbakwi:ai-key-changed"; // 같은 탭 안에서 바뀐 것을 알리는 신호

function subscribe(onChange: () => void) {
  window.addEventListener("storage", onChange); // 다른 탭에서 바뀜
  window.addEventListener(CHANGED, onChange); // 이 탭에서 바뀜
  return () => {
    window.removeEventListener("storage", onChange);
    window.removeEventListener(CHANGED, onChange);
  };
}

export function useAiKey() {
  // 서버가 만든 첫 화면에서는 null(키 없음)로 그립니다. 브라우저에서 이어 붙은 뒤 실제 값으로 바뀝니다.
  const key = useSyncExternalStore(
    subscribe,
    () => loadKeyFirst([window.sessionStorage, window.localStorage]),
    () => null,
  );

  // remember=false 면 이 탭을 닫을 때 사라지는 sessionStorage 에 둡니다(공용 PC 용).
  const save = useCallback((raw: string, remember: boolean): SaveResult => {
    const result = saveKeyTo(remember, { local: window.localStorage, session: window.sessionStorage }, raw);
    if (result.ok) window.dispatchEvent(new Event(CHANGED));
    return result;
  }, []);

  const clear = useCallback(() => {
    clearKey(window.sessionStorage);
    clearKey(window.localStorage);
    window.dispatchEvent(new Event(CHANGED));
  }, []);

  return { key, masked: key ? maskKey(key) : null, save, clear };
}
