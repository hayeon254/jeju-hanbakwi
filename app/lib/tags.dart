// 명소의 여행 꼬리표(누구랑 · 뭐할 때 · 위치 · 물)를 화면 글자로 바꾸는 순수 함수.
// 웹 web/src/lib/tags.ts 와 같은 규칙입니다. 바꿀 때는 둘 다 고치세요.
import 'models/spot.dart';

/// 물 종류 → 누구나 알아보는 말
const waterLabel = {'해수': '바닷물', '담수': '민물', '해수+담수': '민물+바닷물'};

/// "#연인과" 모양
String hashtag(String tag) => '#$tag';

/// 카드에 쓸 짧은 꼬리표: 누구랑 먼저, 그다음 뭐할 때. 최대 [max] 개.
List<String> cardHashtags(Spot spot, {int max = 3}) =>
    [...spot.companions, ...spot.purposes].take(max).map(hashtag).toList();

/// "제주시 · 서쪽" (한라산 기준). 쪽이 비어 있으면 시만.
String placeLabel(Spot spot) => spot.side.isEmpty ? spot.area : '${spot.area} · ${spot.side}';

/// 상세 화면의 꼬리표 묶음: 누구랑 / 뭐할 때 / 위치 / 물(물에 들어가는 곳만). 빈 묶음은 뺍니다.
List<({String label, List<String> tags})> tagGroups(Spot spot) {
  final water = waterLabel[spot.waterType];
  final groups = [
    (label: '누구랑', tags: spot.companions.map(hashtag).toList()),
    (label: '뭐할 때', tags: spot.purposes.map(hashtag).toList()),
    (label: '위치', tags: [hashtag(spot.area), if (spot.side.isNotEmpty) hashtag(spot.side)]),
    (label: '물', tags: [if (water != null) hashtag(water)]),
  ];
  return groups.where((g) => g.tags.isNotEmpty).toList();
}
