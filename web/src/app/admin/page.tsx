// 관리자 화면(/admin). 메뉴는 관리자에게만 보이지만, 주소를 직접 열어도 서버가 401·403 으로 막습니다.
import type { Metadata } from "next";
import { AdminPanel } from "@/components/admin/AdminPanel";
import { BRAND } from "@/lib/brand";

// 검색 엔진에 관리자 화면이 나오지 않게 합니다.
export const metadata: Metadata = { title: BRAND.adminName, robots: { index: false, follow: false } };

export default function AdminPage() {
  return (
    <div className="mx-auto max-w-3xl space-y-4">
      <h1 className="font-title text-2xl font-bold">{BRAND.adminName}</h1>
      <p className="text-sm text-muted">{BRAND.adminIntro}</p>
      <AdminPanel />
    </div>
  );
}
