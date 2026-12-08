import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/screens/spots_screen.dart';
import 'package:jeju_hanbakwi/widgets/card_scroller.dart';
import 'package:jeju_hanbakwi/widgets/theme_icons.dart';

import 'support.dart';

/// 좁은 폰 화면(하단 탭)으로 앱을 띄웁니다. 테스트에서는 사진·지도 타일을 받지 않으므로 대체 그림이 보입니다.
Future<void> pumpApp(WidgetTester tester, FakeApi api) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(JejuApp(api: api));
  await tester.pump();
  await tester.pump();
}

final sample = [
  spotOf(id: 1, title: '곽지해수욕장', extra: {'search_count': 121832}),
  spotOf(id: 2, title: '논짓물', extra: {'area': '서귀포시', 'theme_tags': ['아이와']}),
  spotOf(id: 3, title: '하도 해녀체험', extra: {
    'category': '물놀이 체험',
    'theme_tags': ['해녀 체험'],
    'official_beach': false,
  }),
];

/// 화면 본문의 세로 스크롤(가로로 넘기는 카드 줄·칩 줄은 빼고).
final mainScroll = find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first;

Finder inSpots(Finder finder) => find.descendant(of: find.byType(SpotsScreen), matching: finder);

void main() {
  testWidgets('홈: 인사·오늘의 제주 바다·많이 찾는 곳이 보인다', (tester) async {
    await pumpApp(tester, FakeApi(spots: sample));

    expect(find.text(Brand.greeting), findsOneWidget);
    expect(find.text('오늘의 제주 바다'), findsOneWidget);
    expect(find.text('제주시 앞바다'), findsOneWidget);
    expect(find.text('만조 04:00'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('많이 찾는 곳'), 300, scrollable: mainScroll);
    expect(find.text('많이 찾는 곳'), findsOneWidget);
    await tester.scrollUntilVisible(find.byType(CardScroller), 300, scrollable: mainScroll);
    expect(find.textContaining('12.2만', findRichText: true), findsWidgets);
  });

  testWidgets('홈: 카테고리 제목, 폰 폭에서는 다음 화살표로 줄을 넘긴다', (tester) async {
    await pumpApp(tester, FakeApi(spots: sample));
    await tester.pumpAndSettle();
    expect(find.text('카테고리'), findsOneWidget);
    expect(find.byTooltip('다음 카테고리 보기'), findsOneWidget);
    expect(find.byTooltip('앞 카테고리 보기'), findsNothing);
    await tester.tap(find.byTooltip('다음 카테고리 보기'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('앞 카테고리 보기'), findsOneWidget);
    // 화살표를 눌러도 아래 카테고리가 같이 눌려 명소 탭으로 넘어가면 안 됩니다
    expect(find.byType(SpotsScreen), findsNothing);
  });

  testWidgets('홈: 많이 찾는 곳은 화살표로 넘기고, 처음에는 앞 화살표가 없다', (tester) async {
    await pumpApp(tester, FakeApi(spots: sample));
    await tester.scrollUntilVisible(find.text('많이 찾는 곳'), 300, scrollable: mainScroll);
    await tester.scrollUntilVisible(find.byType(CardScroller), 300, scrollable: mainScroll);
    await tester.pumpAndSettle();

    expect(find.byTooltip('다음 카드 보기'), findsOneWidget);
    expect(find.byTooltip('앞 카드 보기'), findsNothing);

    await tester.tap(find.byTooltip('다음 카드 보기'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('앞 카드 보기'), findsOneWidget);
  });

  testWidgets('홈: 스노쿨링·해녀 체험은 직접 그린 아이콘, 나머지 테마는 Material 아이콘', (tester) async {
    await pumpApp(tester, FakeApi(spots: sample));
    final snorkel = find.byWidgetPredicate((w) => w is ThemeIcon && w.theme == '스노쿨링');
    final haenyeo = find.byWidgetPredicate((w) => w is ThemeIcon && w.theme == '해녀 체험');
    expect(snorkel, findsWidgets);
    expect(haenyeo, findsWidgets);
    expect(find.descendant(of: snorkel.first, matching: find.byType(CustomPaint)), findsOneWidget);
    expect(find.byIcon(Icons.anchor), findsNothing);
  });

  testWidgets('드라이브 테마는 직접 그린 자동차 아이콘(테마 줄 끝이라 따로 띄워 확인)', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ThemeIcon('드라이브', fallback: Icons.directions_car)));
    expect(find.descendant(of: find.byType(ThemeIcon), matching: find.byType(CustomPaint)), findsOneWidget);
    expect(find.byIcon(Icons.directions_car), findsNothing);
  });

  testWidgets('넓은 화면: 왼쪽 메뉴 위에 로고와 이름', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(JejuApp(api: FakeApi(spots: sample)));
    await tester.pump();
    expect(find.byType(BrandLogo), findsOneWidget);
    expect(find.text(Brand.name), findsWidgets);
  });

  testWidgets('홈: 바다 예보가 멈춰도 다른 칸은 보이고 공식 사이트로 안내한다', (tester) async {
    await pumpApp(tester, FakeApi(spots: sample, failSea: true));

    expect(find.textContaining('바다 예보를 불러오지 못했어요'), findsOneWidget);
    expect(find.text('기상청 해상예보'), findsOneWidget);
    expect(find.text(Brand.greeting), findsOneWidget);
  });

  testWidgets('홈: 테마를 누르면 명소 탭에서 그 테마만 보인다', (tester) async {
    await pumpApp(tester, FakeApi(spots: sample));

    await tester.tap(find.text('해녀 체험').first);
    await tester.pumpAndSettle();

    expect(inSpots(find.text('하도 해녀체험')), findsOneWidget);
    expect(inSpots(find.text('곽지해수욕장')), findsNothing);
  });

  testWidgets('명소: 맞는 곳이 없으면 안내와 "조건 지우기"', (tester) async {
    await pumpApp(tester, FakeApi(spots: sample));
    await tester.tap(find.text('명소'));
    await tester.pumpAndSettle();

    await tester.enterText(inSpots(find.byType(TextField)), '없는곳');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(find.text(Brand.emptyTitle), findsOneWidget);

    await tester.tap(find.text('조건 지우기'));
    await tester.pumpAndSettle();
    expect(inSpots(find.text('곽지해수욕장')), findsOneWidget);
  });

  testWidgets('명소: 서버가 꺼져 있으면 오류와 "다시 시도"', (tester) async {
    final api = FakeApi(spots: sample, failSpots: true);
    await pumpApp(tester, api);
    await tester.tap(find.text('명소'));
    await tester.pumpAndSettle();

    expect(inSpots(find.text(Brand.errorTitle)), findsOneWidget);
    api.failSpots = false;
    await tester.tap(inSpots(find.text('다시 시도')));
    await tester.pumpAndSettle();
    expect(inSpots(find.text('곽지해수욕장')), findsOneWidget);
  });

  testWidgets('상세: 편의시설(있음·확인 필요)과 추천 대상, 보기만 안내', (tester) async {
    await pumpApp(tester, FakeApi(spots: sample));
    await tester.tap(find.text('명소'));
    await tester.pumpAndSettle();
    // "가까운 순" 단추 줄이 생겨 카드가 화면 아래로 밀릴 수 있어, 보일 때까지 내린 뒤 누릅니다.
    await tester.ensureVisible(inSpots(find.text('하도 해녀체험')));
    await tester.pumpAndSettle();
    await tester.tap(inSpots(find.text('하도 해녀체험')));
    await tester.pumpAndSettle();

    expect(find.text('명소 정보'), findsOneWidget);
    // 전화 문의 단추는 없앴습니다(전화번호는 기본 정보 칸에 글로만 보여 줌)
    expect(find.text('전화로 문의하기'), findsNothing);
    expect(find.text('있음'), findsOneWidget); // 주차장만 있음
    expect(find.text('확인 필요'), findsNWidgets(3));
    await tester.scrollUntilVisible(find.text('해녀 문화를 직접 체험하고 싶은 사람'), 300, scrollable: mainScroll);
    expect(find.text('해녀 문화를 직접 체험하고 싶은 사람'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('※ ${Brand.lookOnlyNotice}'), 300, scrollable: mainScroll);
    expect(find.text('※ ${Brand.lookOnlyNotice}'), findsOneWidget);
  });

  testWidgets('안전: 물때·날씨 링크와 응급 연락처', (tester) async {
    await pumpApp(tester, FakeApi(spots: sample));
    await tester.tap(find.text('안전·준비물').last);
    await tester.pumpAndSettle();

    expect(find.text('준비물'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('122'), 300, scrollable: mainScroll);
    expect(find.text('119'), findsOneWidget);
    expect(find.text('122'), findsOneWidget);
  });
}
