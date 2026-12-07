"use client";
// 머리말에 "명소 관리" 메뉴를 보여 줄지 정하는 훅. 서버에 관리자 목록을 1개만 물어 200 이면 관리자로 봅니다.
// 메뉴를 숨기는 것은 편의일 뿐이고, 실제로 막는 일은 서버가 합니다(401·403).
import { useEffect, useState } from "react";
import { fetchAdminSpots } from "@/lib/admin-api";

export function useIsAdmin(token: string | null): boolean {
  const [adminToken, setAdminToken] = useState<string | null>(null); // 관리자로 확인된 토큰

  useEffect(() => {
    if (!token) return;
    let stale = false;
    fetchAdminSpots(token, { q: "", hidden: "", cursor: null, size: 1 }).then((result) => {
      if (!stale) setAdminToken(result.ok ? token : null);
    });
    return () => {
      stale = true;
    };
  }, [token]);

  // 로그아웃하면(토큰이 바뀌거나 없어지면) 바로 메뉴를 숨깁니다.
  return token !== null && adminToken === token;
}
