// 가로로 넘기는 카드 줄의 계산. 화면 없이 테스트할 수 있게 순수 함수로 뺐습니다(components/CardScroller.tsx 가 씁니다).

/** 지금 위치에서 앞·뒤로 더 넘길 수 있는지. 소수점 스크롤 값 때문에 1px 은 끝으로 봅니다. */
export function scrollEdges(scrollLeft: number, clientWidth: number, scrollWidth: number) {
  return {
    canPrev: scrollLeft > 1,
    canNext: scrollLeft + clientWidth < scrollWidth - 1,
  };
}

/** 화살표 한 번에 넘길 거리: 보이는 폭의 80%. 다음 카드 일부가 남아 있어야 "이어진다"는 느낌이 납니다. */
export function scrollStep(clientWidth: number, direction: 1 | -1) {
  return Math.round(clientWidth * 0.8) * direction;
}
