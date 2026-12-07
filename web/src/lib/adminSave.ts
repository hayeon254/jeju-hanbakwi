// 관리자 폼의 "저장"을 누를 때 무엇을 보낼지 정하는 순수 함수. (훅에서 꺼내 화면 없이 테스트합니다)
import { patchBody, toBody, validateForm, type SpotFormValues } from "./spotForm";
import type { AdminSpot } from "./types";

export type SaveOutcome = { ok: true } | { ok: false; message: string };

/** 입력 확인 → 추가면 전체 본문, 수정이면 바뀐 칸만. 바뀐 것이 없으면 보내지 않습니다. */
export function createBodyFor(original: AdminSpot | null, values: SpotFormValues): { ok: true; body: Record<string, unknown> } | { ok: false; message: string } {
  const problem = validateForm(values);
  if (problem) return { ok: false, message: problem };
  if (!original) return { ok: true, body: toBody(values) };
  const body = patchBody(original, values);
  if (Object.keys(body).length === 0) return { ok: false, message: "바뀐 내용이 없어요." };
  return { ok: true, body };
}
