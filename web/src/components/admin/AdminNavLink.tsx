"use client";
// 머리말의 "명소 관리" 메뉴. 관리자로 로그인했을 때만 보입니다. (머리말은 서버 화면이라 이 부분만 브라우저 쪽으로 뺐습니다)
import Link from "next/link";
import { useIsAdmin } from "@/hooks/useIsAdmin";
import { useLogin } from "@/hooks/useLogin";
import { BRAND } from "@/lib/brand";

export function AdminNavLink() {
  const login = useLogin();
  const isAdmin = useIsAdmin(login.token);
  if (!isAdmin) return null;
  return (
    <Link href="/admin" className="rounded-pill px-2 py-2 hover:bg-sand sm:px-3">
      {/* 폰 폭에서는 메뉴가 하나 늘어 머리말이 옆으로 넘치므로(실측 456px 에서 17px) 짧게 "관리"로 씁니다. */}
      <span className="sm:hidden">관리</span>
      <span className="hidden sm:inline">{BRAND.adminName}</span>
    </Link>
  );
}
