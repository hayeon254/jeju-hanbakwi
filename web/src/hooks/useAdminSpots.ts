"use client";
// 관리자 명소 목록의 상태: 찾을 말 · 보기 조건 · 불러오기 · 더 보기(커서) · 숨기기/다시 보이기 · 추가/수정 저장.
// 관리자인지(403)도 여기서 알게 됩니다. 화면은 status 만 보고 무엇을 그릴지 정합니다.
import { useCallback, useEffect, useRef, useState } from "react";
import { appendPage, createAdminSpot, fetchAdminSpots, fetchMeta, updateAdminSpot, type HiddenFilter } from "@/lib/admin-api";
import { createBodyFor, type SaveOutcome } from "@/lib/adminSave";
import type { SpotFormValues } from "@/lib/spotForm";
import type { AdminSpot, AdminSpotList, Meta } from "@/lib/types";

const PAGE_SIZE = 20;

/** loading 불러오는 중 · ready 목록 있음 · forbidden 관리자 아님(403) · login 다시 로그인(401) · error 서버 오류 */
export type AdminStatus = "loading" | "ready" | "forbidden" | "login" | "error";

export function useAdminSpots(token: string | null) {
  const [q, setQ] = useState(""); // 실제로 찾은 말 (입력 칸 글자는 화면이 들고 있다가 "찾기"를 누르면 넘깁니다)
  const [hidden, setHiddenFilter] = useState<HiddenFilter>("");
  const [list, setList] = useState<AdminSpotList | null>(null);
  const [status, setStatus] = useState<AdminStatus>("loading");
  const [error, setError] = useState<string | null>(null);
  const [busyId, setBusyId] = useState<number | null>(null);
  const [meta, setMeta] = useState<Meta | null>(null);
  const [reloadKey, setReloadKey] = useState(0);
  const [loadingMore, setLoadingMore] = useState(false);
  const request = useRef(0); // 찾을 말·조건이 바뀌면 번호가 올라, 늦게 온 응답(첫 쪽·더 보기)을 버립니다

  useEffect(() => {
    fetchMeta().then((result) => result.ok && setMeta(result.data));
  }, []);

  useEffect(() => {
    if (!token) return;
    const mine = ++request.current; // 빨리 여러 번 찾을 때 늦게 온 옛 응답이 새 목록을 덮지 않게 합니다
    fetchAdminSpots(token, { q, hidden, cursor: null, size: PAGE_SIZE }).then((result) => {
      if (mine !== request.current) return;
      if (result.ok) {
        setList(result.data);
        setStatus("ready");
        return;
      }
      setStatus(result.status === 403 ? "forbidden" : result.status === 401 ? "login" : "error");
      setError(result.message);
    });
  }, [token, q, hidden, reloadKey]);

  const search = useCallback((next: string) => {
    setStatus("loading");
    setQ(next);
  }, []);

  const changeFilter = useCallback((next: HiddenFilter) => {
    setStatus("loading");
    setHiddenFilter(next);
  }, []);

  /** 다음 쪽(next_cursor 부터)을 받아 목록 뒤에 붙입니다. 쪽 번호로 건너뛰지 않아, 그 사이 명소가 더해지거나 숨겨져도 겹치거나 빠지지 않습니다. */
  async function loadMore() {
    const cursor = list?.next_cursor;
    if (!token || cursor == null || loadingMore) return;
    const mine = request.current;
    setLoadingMore(true);
    setError(null);
    const result = await fetchAdminSpots(token, { q, hidden, cursor, size: PAGE_SIZE });
    if (mine !== request.current) return; // 그 사이 찾을 말이 바뀜 → 새 첫 쪽을 쓰므로 버림
    setLoadingMore(false);
    if (result.ok) setList((old) => (old ? appendPage(old, result.data) : result.data));
    else setError(result.message);
  }

  const reload = useCallback(() => {
    setStatus("loading");
    setLoadingMore(false);
    setReloadKey((key) => key + 1);
  }, []);

  /** 그 줄만 응답 값으로 바꿉니다. "보이는 곳만"에서 숨겨도 줄이 바로 사라지지 않아, 잘못 눌렀을 때 그 자리에서 되돌릴 수 있습니다. */
  function replace(spot: AdminSpot) {
    setList((old) => (old ? { ...old, items: old.items.map((s) => (s.id === spot.id ? spot : s)) } : old));
  }

  async function setHidden(spot: AdminSpot, nextHidden: boolean) {
    if (!token) return;
    setBusyId(spot.id);
    setError(null);
    const result = await updateAdminSpot(token, spot.id, { hidden: nextHidden });
    setBusyId(null);
    if (result.ok) replace(result.data);
    else setError(result.message);
  }

  /** 추가(original 이 null) 또는 수정. 결과를 돌려줘 폼이 오류를 폼 아래에 보여 줄 수 있게 합니다. */
  async function save(original: AdminSpot | null, values: SpotFormValues): Promise<SaveOutcome> {
    if (!token) return { ok: false, message: "로그인이 필요해요." };
    const plan = createBodyFor(original, values);
    if (!plan.ok) return plan;
    const result = original ? await updateAdminSpot(token, original.id, plan.body) : await createAdminSpot(token, plan.body);
    if (!result.ok) return { ok: false, message: result.message };
    if (original) replace(result.data);
    else setList((old) => (old ? { ...old, items: [result.data, ...old.items], total: old.total + 1 } : old)); // 방금 넣은 곳을 맨 위에
    return { ok: true };
  }

  return { q, hidden, list, status, error, busyId, meta, loadingMore, search, changeFilter, loadMore, reload, setHidden, save };
}
