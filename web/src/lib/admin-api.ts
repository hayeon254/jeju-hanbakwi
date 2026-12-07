// 관리자 주소(/admin/spots)와 선택지(/meta)를 부르는 곳.
// api.ts 는 서버에서만 도는 함수(next/server)를 써서, 버튼을 누를 때마다 브라우저에서 부르는 관리자 화면은 이 파일을 씁니다.
// 로그인 토큰을 Authorization 머리글로 보냅니다. 관리자인지는 서버가 정합니다(401 로그인 필요 · 403 관리자 아님).
import type { Result } from "./api";
import type { AdminSpot, AdminSpotList, Meta } from "./types";

const API_URL = process.env.NEXT_PUBLIC_API_URL || "http://localhost:8000";

/** 보기 조건: "" = 모두, "visible" = 보이는 곳만, "hidden" = 숨긴 곳만 */
export type HiddenFilter = "" | "visible" | "hidden";

export type AdminQuery = { q: string; hidden: HiddenFilter; page: number; size: number };

/** 목록 주소의 쿼리 글자. 빈 찾을 말·"모두"는 보내지 않습니다. */
export function adminSpotsPath({ q, hidden, page, size }: AdminQuery): string {
  const params = new URLSearchParams();
  if (q.trim()) params.set("q", q.trim());
  if (hidden) params.set("hidden", hidden === "hidden" ? "true" : "false");
  params.set("page", String(page));
  params.set("size", String(size));
  return `/admin/spots?${params.toString()}`;
}

async function call<T>(path: string, token: string | null, init: RequestInit = {}): Promise<Result<T>> {
  const headers: Record<string, string> = { "Content-Type": "application/json" };
  if (token) headers.Authorization = `Bearer ${token}`;
  try {
    const response = await fetch(`${API_URL}${path}`, { ...init, headers, cache: "no-store" });
    if (!response.ok) {
      // 서버가 안내 글(detail)을 주면 그대로 보여 줍니다. 422 는 detail 이 목록이라 첫 줄의 msg 를 씁니다.
      const body = await response.json().catch(() => null);
      const detail = typeof body?.detail === "string" ? body.detail : Array.isArray(body?.detail) ? body.detail[0]?.msg : null;
      return { ok: false, status: response.status, message: detail ?? `서버가 ${response.status} 을(를) 돌려줬어요.` };
    }
    return { ok: true, data: (await response.json()) as T };
  } catch {
    return { ok: false, status: null, message: "서버에 연결하지 못했어요." };
  }
}

export function fetchMeta(): Promise<Result<Meta>> {
  return call<Meta>("/meta", null);
}

export function fetchAdminSpots(token: string, query: AdminQuery): Promise<Result<AdminSpotList>> {
  return call<AdminSpotList>(adminSpotsPath(query), token);
}

export function createAdminSpot(token: string, body: Record<string, unknown>): Promise<Result<AdminSpot>> {
  return call<AdminSpot>("/admin/spots", token, { method: "POST", body: JSON.stringify(body) });
}

export function updateAdminSpot(token: string, id: number, body: Record<string, unknown>): Promise<Result<AdminSpot>> {
  return call<AdminSpot>(`/admin/spots/${id}`, token, { method: "PATCH", body: JSON.stringify(body) });
}
