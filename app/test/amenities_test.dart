// 웹의 web/src/lib/amenities.test.ts 와 같은 입력·같은 결과를 확인합니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/amenities.dart';

import 'support.dart';

// 추천 규칙에 영향을 주는 칸을 비워 둔 기본 명소
const base = {
  'level': 'beginner',
  'theme_tags': <String>[],
  'activities': <String>[],
  'category': '해수욕장',
  'official_beach': false,
};

void main() {
  test("amenityRows: 자료에 있으면 '있음', 없으면 '확인 필요' (없다고 단정하지 않음)", () {
    final rows = amenityRows(spotOf(extra: {'has_parking': true, 'has_toilet': null, 'has_shower': true, 'has_store': null}));
    expect(rows.map((r) => (r.label, r.available)), [
      ('주차장', true),
      ('화장실', false),
      ('샤워시설', true),
      ('편의점·매점', false),
    ]);
  });

  group('recommendFor', () {
    test('초보 지정 해수욕장 + 아이와 → 가족·처음인 사람', () {
      final list = recommendFor(spotOf(extra: {...base, 'official_beach': true, 'theme_tags': ['해수욕', '아이와']}));
      expect(list, ['아이와 함께 오는 가족', '물놀이가 처음인 사람 (개장 기간엔 안전 요원)']);
    });

    test('스노쿨링은 난이도에 따라 문구가 다르다', () {
      expect(recommendFor(spotOf(extra: {...base, 'theme_tags': ['스노쿨링']})), contains('스노클링을 처음 해 보는 사람'));
      expect(
        recommendFor(spotOf(extra: {...base, 'level': 'intermediate', 'theme_tags': ['스노쿨링']})),
        contains('수영에 익숙한 스노클러'),
      );
    });

    test('체험·계곡·서핑·상급', () {
      expect(recommendFor(spotOf(extra: {...base, 'theme_tags': ['해녀 체험', '낚시 체험']})), [
        '해녀 문화를 직접 체험하고 싶은 사람',
        '낚시·바릇잡이를 해 보고 싶은 가족',
      ]);
      expect(recommendFor(spotOf(extra: {...base, 'category': '계곡'})), ['한여름 시원한 계곡물을 찾는 사람']);
      expect(recommendFor(spotOf(extra: {...base, 'activities': ['해수욕', '서핑']})), ['파도를 타고 싶은 서퍼']);
      expect(recommendFor(spotOf(extra: {...base, 'level': 'advanced'})), ['수영에 자신 있는 사람 (구명조끼 필수)']);
    });

    test('최대 4개까지만', () {
      final many = recommendFor(spotOf(extra: {
        ...base,
        'official_beach': true,
        'theme_tags': ['아이와', '스노쿨링', '해녀 체험', '카약·배 체험', '주차 편한'],
      }));
      expect(many, hasLength(4));
    });
  });

  test('recommendFor — 해안 드라이브: 물놀이 규칙 대신 드라이브·노을·야경으로', () {
    final drive = {'category': '해안 드라이브', 'theme_tags': ['바다 드라이브']};
    expect(recommendFor(spotOf(extra: {...drive, 'activities': ['드라이브', '노을 감상']})), [
      '차로 바다를 따라 달리고 싶은 사람',
      '노을을 보러 가는 사람',
    ]);
    expect(recommendFor(spotOf(extra: {...drive, 'activities': ['드라이브', '야경 감상']})), contains('밤바다 야경을 보고 싶은 사람'));
  });
}
