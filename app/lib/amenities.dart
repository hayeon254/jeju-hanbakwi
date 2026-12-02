// 상세 화면의 "편의시설" 칸과 "이런 분께 추천해요". 웹의 web/src/lib/amenities.ts 와 같은 규칙입니다.
import 'models/spot.dart';

typedef AmenityRow = ({String key, String label, bool available});

/// 주차장·화장실·샤워시설·편의점. 자료에 없으면 "없음"이 아니라 "확인 필요"로 보여 줍니다.
List<AmenityRow> amenityRows(Spot spot) => [
      (key: 'parking', label: '주차장', available: spot.hasParking == true),
      (key: 'toilet', label: '화장실', available: spot.hasToilet == true),
      (key: 'shower', label: '샤워시설', available: spot.hasShower == true),
      (key: 'store', label: '편의점·매점', available: spot.hasStore == true),
    ];

/// 이런 분께 추천해요 — 난이도·테마·물놀이 종류로 골라 봅니다. (사람이 쓴 추천이 아니라 자료로 고른 것)
/// 앞에 있는 규칙이 먼저이고, 최대 4개까지 보여 줍니다.
List<String> recommendFor(Spot spot) {
  bool has(String theme) => spot.themeTags.contains(theme);
  bool does(String word) => spot.activities.any((a) => a.contains(word));
  final beginner = spot.level == 'beginner';
  // 해안도로는 물놀이 규칙(난이도·안전 요원)이 맞지 않아 따로 골라 줍니다(웹 amenities.ts 와 같음).
  if (spot.category == '해안 드라이브') {
    return [
      '차로 바다를 따라 달리고 싶은 사람',
      if (does('노을')) '노을을 보러 가는 사람',
      if (does('야경')) '밤바다 야경을 보고 싶은 사람',
    ];
  }
  final list = <String>[
    if (has('아이와') && beginner) '아이와 함께 오는 가족',
    if (spot.officialBeach && beginner) '물놀이가 처음인 사람 (개장 기간엔 안전 요원)',
    if (has('스노쿨링')) beginner ? '스노클링을 처음 해 보는 사람' : '수영에 익숙한 스노클러',
    if (does('서핑')) '파도를 타고 싶은 서퍼',
    if (has('해녀 체험')) '해녀 문화를 직접 체험하고 싶은 사람',
    if (has('카약·배 체험')) '물에 들어가지 않고 바닷속을 보고 싶은 사람',
    if (has('낚시 체험')) '낚시·바릇잡이를 해 보고 싶은 가족',
    if (spot.category == '계곡') '한여름 시원한 계곡물을 찾는 사람',
    if (spot.category == '용천수 물놀이장') '차가운 용천수에서 놀고 싶은 사람',
    if (spot.level == 'advanced') '수영에 자신 있는 사람 (구명조끼 필수)',
    if (has('주차 편한')) '차로 여행하는 사람',
  ];
  return list.take(4).toList();
}
