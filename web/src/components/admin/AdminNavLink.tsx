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
    // 옆 여백은 머리말의 다른 메뉴(app/layout.tsx)와 같게 둡니다. 폰 폭에서 메뉴가 4개가 되어도 넘치지 않게 줄여 둔 값입니다.
    <Link href="/admin" className="rounded-pill px-1.5 py-2 hover:bg-sand sm:px-3">
      {BRAND.adminMenu}
    </Link>
  );
}
