import 'dart:math' as math;

// 물놀이 명소를 고르고 찾는 순수 함수. 웹의 web/src/lib/water.ts · experiences.ts 와 같은 규칙·같은 결과를 냅니다.
// 화면 없이 test/water_test.dart 에서 확인합니다. 선택지는 서버의 api/constants.py (GET /meta) 와 같은 이름입니다.
import 'models/spot.dart';

const levelLabel = {'beginner': '초보', 'intermediate': '중급', 'advanced': '상급'};

const cities = ['제주시', '서귀포시'];

const themes = ['해수욕', '스노쿨링', '아이와', '주차 편한', '해녀 체험', '카약·배 체험', '낚시 체험', '바다 풍경', '드라이브'];

/// 드라이브(해안도로)의 종류 이름. 물에 들어가는 곳이 아니라 난이도·수심·안전 요원 칸을 보여 주지 않습니다.
const driveCategory = '해안 드라이브';

/// 해안도로(드라이브)인가. 지도에서 보라 점으로 찍고, 물놀이 칸을 숨기는 데 씁니다(웹 isDrive 와 같음).
bool isDrive(Spot spot) => spot.category == driveCategory;

/// 물에 들어가지 않는 곳인가(해안도로, 산방산·광치기해변 같은 바다 풍경). 웹 isDry 와 같음.
/// 서버가 물 종류(water_type)를 비워 보내는 곳이라 난이도·수심·안전 요원 칸을 숨깁니다.
bool isDry(Spot spot) => isDrive(spot) || spot.waterType == null;

/// 지역·테마·검색어를 모두 만족하는 명소만 남깁니다. 비어 있는(null·빈 글자) 조건은 건너뜁니다.
List<Spot> filterSpots(List<Spot> spots, {String? city, String? theme, String? query}) {
  final q = (query ?? '').trim().toLowerCase();
  return spots.where((spot) {
    if (city != null && city.isNotEmpty && spot.area != city) return false;
    if (theme != null && theme.isNotEmpty && !spot.themeTags.contains(theme)) return false;
    if (q.isNotEmpty) {
      // 이름뿐 아니라 주소·해안·분류·할 수 있는 물놀이·테마로도 찾습니다. ("애월", "스노클링" 등)
      final text = [spot.title, spot.address, spot.coast, spot.category, ...spot.activities, ...spot.themeTags]
          .join(' ')
          .toLowerCase();
      if (!text.contains(q)) return false;
    }
    return true;
  }).toList();
}

/// 검색 건수가 많은 순서. 건수가 없는(순위권 밖) 곳은 뒤로, 그 안에서는 원래 순서(id)대로 둡니다.
List<Spot> byPopularity(List<Spot> spots) {
  final sorted = [...spots];
  sorted.sort((a, b) {
    final byCount = (b.searchCount ?? -1).compareTo(a.searchCount ?? -1);
    return byCount != 0 ? byCount : a.id.compareTo(b.id);
  });
  return sorted;
}

/// 지도에 찍을 수 있는(좌표가 있는) 명소만.
List<Spot> withCoords(List<Spot> spots) => spots.where((s) => s.hasLocation).toList();

/// 지도 점 위에 쓸 짧은 이름. 괄호 속 설명과 "해수욕장"을 떼어 냅니다. ("김녕해수욕장" → "김녕")
String shortName(String title) {
  final name = title.replaceAll(RegExp(r'\s*\(.*?\)\s*'), '').replaceAll(RegExp(r'해수욕장$'), '').trim();
  return name.isEmpty ? title : name;
}

/// 세 자리마다 쉼표: 8091 → "8,091"
String withCommas(int value) {
  final digits = value.abs().toString();
  final out = StringBuffer(value < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(',');
    out.write(digits[i]);
  }
  return out.toString();
}

/// 검색 건수를 짧게: 121832 → "12.2만", 8091 → "8,091". 카드에 "내비 검색 12.2만건"처럼 씁니다.
String formatSearchCount(int count) {
  if (count >= 10000) {
    // 소수 첫째 자리까지: 121832 → 천 단위로 반올림 122 → "12" + ".2"
    final tenths = (count / 1000).round();
    final decimal = tenths % 10 == 0 ? '' : '.${tenths % 10}';
    return '${withCommas(tenths ~/ 10)}$decimal만';
  }
  return withCommas(count);
}

/// 카드 사진 위 작은 꼬리표. 체험이면 "체험", 해안도로면 "드라이브", 아니면 null.
/// "지정 해수욕장" 꼬리표는 카드가 복잡해 보여 달지 않습니다(안전 요원 정보는 상세 화면에서 봅니다).
String? cardBadge(Spot spot) {
  if (spot.category == '물놀이 체험') return '체험';
  if (isDrive(spot)) return '드라이브';
  return null;
}

/// 한국 시각으로 지금 몇 월인지(1~12). 폰 시간대가 달라도 제주 기준 달을 씁니다(한국은 서머타임 없이 UTC+9).
int koreaMonth([DateTime? now]) => (now ?? DateTime.now()).toUtc().add(const Duration(hours: 9)).month;

final _seasonRange = RegExp(r'^(\d{1,2})월?\s*(?:초|중순|말)?\s*~\s*(\d{1,2})월');

/// 카드에 붙일 "개장 철" 한 줄(웹 seasonNote 와 같음). season 맨 앞의 달 범위만 읽고,
/// 연중 여는 곳이나 달을 읽을 수 없는 곳은 null. 날짜는 해마다 바뀌어 "철"이라고만 씁니다.
({String text, bool now})? seasonNote(Spot spot, int month) {
  final m = _seasonRange.firstMatch(spot.season.trim());
  if (m == null) return null;
  final from = int.parse(m.group(1)!), to = int.parse(m.group(2)!);
  final now = from <= to ? month >= from && month <= to : month >= from || month <= to;
  final word = spot.officialBeach ? '개장' : '이용';
  return now ? (text: '지금 $word 철', now: true) : (text: '$word $from~$to월', now: false);
}

// ---- 체험(해녀·카약·배·낚시) ----

typedef ExperienceKind = ({String theme, String title, String desc});

const List<ExperienceKind> experiences = [
  (
    theme: '해녀 체험',
    title: '해녀 체험',
    desc: '해녀와 강사에게 물에 뜨는 법과 숨 쉬는 법을 배우고 함께 바다에 들어가 봐요. 예약이 꼭 필요해요.',
  ),
  (
    theme: '카약·배 체험',
    title: '카약·배 체험',
    desc: '바닥이 투명한 카약이나 전통 뗏목 테우를 타고 물에 들어가지 않고도 바닷속을 봐요.',
  ),
  (
    theme: '낚시 체험',
    title: '낚시 체험',
    desc: '어촌 마을에서 대나무 낚시·구멍낚시·선상낚시와 바릇잡이를 해 봐요. 정해진 장소에서만 해요.',
  ),
];

/// 체험 마을·업체인가. (지도에서 주황 점으로 찍습니다)
bool isExperience(Spot spot) => spot.category == '물놀이 체험';

/// 체험 종류별로 묶습니다. 한 곳이 여러 체험을 하면 여러 묶음에 들어갑니다. (예: 하도 = 해녀 + 낚시)
List<({ExperienceKind kind, List<Spot> spots})> groupByExperience(List<Spot> spots) => [
      for (final kind in experiences) (kind: kind, spots: spots.where((s) => s.themeTags.contains(kind.theme)).toList()),
    ];

/// "보기만 하세요" 안내가 필요한 곳인가.
/// 해녀 작업장·마을 어장·보호구역이 있을 수 있는 포구·바위 해안, 해녀·낚시 체험, 바릇잡이를 하는 곳에 붙입니다.
bool needsLookOnlyNotice(Spot spot) {
  if (['포구', '바위 해안', '물놀이 체험'].contains(spot.category)) return true;
  if (spot.themeTags.any((t) => t == '해녀 체험' || t == '낚시 체험')) return true;
  return spot.activities.any((a) => a.contains('해녀') || a.contains('바릇잡이'));
}

// ---- 내 위치에서 가까운 순 ----

/// 두 좌표 사이 거리(km). 제주 안 거리는 평면처럼 셈해도 오차가 1% 안팎이라 충분합니다(웹 distanceKm 과 같음).
double distanceKm((double, double) a, (double, double) b) {
  const toRad = math.pi / 180;
  final dy = (b.$1 - a.$1) * toRad;
  final dx = (b.$2 - a.$2) * toRad * math.cos(a.$1 * toRad);
  return 6371 * math.sqrt(dx * dx + dy * dy);
}

/// 내 위치에서 가까운 순서. 좌표가 없는 곳은 거리를 알 수 없어 맨 뒤로 보냅니다.
List<Spot> sortByDistance(List<Spot> spots, (double, double) here) {
  double km(Spot s) => s.hasLocation ? distanceKm(here, (s.lat!, s.lng!)) : double.infinity;
  return [...spots]..sort((a, b) => km(a).compareTo(km(b)));
}

/// 거리 글자: 1km 안은 m, 그 밖은 소수 한 자리 km.
String formatDistance(double km) => km < 1 ? '${(km * 1000).round()}m' : '${km.toStringAsFixed(1)}km';
