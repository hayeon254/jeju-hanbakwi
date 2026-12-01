// 여러 곳에서 반복해서 쓰는 Tailwind 클래스 묶음. 칩 모양을 바꾸려면 여기만 고치세요.

/** 칩(지역 선택). selected 면 검은색으로 채워집니다. */
export function chip(selected: boolean) {
  return `inline-flex shrink-0 items-center rounded-pill border px-4 py-2 text-sm font-medium transition-colors ${
    selected
      ? "border-ink bg-ink text-white"
      : "border-line bg-surface text-ink hover:border-ink"
  }`;
}
