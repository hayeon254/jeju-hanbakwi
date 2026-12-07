"use client";
// 브라우저에게 지금 내 위치를 한 번 묻습니다(계속 따라다니지 않음). 위치는 화면 안에서만 쓰고 서버로 보내지 않습니다.
import { useState } from "react";

type Here = { lat: number; lng: number };
export type LocationState = { status: "idle" } | { status: "loading" } | { status: "ok"; here: Here } | { status: "error" };

export function useMyLocation() {
  const [state, setState] = useState<LocationState>({ status: "idle" });

  function locate() {
    if (typeof navigator === "undefined" || !navigator.geolocation) {
      setState({ status: "error" });
      return;
    }
    setState({ status: "loading" });
    navigator.geolocation.getCurrentPosition(
      (pos) => setState({ status: "ok", here: { lat: pos.coords.latitude, lng: pos.coords.longitude } }),
      () => setState({ status: "error" }), // 권한 거절 · 시간 초과 모두 같은 안내
      { timeout: 10000, maximumAge: 60000 },
    );
  }

  return { state, locate, clear: () => setState({ status: "idle" }) };
}
