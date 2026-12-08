// 웹의 web/src/lib/water.test.ts · experiences.test.ts 와 같은 입력·같은 결과를 확인합니다.
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/models/spot.dart';
import 'package:jeju_hanbakwi/models/sea.dart';
import 'package:jeju_hanbakwi/tide.dart';
import 'package:jeju_hanbakwi/water.dart';

import 'support.dart';

final spots = [
  spotOf(id: 1, title: '판포포구', extra: {
    'category': '포구',
    'theme_tags': ['스노쿨링', '아이와'],
    'activities': ['스노클링'],
    'address': '제주시 판포포구',
  }),
  spotOf(id: 2, title: '곽지해수욕장', extra: {'address': '제주시 애월읍 곽지리', 'theme_tags': ['해수욕']}),
  spotOf(id: 3, title: '논짓물', extra: {
    'area': '서귀포시',
    'address': '서귀포시 논짓물',
    'theme_tags': ['아이와'],
    'coast': '남쪽 해안',
  }),
  spotOf(id: 4, title: '좌표 없는 명소', extra: {
    'area': '서귀포시',
    'address': '서귀포시',
    'lat': null,
    'lng': null,
    'theme_tags': ['스노쿨링'],
  }),
];

List<int> ids(List<Spot> list) => list.map((s) => s.id).toList();

void main() {
  group('filterSpots', () {
    test('조건이 없으면 모두 돌려준다', () {
      expect(filterSpots(spots), hasLength(4));
    });

    test('지역과 테마를 함께 만족해야 한다', () {
      expect(ids(filterSpots(spots, city: '제주시', theme: '아이와')), [1]);
      expect(ids(filterSpots(spots, city: '서귀포시')), [3, 4]);
    });

    test('검색어는 주소·해안·물놀이 종류·테마에서도 찾는다', () {
      expect(ids(filterSpots(spots, query: ' 애월 ')), [2]);
      expect(ids(filterSpots(spots, query: '스노클링')), [1]);
      expect(ids(filterSpots(spots, query: '스노쿨링')), [1, 4]);
      expect(ids(filterSpots(spots, query: '남쪽')), [3]);
    });

    test('맞는 곳이 없으면 빈 목록', () {
      expect(filterSpots(spots, query: '없는곳'), isEmpty);
    });
  });

  test('withCoords: 좌표가 없는 명소는 지도에서 뺀다', () {
    expect(ids(withCoords(spots)), [1, 2, 3]);
  });

  test('테마는 서버 선택지(GET /meta)와 같은 순서', () {
    expect(themes, ['해수욕', '스노쿨링', '아이와', '주차 편한', '해녀 체험', '카약·배 체험', '낚시 체험', '바다 풍경', '드라이브']);
  });

  group('byPopularity', () {
    test('검색 건수가 많은 순, 건수가 없으면 뒤로(그 안에서는 id 순)', () {
      final list = [
        spotOf(id: 1, extra: {'search_count': 23722}),
        spotOf(id: 2),
        spotOf(id: 3, extra: {'search_count': 121832}),
        spotOf(id: 4),
      ];
      expect(ids(byPopularity(list)), [3, 1, 2, 4]);
      expect(ids(list), [1, 2, 3, 4], reason: '원래 목록은 바꾸지 않는다');
    });
  });

  test('shortName: 괄호와 "해수욕장"을 떼어 짧게 만든다', () {
    expect(shortName('김녕해수욕장'), '김녕');
    expect(shortName('우도 산호해변(서빈백사)'), '우도 산호해변');
    expect(shortName('한담해변 투명카약 (청아투명카약)'), '한담해변 투명카약');
    expect(shortName('판포포구'), '판포포구');
  });

  test('formatSearchCount: 만 단위는 소수 한 자리, 그 아래는 쉼표', () {
    expect(formatSearchCount(121832), '12.2만');
    expect(formatSearchCount(10247), '1만');
    expect(formatSearchCount(8091), '8,091');
    expect(formatSearchCount(12345678), '1,234.6만');
  });

  test('seasonNote: 철이면 "지금 개장 철", 아니면 개장 달, 연중이면 없음', () {
    final beach = spotOf(extra: {'season': '6월 말~8월 말 무렵 개장 (해마다 제주도가 공고)', 'official_beach': true});
    expect(seasonNote(beach, 7), (text: '지금 개장 철', now: true));
    expect(seasonNote(beach, 12), (text: '개장 6~8월', now: false));
    expect(seasonNote(spotOf(extra: {'season': '4~10월 09:00~18:00', 'official_beach': false}), 5), (text: '지금 이용 철', now: true));
    expect(seasonNote(spotOf(extra: {'season': '연중 (날씨에 따라 운항)', 'official_beach': false}), 1), isNull);
    expect(koreaMonth(DateTime.utc(2026, 11, 30, 16)), 12); // 한국은 이미 12월 1일 새벽
  });

  test('cardBadge: 체험 > 드라이브 > 없음, 지정 해수욕장은 꼬리표 없음', () {
    expect(cardBadge(spotOf(extra: {'category': '물놀이 체험', 'official_beach': false})), '체험');
    expect(cardBadge(spotOf(extra: {'category': '해안 드라이브', 'official_beach': false})), '드라이브');
    expect(cardBadge(spotOf(extra: {'official_beach': true})), isNull);
    expect(cardBadge(spotOf(extra: {'category': '포구', 'official_beach': false})), isNull);
  });

  test('isDrive: 종류가 해안 드라이브일 때만(지도 보라 점, 물놀이 칸 숨김)', () {
    expect(isDrive(spotOf(extra: {'category': '해안 드라이브'})), isTrue);
    expect(isDrive(spotOf(extra: {'category': '해수욕장'})), isFalse);
    expect(isDrive(spotOf(extra: {'category': '물놀이 체험'})), isFalse);
  });

  test('isDry: 해안도로와 물 종류가 빈 바다 풍경은 물에 들어가지 않는 곳', () {
    expect(isDry(spotOf(extra: {'category': '해안 드라이브', 'water_type': null})), isTrue);
    expect(isDry(spotOf(extra: {'category': '지질 명소', 'water_type': null})), isTrue);
    expect(isDry(spotOf(extra: {'category': '해수욕장', 'water_type': '해수'})), isFalse);
  });

  group('체험', () {
    test('체험 테마는 모두 서버 테마 목록에 있다', () {
      for (final kind in experiences) {
        expect(themes, contains(kind.theme));
      }
    });

    test('종류별로 묶고, 여러 체험을 하는 곳은 여러 묶음에 넣는다', () {
      final hado = spotOf(id: 1, extra: {'theme_tags': ['해녀 체험', '낚시 체험']});
      final kayak = spotOf(id: 2, extra: {'theme_tags': ['카약·배 체험']});
      final beach = spotOf(id: 3);
      final groups = groupByExperience([hado, kayak, beach]);
      expect(groups.map((g) => g.kind.theme), ['해녀 체험', '카약·배 체험', '낚시 체험']);
      expect(groups.map((g) => ids(g.spots)), [
        [1],
        [2],
        [1],
      ]);
    });

    test('보기만 하세요 안내: 포구·바위 해안·체험·해녀·바릇잡이', () {
      expect(needsLookOnlyNotice(spotOf(extra: {'category': '포구'})), isTrue);
      expect(needsLookOnlyNotice(spotOf(extra: {'theme_tags': ['낚시 체험']})), isTrue);
      expect(needsLookOnlyNotice(spotOf(extra: {'activities': ['바릇잡이']})), isTrue);
      expect(needsLookOnlyNotice(spotOf()), isFalse);
    });
  });

  test('오늘 물때: 시에 맞는 앞바다, 지금 뒤의 첫 물때, 한국 시각', () {
    final today = SeaToday.fromJson({'updated_at': '', 'source': '', 'areas': [
      for (final name in ['제주시 앞바다', '서귀포 앞바다'])
        {'area': name, 'weather': {'label': '맑음', 'icon': 'sun', 'temp': 1}, 'wind': {'speed': 1, 'gust': 1, 'direction': '북', 'level': '약함'},
         'wave': {'height': 0.5, 'period': 5, 'level': '보통'}, 'tides': [
           {'time': '03:10', 'type': '간조', 'height': -1}, {'time': '09:20', 'type': '만조', 'height': 1}, {'time': '15:40', 'type': '간조', 'height': -1}],
         'advice': ''},
    ]});
    expect(seaAreaFor(spotOf(extra: {'area': '서귀포시'}), today.areas)?.area, '서귀포 앞바다');
    expect(seaAreaFor(spotOf(extra: {'area': '제주시'}), today.areas)?.area, '제주시 앞바다');
    expect(nextTide(today.areas.first.tides, '10:00')?.time, '15:40');
    expect(nextTide(today.areas.first.tides, '16:00'), isNull);
    expect(koreaTime(DateTime.utc(2026, 12, 7, 5, 7)), '14:07');
  });
}
