/// 첫 화면 소개 글을 화면 폭에 맞춰 줄로 나눕니다. 화면 없이 테스트할 수 있게 "한 줄에 들어가는지"는 함수로 받습니다.
///
/// - 문단 하나가 한 줄에 들어가면 그대로 한 줄.
/// - 넘치면 구절 경계에서만 끊습니다. 낱말 중간("반짝일까/요")에서 끊겨 어색해지는 것을 막으려는 것입니다.
List<String> fitParagraphs(List<List<String>> paragraphs, bool Function(String line) fits) {
  final lines = <String>[];
  for (final phrases in paragraphs) {
    var current = '';
    for (final phrase in phrases) {
      final joined = current.isEmpty ? phrase : '$current $phrase';
      if (current.isEmpty || fits(joined)) {
        current = joined;
      } else {
        lines.add(current);
        current = phrase;
      }
    }
    if (current.isNotEmpty) lines.add(current);
  }
  return lines;
}
