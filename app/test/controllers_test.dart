import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/water.dart';
import 'package:jeju_hanbakwi/controllers/sea_controller.dart';
import 'package:jeju_hanbakwi/controllers/spot_detail_controller.dart';
import 'package:jeju_hanbakwi/controllers/spots_controller.dart';

import 'support.dart';

final sample = [
  spotOf(id: 1, title: '곽지해수욕장', extra: {'search_count': 100}),
  spotOf(id: 2, title: '논짓물', extra: {'area': '서귀포시', 'theme_tags': ['아이와'], 'search_count': 900}),
  spotOf(id: 3, title: '하도 해녀', extra: {'category': '물놀이 체험', 'theme_tags': ['해녀 체험']}),
];

void main() {
  group('SpotsController', () {
    test('한 번 받아 두고 조건이 바뀌면 서버를 다시 부르지 않고 거른다', () async {
      final api = FakeApi(spots: sample);
      final c = SpotsController(api: api);
      await c.load();
      expect(c.visible, hasLength(3));

      c.setCity('서귀포시');
      expect(c.visible.map((s) => s.id), [2]);
      c.toggleTheme('아이와');
      expect(c.visible.map((s) => s.id), [2]);
      c.toggleTheme('아이와'); // 다시 누르면 풀림
      expect(c.theme, isNull);
      c.setQuery('  없는곳 ');
      expect(c.visible, isEmpty);
      expect(api.spotCalls, 1);
    });

    test('홈에서 넘어올 때는 앞의 조건을 지우고 새 조건만 건다', () async {
      final c = SpotsController(api: FakeApi(spots: sample));
      await c.load();
      c.setCity('제주시');
      c.setQuery('곽지');
      c.showOnly(theme: '해녀 체험');
      expect((c.city, c.query, c.theme), (null, '', '해녀 체험'));
      expect(c.visible.map((s) => s.id), [3]);
    });

    test('카드 목록은 20곳씩, 더 보기로 20곳씩 더, 조건이 바뀌면 다시 20곳부터', () async {
      final many = [for (var i = 1; i <= 48; i++) spotOf(id: i, title: '명소$i')];
      final c = SpotsController(api: FakeApi(spots: many));
      await c.load();
      expect(c.shownSpots.length, 20);
      expect(c.hasMore, isTrue);
      c.showMore();
      expect(c.shownSpots.length, 40);
      c.showMore();
      expect(c.shownSpots.map((s) => s.id), [for (var i = 1; i <= 48; i++) i]);
      expect(c.hasMore, isFalse);
      c.showMore(); // 끝이면 그대로
      expect(c.shown, 48);
      expect(c.visible.length, 48); // 지도는 늘 전체
      c.setQuery('명소1');
      expect(c.shown, SpotsController.listStep);
      expect(c.hasMore, isFalse); // 명소1·10~19 = 11곳
    });

    test('많이 찾는 곳은 검색 건수 순', () async {
      final c = SpotsController(api: FakeApi(spots: sample));
      await c.load();
      expect(c.popular.map((s) => s.id), [2, 1, 3]);
    });

    test('서버가 꺼져 있으면 오류 문구를 담고 멈추지 않는다', () async {
      final c = SpotsController(api: FakeApi(failSpots: true));
      await c.load();
      expect(c.loading, isFalse);
      expect(c.error, contains('서버에 연결할 수 없어요'));
      expect(c.visible, isEmpty);
    });

    test('화면이 닫힌 뒤 응답이 와도 오류가 나지 않는다', () async {
      final c = SpotsController(api: FakeApi(spots: sample));
      final future = c.load();
      c.dispose();
      await future;
    });
  });

  group('SeaController', () {
    test('예보를 받으면 sea, 못 받으면 error', () async {
      final ok = SeaController(api: FakeApi());
      await ok.load();
      expect(ok.sea?.areas.single.area, '제주시 앞바다');

      final down = SeaController(api: FakeApi(failSea: true));
      await down.load();
      expect(down.sea, isNull);
      expect(down.error, isNotNull);
    });
  });

  group('가까운 순', () {
    test('위치를 받으면 가까운 순·거리, 기본 순서로 되돌리기, 못 받으면 locateFailed', () async {
      final spots = [
        spotOf(id: 1, title: '서귀포', extra: {'lat': 33.25, 'lng': 126.56}),
        spotOf(id: 2, title: '좌표 없음', extra: {'lat': null, 'lng': null}),
        spotOf(id: 3, title: '제주시', extra: {'lat': 33.51, 'lng': 126.52}),
      ];
      final c = SpotsController(api: FakeApi(spots: spots), locate: () async => (33.4996, 126.5312));
      await c.load();
      expect(c.visible.map((s) => s.id), [1, 2, 3]);
      await c.sortByNear();
      expect(c.visible.map((s) => s.id), [3, 1, 2]);
      expect(c.distanceTo(spots[0])!, closeTo(27.6, 1.5));
      expect(c.distanceTo(spots[1]), isNull);
      c.clearNear();
      expect(c.visible.map((s) => s.id), [1, 2, 3]);

      final noGps = SpotsController(api: FakeApi(spots: spots), locate: () async => null);
      await noGps.load();
      await noGps.sortByNear();
      expect((noGps.here, noGps.locateFailed, noGps.locating), (null, true, false));
    });

    test('거리 글자: 1km 안은 m, 그 밖은 km', () {
      expect(formatDistance(0.4321), '432m');
      expect(formatDistance(12.345), '12.3km');
    });
  });

  group('SpotDetailController', () {
    test('누른 카드 자료를 먼저 보여 주고 서버 값으로 바꾼다', () async {
      final fresh = spotOf(id: 1, title: '서버의 최신 이름');
      final c = SpotDetailController(api: FakeApi(spots: [fresh]), spotId: 1, initial: sample.first);
      expect(c.spot?.title, '곽지해수욕장');
      await c.load();
      expect(c.spot?.title, '서버의 최신 이름');
    });

    test('물에 들어가는 곳은 맞는 앞바다 물때를 받고, 예보가 꺼져 있으면 seaFailed', () async {
      final c = SpotDetailController(api: FakeApi(spots: [sample.first]), spotId: sample.first.id);
      await c.load();
      expect(c.sea?.area, '제주시 앞바다');
      expect(c.seaFailed, isFalse);

      final down = SpotDetailController(api: FakeApi(spots: [sample.first], failSea: true), spotId: sample.first.id);
      await down.load();
      expect((down.sea, down.seaFailed), (null, true));
    });

    test('404 는 notFound, 그 밖의 실패는 error', () async {
      final missing = SpotDetailController(api: FakeApi(missingIds: {9}), spotId: 9);
      await missing.load();
      expect((missing.notFound, missing.error), (true, null));

      final down = SpotDetailController(api: FakeApi(failSpots: true), spotId: 1);
      await down.load();
      expect(down.notFound, isFalse);
      expect(down.error, isNotNull);
    });
  });
}
