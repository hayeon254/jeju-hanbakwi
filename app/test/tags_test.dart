import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/tags.dart';

import 'support.dart';

final drive = spotOf(extra: {
  'companions': ['연인과', '친구와'],
  'purposes': ['드라이브', '산책'],
  'side': '서쪽',
  'water_type': null,
});
final valley = spotOf(extra: {
  'area': '서귀포시',
  'companions': ['가족과'],
  'purposes': ['계곡'],
  'side': '동쪽',
  'water_type': '담수',
});

void main() {
  test('cardHashtags: 누구랑 먼저, 뭐할 때 다음으로 3개까지', () {
    expect(cardHashtags(drive), ['#연인과', '#친구와', '#드라이브']);
    expect(cardHashtags(valley), ['#가족과', '#계곡']);
    expect(cardHashtags(spotOf()), isEmpty); // 옛 서버처럼 칸이 없어도 빈 목록
  });

  test('placeLabel: 시와 한라산 기준 쪽', () {
    expect(placeLabel(drive), '제주시 · 서쪽');
    expect(placeLabel(spotOf()), '제주시');
  });

  test('tagGroups: 물에 들어가는 곳은 물 종류까지, 드라이브는 물 칸 없음', () {
    expect(tagGroups(valley).map((g) => '${g.label}:${g.tags.join(' ')}'),
        ['누구랑:#가족과', '뭐할 때:#계곡', '위치:#서귀포시 #동쪽', '물:#민물']);
    expect(tagGroups(drive).map((g) => g.label), ['누구랑', '뭐할 때', '위치']);
  });
}
