"use client";
// 개인정보 수집·이용에 동의했는지(이 브라우저 기준)를 읽고 · 남기고 · 지우는 훅. 규칙은 lib/privacy.ts 에 있습니다.
import { useCallback, useSyncExternalStore } from "react";
import { clearConsent, hasConsent, saveConsent } from "@/lib/privacy";

const CHANGED = "jeju-hanbakwi:privacy-consent-changed"; // 같은 탭 안에서 바뀐 것을 알리는 신호

function subscribe(onChange: () => void) {
  window.addEventListener("storage", onChange);
  window.addEventListener(CHANGED, onChange);
  return () => {
    window.removeEventListener("storage", onChange);
    window.removeEventListener(CHANGED, onChange);
  };
}

export function useConsent() {
  // 서버가 만든 첫 화면에서는 "동의 안 함"으로 그립니다.
  const agreed = useSyncExternalStore(subscribe, () => hasConsent(window.localStorage), () => false);

  /** 체크 칸을 누를 때. 저장소를 못 쓰면 false 를 돌려줘 화면이 안내할 수 있게 합니다. */
  const setAgreed = useCallback((next: boolean): boolean => {
    const ok = next ? saveConsent(window.localStorage) : (clearConsent(window.localStorage), true);
    window.dispatchEvent(new Event(CHANGED));
    return ok;
  }, []);

  return { agreed, setAgreed };
}
