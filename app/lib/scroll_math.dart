/// 가로로 넘기는 카드 줄의 계산(widgets/card_scroller.dart 가 씁니다). 화살표 규칙은 웹 lib/scroll.ts 와 같습니다.
library;

/// 지금 위치에서 앞·뒤로 더 넘길 수 있는지. 소수점 오차 때문에 1px 은 끝으로 봅니다.
({bool canPrev, bool canNext}) scrollEdges(double offset, double maxExtent) =>
    (canPrev: offset > 1, canNext: offset < maxExtent - 1);

/// 화살표 한 번에 갈 위치. 보이는 폭의 80% 안에 들어가는 카드 수(최소 1장)만큼, 카드 시작에 딱 맞춰 넘깁니다.
/// (웹은 CSS 스냅이 카드 시작에 맞춰 주지만, 앱은 직접 맞춰야 카드가 어중간하게 잘려 보이지 않습니다)
double nextOffset({
  required double current,
  required double viewport,
  required double itemExtent, // 카드 폭 + 사이 간격
  required double maxExtent,
  required int direction, // 1 = 다음, -1 = 앞
}) {
  final cards = ((viewport * 0.8) / itemExtent).floor().clamp(1, 1 << 20);
  final index = (current / itemExtent).round() + cards * direction;
  return (index * itemExtent).clamp(0.0, maxExtent);
}

/// 폭이 제각각인 줄(홈 카테고리)에서 화살표 한 번에 갈 위치: 보이는 폭의 70% 만큼, 처음과 끝을 넘지 않게.
double pageOffset({
  required double current,
  required double viewport,
  required double maxExtent,
  required int direction, // 1 = 다음, -1 = 앞
}) =>
    (current + viewport * 0.7 * direction).clamp(0.0, maxExtent);
