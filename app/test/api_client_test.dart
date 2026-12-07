import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';

import 'support.dart';

/// 가짜 서버: 받은 요청을 기록하고 [handler] 가 정한 응답을 돌려줍니다.
ApiClient clientWith(http.Response Function(http.Request request) handler, {List<Uri>? log}) => ApiClient(
      baseUrl: 'http://api',
      client: MockClient((request) async {
        log?.add(request.url);
        return handler(request);
      }),
    );

http.Response json(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

void main() {
  test('getSpots: 50곳씩 받아 Spot 목록으로 바꾸고, 끝(next_cursor null)이면 멈춘다', () async {
    final log = <Uri>[];
    final api = clientWith(
      (_) => json({'items': [spotJson(id: 1), spotJson(id: 2, title: '협재')], 'total': 2, 'size': 50, 'next_cursor': null}),
      log: log,
    );
    final spots = await api.getSpots();
    expect(spots.map((s) => s.title), ['곽지해수욕장', '협재']);
    expect(log.single.toString(), 'http://api/spots?size=50');
  });

  test('getSpots: next_cursor 를 따라 이어 받아 50곳 넘어도 빠지지 않는다', () async {
    final log = <Uri>[];
    final api = clientWith(
      (r) => r.url.queryParameters['cursor'] == '50'
          ? json({'items': [spotJson(id: 51)], 'total': 51, 'size': 50, 'next_cursor': null})
          : json({'items': [spotJson(id: 1), spotJson(id: 50)], 'total': 51, 'size': 50, 'next_cursor': 50}),
      log: log,
    );
    expect((await api.getSpots()).map((s) => s.id), [1, 50, 51]);
    expect(log.map((u) => u.toString()), ['http://api/spots?size=50', 'http://api/spots?size=50&cursor=50']);
  });

  test('getSpots: 서버가 같은 커서를 계속 줘도 20번에서 멈춘다', () async {
    final log = <Uri>[];
    final api = clientWith((_) => json({'items': [], 'total': 0, 'size': 50, 'next_cursor': 7}), log: log);
    await api.getSpots();
    expect(log.length, 20);
  });

  test('getSpot: 편의시설·검색 건수 칸까지 읽는다', () async {
    final api = clientWith((_) => json(spotJson(id: 7, extra: {'search_count': 121832, 'has_shower': true})));
    final spot = await api.getSpot(7);
    expect(spot.searchCount, 121832);
    expect(spot.hasShower, isTrue);
    expect(spot.hasToilet, isNull);
    expect(spot.officialBeach, isTrue);
  });

  test('getSeaToday: 앞바다의 날씨·바람·파도·물때를 읽는다', () async {
    final api = clientWith((_) => json(seaJson()));
    final sea = await api.getSeaToday();
    final area = sea.areas.single;
    expect(area.area, '제주시 앞바다');
    expect(area.windDirection, '북');
    expect(area.waveHeight, 0.6);
    expect(area.tides.map((t) => (t.type, t.isHigh)), [('만조', true), ('간조', false)]);
  });

  test('404 는 서버가 준 한국어 설명과 상태 코드를 담는다', () async {
    final api = clientWith((_) => json({'detail': '관광지를 찾을 수 없어요.'}, 404));
    await expectLater(
      api.getSpot(99),
      throwsA(isA<ApiException>()
          .having((e) => e.message, 'message', '관광지를 찾을 수 없어요.')
          .having((e) => e.isNotFound, 'isNotFound', isTrue)),
    );
  });

  test('503 에 설명이 없으면 기본 문구', () async {
    final api = clientWith((_) => http.Response('', 503));
    await expectLater(
      api.getSeaToday(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', 503)),
    );
  });

  test('서버에 닿지 못하면 앱이 죽지 않고 안내 문구를 담은 예외', () async {
    final api = ApiClient(baseUrl: 'http://api', client: MockClient((_) => throw http.ClientException('꺼짐')));
    await expectLater(
      api.getSpots(),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'statusCode', isNull)),
    );
  });
}
