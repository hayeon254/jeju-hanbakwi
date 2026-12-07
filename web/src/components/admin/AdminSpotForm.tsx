"use client";
// 명소 추가·수정 폼. 선택 칸은 서버의 선택지(/meta)에서만 고르게 해서, 서버 검사(422)에 걸릴 일을 줄입니다.
// 저장은 부모(useAdminSpots.save)가 하고, 여기서는 입력과 오류 표시만 합니다.
import { useState } from "react";
import { AMENITY_FIELDS, emptyForm, formFromSpot, formPoint, pickedPoint, toggle, type SpotFormValues } from "@/lib/spotForm";
import { LocationPicker } from "./LocationPicker";
import type { SaveOutcome } from "@/lib/adminSave";
import type { AdminSpot, Level, Meta } from "@/lib/types";
import { LEVEL_LABEL } from "@/lib/water";

type Props = {
  original: AdminSpot | null; // null 이면 새로 추가
  meta: Meta;
  onSave: (values: SpotFormValues) => Promise<SaveOutcome>;
  onClose: () => void;
};

const input = "w-full rounded-lg border border-line bg-surface px-3 py-2 text-sm focus:border-ink";
const label = "flex flex-col gap-1 text-sm font-semibold";

export function AdminSpotForm({ original, meta, onSave, onClose }: Props) {
  const [values, setValues] = useState<SpotFormValues>(() => (original ? formFromSpot(original) : emptyForm()));
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState<string | null>(null);

  function set<K extends keyof SpotFormValues>(key: K, value: SpotFormValues[K]) {
    setValues((old) => ({ ...old, [key]: value }));
  }

  async function submit(event: React.FormEvent) {
    event.preventDefault();
    setBusy(true);
    setMessage(null);
    const outcome = await onSave(values);
    setBusy(false);
    if (outcome.ok) onClose();
    else setMessage(outcome.message);
  }

  function choose(key: "category" | "area" | "side", text: string, options: string[]) {
    return (
      <label className={label}>
        {text} *
        <select className={input} value={values[key]} onChange={(e) => set(key, e.target.value)} required>
          <option value="">고르기</option>
          {options.map((o) => (
            <option key={o} value={o}>{o}</option>
          ))}
        </select>
      </label>
    );
  }

  function tags(key: "theme_tags" | "companions" | "purposes", text: string, options: string[]) {
    return (
      <fieldset className="space-y-1">
        <legend className="text-sm font-semibold">{text}</legend>
        <div className="flex flex-wrap gap-1.5">
          {options.map((o) => {
            const on = values[key].includes(o);
            return (
              <button
                key={o}
                type="button"
                aria-pressed={on}
                onClick={() => set(key, toggle(values[key], o))}
                className={`rounded-pill border px-3 py-1 text-sm ${on ? "border-ink bg-ink text-white" : "border-line hover:border-ink"}`}
              >
                {o}
              </button>
            );
          })}
        </div>
      </fieldset>
    );
  }

  return (
    <form onSubmit={submit} aria-label={original ? `${original.title} 고치기` : "명소 추가"} className="space-y-4 rounded-card border border-line bg-surface p-4">
      <h2 className="font-title text-lg font-bold">{original ? `${original.id}번 ${original.title} 고치기` : "새 명소 추가"}</h2>

      <div className="grid gap-3 sm:grid-cols-2">
        <label className={`${label} sm:col-span-2`}>
          이름 *
          <input className={input} value={values.title} maxLength={60} onChange={(e) => set("title", e.target.value)} required />
        </label>
        {choose("category", "분류", meta.categories)}
        {choose("area", "제주시 · 서귀포시", meta.areas)}
        {choose("side", "서쪽 · 동쪽", meta.sides)}
        <label className={label}>
          초보 적합(난이도)
          <select className={input} value={values.level} onChange={(e) => set("level", e.target.value as Level)}>
            {meta.levels.map((l) => (
              <option key={l} value={l}>{LEVEL_LABEL[l] ?? l}</option>
            ))}
          </select>
        </label>
        <label className={`${label} sm:col-span-2`}>
          주소
          <input className={input} value={values.address} maxLength={120} onChange={(e) => set("address", e.target.value)} />
        </label>
        <label className={label}>
          위도
          <input className={input} inputMode="decimal" placeholder="예) 33.39" value={values.lat} onChange={(e) => set("lat", e.target.value)} />
        </label>
        <label className={label}>
          경도
          <input className={input} inputMode="decimal" placeholder="예) 126.24" value={values.lng} onChange={(e) => set("lng", e.target.value)} />
        </label>
        <LocationPicker point={formPoint(values)} onPick={(lat, lng) => setValues((old) => ({ ...old, ...pickedPoint(lat, lng) }))} />
        <label className={`${label} sm:col-span-2`}>
          한 줄 소개
          <input className={input} value={values.one_liner} maxLength={120} onChange={(e) => set("one_liner", e.target.value)} />
        </label>
        <label className={`${label} sm:col-span-2`}>
          설명
          <textarea className={`${input} min-h-24`} value={values.overview} maxLength={2000} onChange={(e) => set("overview", e.target.value)} />
        </label>
        <label className={label}>
          해수 · 담수
          <select className={input} value={values.water_type} onChange={(e) => set("water_type", e.target.value)}>
            <option value="">물에 들어가지 않는 곳</option>
            {meta.water_types.map((w) => (
              <option key={w} value={w}>{w}</option>
            ))}
          </select>
        </label>
        <label className="flex items-center gap-2 self-end pb-2 text-sm font-semibold">
          <input type="checkbox" checked={values.official_beach} onChange={(e) => set("official_beach", e.target.checked)} />
          지정 해수욕장
        </label>
      </div>

      {tags("theme_tags", "테마", meta.themes)}
      {tags("companions", "누구랑", meta.companions)}
      {tags("purposes", "뭐할 때", meta.purposes)}

      <fieldset className="space-y-2">
        <legend className="text-sm font-semibold">편의시설 (체크 = 있음, 비우면 &quot;확인 필요&quot;)</legend>
        <div className="flex flex-wrap gap-4 text-sm">
          {AMENITY_FIELDS.map(([key, name]) => (
            <label key={key} className="flex items-center gap-1.5">
              <input type="checkbox" checked={values[key] === "true"} onChange={(e) => set(key, e.target.checked ? "true" : "")} />
              {name}
            </label>
          ))}
        </div>
        <input className={input} placeholder="덧붙임 (예: 샤워실은 개장 기간에만)" value={values.amenity_note} maxLength={200} onChange={(e) => set("amenity_note", e.target.value)} aria-label="편의시설 덧붙임" />
      </fieldset>

      <div className="grid gap-3 sm:grid-cols-2">
        <label className={`${label} sm:col-span-2`}>
          사진 주소
          <input className={input} placeholder="https://… 또는 /photos/파일.jpg" value={values.image_url} maxLength={300} onChange={(e) => set("image_url", e.target.value)} />
        </label>
        <label className={label}>
          사진 출처 (저작자 · 라이선스)
          <input className={input} value={values.image_credit} maxLength={200} onChange={(e) => set("image_credit", e.target.value)} />
        </label>
        <label className={label}>
          사진 원본 주소
          <input className={input} placeholder="https://…" value={values.image_source_url} maxLength={300} onChange={(e) => set("image_source_url", e.target.value)} />
        </label>
      </div>

      {message && (
        <p role="alert" className="rounded-lg bg-alert/10 px-3 py-2 text-sm text-alert">
          {message}
        </p>
      )}
      <div className="flex gap-2">
        <button type="submit" disabled={busy} className="rounded-pill bg-primary px-5 py-2 text-sm font-semibold text-white hover:bg-primary-dark disabled:opacity-50">
          {busy ? "저장 중…" : original ? "고친 내용 저장" : "추가하기"}
        </button>
        <button type="button" onClick={onClose} className="rounded-pill border border-line px-5 py-2 text-sm hover:border-ink">
          닫기
        </button>
      </div>
    </form>
  );
}
