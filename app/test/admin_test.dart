import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/admin_controller.dart';
import 'package:jeju_hanbakwi/controllers/login_controller.dart';
import 'package:jeju_hanbakwi/models/admin.dart';
import 'package:jeju_hanbakwi/screens/admin_screen.dart';
import 'package:jeju_hanbakwi/spot_form.dart';

import 'support.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status, headers: {'content-type': 'application/json'});

final sample = [spotOf(id: 1, title: '곽지해수욕장', extra: {'side': '서쪽', 'companions': ['친구와']}), spotOf(id: 2, title: '협재해수욕장', extra: {'side': '서쪽'})];

/// 로그인한 상태(설정 있음)의 로그인 컨트롤러. Supabase 는 부르지 않습니다.
LoginController loggedIn(String token, {String email = 'boss@example.com'}) =>
    LoginController(configured: true)..debugSetLogin(token: token, email: email);

/// 홈 본문의 세로 스크롤(가로로 넘기는 카드 줄은 빼고).
final homeScroll = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;

/// 홈 맨 아래 "관리자 로그인"을 누릅니다. 홈 가운데 지도가 손가락 끌기를 가져가서, 스크롤 위치를 직접 끝으로 옮깁니다.
Future<void> openAdminFromHome(WidgetTester tester) async {
  for (var i = 0; i < 10 && find.text(Brand.adminEntry).evaluate().isEmpty; i++) {
    final position = tester.state<ScrollableState>(homeScroll).position;
    position.jumpTo(position.maxScrollExtent);
    await tester.pump();
  }
  await tester.ensureVisible(find.text(Brand.adminEntry));
  await tester.tap(find.text(Brand.adminEntry));
}

void main() {
  group('SpotForm (폼 계산)', () {
    SpotForm filled() => SpotForm()
      ..title = '새 해변'
      ..category = '해변'
      ..area = '제주시'
      ..side = '서쪽';

    test('빈 칸은 서버가 "없음"으로 알아듣는 값, 좌표는 숫자', () {
      final body = (filled()..lat = '33.45'..lng = '126.3'..amenities = {'has_toilet'}).toBody();
      expect(body['lat'], 33.45);
      expect(body['has_toilet'], isTrue);
      expect(body['has_parking'], isNull);
      expect(body['water_type'], isNull);
      expect(body['image_url'], isNull);
    });

    test('지도에서 고른 점은 소수 4자리로 칸에 들어가고, 칸이 비면 점이 없다', () {
      final form = filled()..pick(33.450912, 126.304711);
      expect(form.lat, '33.4509');
      expect(form.lng, '126.3047');
      expect(form.point, (33.4509, 126.3047));
      expect((filled()..lat = '').point, isNull);
      expect((filled()..lat = 'abc'..lng = '126.3').point, isNull);
    });

    test('명소를 폼에 옮겼다 돌리면 보낼 칸이 없고, 바꾼 칸만 보낸다', () {
      final spot = sample.first;
      expect(SpotForm.fromSpot(spot).patchBody(spot), isEmpty);
      final form = SpotForm.fromSpot(spot)
        ..oneLiner = '새 한 줄'
        ..companions = ['친구와', '아이랑'];
      expect(form.patchBody(spot), {'one_liner': '새 한 줄', 'companions': ['친구와', '아이랑']});
    });

    test('입력 확인: 필수 칸 · 좌표 · 사진 주소', () {
      expect(filled().validate(), isNull);
      expect((filled()..title = ' ').validate(), contains('이름'));
      expect((filled()..side = '').validate(), contains('서쪽'));
      expect((filled()..lat = '33.4').validate(), contains('함께'));
      expect((filled()..lat = '37'..lng = '127').validate(), contains('위도'));
      expect((filled()..imageUrl = 'http://x.com/a.jpg').validate(), contains('사진 주소'));
      expect((filled()..imageUrl = '/photos/a.jpg').validate(), isNull);
    });

    test('꼬리표 넣고 빼기', () {
      expect(toggled(['a'], 'b'), ['a', 'b']);
      expect(toggled(['a', 'b'], 'a'), ['b']);
    });
  });

  group('ApiClient 관리자 주소', () {
    test('토큰을 Authorization 머리글로, 조건을 쿼리로 보낸다', () async {
      late http.Request seen;
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((r) async {
          seen = r;
          return jsonResponse({'items': [], 'total': 0, 'size': 20, 'next_cursor': null});
        }),
      );
      await api.getAdminSpots('tok', q: '협재', hidden: true, cursor: 20);
      expect(seen.headers['Authorization'], 'Bearer tok');
      expect(seen.url.queryParameters, {'q': '협재', 'hidden': 'true', 'cursor': '20', 'size': '20'});
    });

    test('수정은 PATCH, 403 은 서버 안내 글과 상태 번호를 담는다', () async {
      final methods = <String>[];
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((r) async {
          methods.add(r.method);
          return jsonResponse({'detail': '관리자만 쓸 수 있습니다.'}, 403);
        }),
      );
      await expectLater(
        api.updateAdminSpot('tok', 1, {'hidden': true}),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 403).having((e) => e.message, 'message', '관리자만 쓸 수 있습니다.')),
      );
      expect(methods, ['PATCH']);
    });

    test('422 의 목록 detail 은 첫 줄 msg 를 쓴다', () async {
      final api = ApiClient(
        baseUrl: 'http://api',
        client: MockClient((_) async => jsonResponse({'detail': [{'msg': 'String should have at least 1 character'}]}, 422)),
      );
      await expectLater(api.createAdminSpot('tok', {}), throwsA(isA<ApiException>().having((e) => e.message, 'm', 'String should have at least 1 character')));
    });
  });

  group('AdminController', () {
    test('관리자 아니면 forbidden, 관리자면 목록', () async {
      final api = FakeApi(spots: sample);
      final notAdmin = AdminController(api: api, token: 'user-token');
      await notAdmin.load();
      expect(notAdmin.status, AdminStatus.forbidden);

      final admin = AdminController(api: api, token: 'admin-token');
      await admin.load();
      expect(admin.status, AdminStatus.ready);
      expect(admin.list!.total, 2);
      expect(admin.meta, isNotNull);
    });

    test('찾기 · 숨기기 · 숨긴 곳 보기 · 다시 보이기', () async {
      final api = FakeApi(spots: sample);
      final admin = AdminController(api: api, token: 'admin-token');
      await admin.search(' 협재 ');
      expect(admin.list!.items.map((e) => e.spot.title), ['협재해수욕장']);

      await admin.setHidden(admin.list!.items.first, true);
      expect(admin.list!.items.first.hidden, isTrue); // 그 자리에서 숨김 표시로 바뀜

      await admin.search('');
      await admin.setFilter(HiddenFilter.hidden);
      expect(admin.list!.items.map((e) => e.spot.id), [2]);
      await admin.setHidden(admin.list!.items.first, false);
      expect(api.hiddenIds, isEmpty);
    });

    test('더 보기: 커서로 다음 쪽을 이어 붙이고, 끝이면 멈춘다', () async {
      final many = [for (var i = 1; i <= 45; i++) spotOf(id: i * 2, title: '명소$i')]; // id 가 이어지지 않아도
      final api = FakeApi(spots: many);
      final admin = AdminController(api: api, token: 'admin-token');
      await admin.load();
      expect(admin.list!.items.length, 20);
      expect(admin.list!.nextCursor, 40);
      await admin.loadMore();
      expect(admin.list!.items.length, 40);
      await admin.loadMore();
      final ids = admin.list!.items.map((e) => e.spot.id).toList();
      expect(ids, [for (var i = 1; i <= 45; i++) i * 2]); // 겹침·빠짐 없음
      expect(admin.list!.hasMore, isFalse);
      await admin.loadMore(); // 끝이면 아무 일 없음
      expect(admin.list!.items.length, 45);
    });

    test('append: 뒤에 붙이고 다음 커서는 새 쪽 값, 방금 추가한 곳은 두 번 나오지 않는다', () {
      AdminSpot row(int id) => AdminSpot(spot: spotOf(id: id, title: '$id'), hidden: false);
      final page = AdminSpotPage(items: [row(99), row(1), row(2)], total: 5, size: 2, nextCursor: 2);
      final merged = page.append(AdminSpotPage(items: [row(3), row(99)], total: 5, size: 2));
      expect(merged.items.map((e) => e.spot.id), [99, 1, 2, 3]);
      expect(merged.nextCursor, isNull);
    });

    test('저장: 입력이 틀리면 안내, 바뀐 것이 없으면 안내, 수정은 바뀐 칸만', () async {
      final api = FakeApi(spots: sample);
      final admin = AdminController(api: api, token: 'admin-token');
      await admin.load();
      expect(await admin.save(null, SpotForm()), '이름을 적어 주세요.');
      expect(await admin.save(sample.first, SpotForm.fromSpot(sample.first)), '바뀐 내용이 없어요.');
      expect(await admin.save(sample.first, SpotForm.fromSpot(sample.first)..title = '곽지'), isNull);
      expect(api.adminBodies.last, {'title': '곽지'});
      expect(admin.list!.items.first.spot.title, '곽지');
    });
  });

  group('화면', () {
    Future<void> pump(WidgetTester tester, Widget child) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(child);
      await tester.pump();
      await tester.pump();
    }

    testWidgets('로그인 설정이 없으면 "관리자" 탭이 없고, 홈 아래 입구로 들어가면 준비 중 안내', (tester) async {
      await pump(tester, JejuApp(api: FakeApi(spots: sample)));
      expect(find.text(Brand.adminMenu), findsNothing);
      await openAdminFromHome(tester);
      await tester.pumpAndSettle();
      expect(find.text(Brand.loginNotReady), findsOneWidget);
    });

    testWidgets('관리자 아닌 계정: 탭 없음, 관리자 화면은 막힘 안내', (tester) async {
      final login = loggedIn('user-token', email: 'user@example.com');
      addTearDown(login.dispose);
      await pump(tester, JejuApp(api: FakeApi(spots: sample), login: login));
      expect(find.text(Brand.adminMenu), findsNothing);
      await openAdminFromHome(tester);
      await tester.pumpAndSettle();
      expect(find.text(Brand.adminForbidden), findsOneWidget);
    });

    testWidgets('관리자: "관리자" 탭이 생기고, 목록에서 숨기기를 누르면 숨김 표시', (tester) async {
      final login = loggedIn('admin-token');
      addTearDown(login.dispose);
      final api = FakeApi(spots: sample);
      await pump(tester, JejuApp(api: api, login: login));
      expect(find.text(Brand.adminMenu), findsOneWidget);
      await tester.tap(find.text(Brand.adminMenu));
      await tester.pumpAndSettle();
      final screen = find.byType(AdminScreen);
      expect(find.descendant(of: screen, matching: find.text('곽지해수욕장')), findsOneWidget);
      expect(find.descendant(of: screen, matching: find.text('전체 2곳')), findsOneWidget);

      await tester.tap(find.descendant(of: screen, matching: find.text('숨기기')).first);
      await tester.pumpAndSettle();
      expect(api.hiddenIds, {1});
      expect(find.descendant(of: screen, matching: find.text('숨김')), findsOneWidget);
      expect(find.descendant(of: screen, matching: find.text('다시 보이기')), findsOneWidget);
    });

    testWidgets('로그인 전: 동의해야 로그인 버튼이 눌린다', (tester) async {
      final login = LoginController(configured: true);
      addTearDown(login.dispose);
      await pump(tester, JejuApp(api: FakeApi(spots: sample), login: login));
      await openAdminFromHome(tester);
      await tester.pumpAndSettle();
      FilledButton button() => tester.widget<FilledButton>(find.ancestor(of: find.text(Brand.loginButton), matching: find.byWidgetPredicate((w) => w is FilledButton)));
      expect(button().onPressed, isNull);
      await tester.tap(find.text(Brand.consentLabel));
      await tester.pump();
      expect(button().onPressed, isNotNull);
    });
  });
}
