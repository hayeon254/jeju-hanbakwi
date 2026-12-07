// 명소 상세의 "오늘 물때"(웹 lib/tide.ts 와 같은 규칙).
// 서버 /sea/today 는 북쪽(제주시)·남쪽(서귀포) 앞바다 두 곳만 주므로, 명소가 있는 시에 맞는 바다를 고릅니다.
// 같은 시 안에서도 동·서 끝은 수십 분 차이가 날 수 있어 화면에는 "대략"이라고 씁니다.
import 'models/sea.dart';
import 'models/spot.dart';

/// 명소에 맞는 앞바다. 서귀포시면 "서귀포 앞바다", 그 밖은 "제주시 앞바다". 없으면 null.
SeaArea? seaAreaFor(Spot spot, List<SeaArea> areas) {
  final key = spot.area == '서귀포시' ? '서귀포' : '제주시';
  for (final a in areas) {
    if (a.area.contains(key)) return a;
  }
  return null;
}

/// 한국 시각 "HH:MM"(한국은 서머타임 없이 UTC+9).
String koreaTime([DateTime? now]) {
  final k = (now ?? DateTime.now()).toUtc().add(const Duration(hours: 9));
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(k.hour)}:${two(k.minute)}';
}

/// 지금 뒤에 오는 첫 물때. 오늘 남은 물때가 없으면 null. ("HH:MM" 글자는 그대로 크기 비교가 됩니다)
Tide? nextTide(List<Tide> tides, String now) {
  for (final t in tides) {
    if (t.time.compareTo(now) > 0) return t;
  }
  return null;
}
