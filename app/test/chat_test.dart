import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/app.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/chat_controller.dart';
import 'package:jeju_hanbakwi/models/chat.dart';

import 'support.dart';

final drive = spotOf(id: 157, title: '신창풍차해안도로', extra: {
  'category': '해안 드라이브',
  'companions': ['연인과', '친구와'],
  'purposes': ['드라이브', '산책'],
  'side': '서쪽',
});

void main() {
  group('대화 규칙(순수 함수)', () {
    test('cleanQuestion: 빈 글은 보내지 않고, 500자보다 길면 자른다', () {
      expect(cleanQuestion('  함덕 어때?  '), '함덕 어때?');
      expect(cleanQuestion('   '), isNull);
      expect(cleanQuestion('가' * 510)!.length, maxChatText);
    });

    test('toServerMessages: 최근 20개, 사람 질문으로 시작, role·text 만', () {
      final turns = [
        for (var i = 0; i < 25; i++) ChatTurn(role: i.isEven ? 'user' : 'model', text: '말 $i', conditions: const ['연인과']),
      ];
      final sent = toServerMessages(turns);
      expect(sent.length, lessThanOrEqualTo(maxChatMessages));
      expect(sent.first, {'role': 'user', 'text': '말 6'});
      expect(sent.last, {'role': 'user', 'text': '말 24'});
    });

    test('ChatReply.fromJson: 조건·추천 명소(꼬리표 포함)를 읽고, 조건 칸이 없어도 빈 목록', () {
      final reply = ChatReply.fromJson({
        'mode': 'ai',
        'reply': '추천해요',
        'conditions': ['연인과'],
        'spots': [spotJson(id: 157, extra: {'companions': ['연인과'], 'side': '서쪽'})],
      });
      expect(reply.conditions, ['연인과']);
      expect(reply.spots.single.side, '서쪽');
      expect(ChatReply.fromJson({'mode': 'rule', 'reply': '네', 'spots': []}).conditions, isEmpty);
    });
  });

  test('postChat: POST /chat 본문에 대화를 담아 보낸다', () async {
    late http.Request sent;
    final api = ApiClient(
      baseUrl: 'http://api',
      client: MockClient((request) async {
        sent = request;
        final body = {'mode': 'rule', 'reply': '네', 'conditions': <String>[], 'spots': <Object>[]};
        return http.Response.bytes(utf8.encode(jsonEncode(body)), 200);
      }),
    );
    final reply = await api.postChat([
      {'role': 'user', 'text': '남자친구랑 서쪽 드라이브'},
    ]);
    expect(reply.reply, '네');
    expect(sent.method, 'POST');
    expect(sent.url.toString(), 'http://api/chat');
    expect(jsonDecode(utf8.decode(sent.bodyBytes)), {
      'messages': [
        {'role': 'user', 'text': '남자친구랑 서쪽 드라이브'},
      ],
    });
  });

  group('ChatController', () {
    test('질문 → 답이 쌓이고, 빈 글은 무시한다', () async {
      final api = FakeApi(spots: [drive]);
      final c = ChatController(api: api);
      await c.send('   ');
      expect(c.turns, isEmpty);
      await c.send('남자친구랑 서쪽 드라이브');
      expect(c.turns.map((t) => t.role), ['user', 'model']);
      expect(c.turns.last.conditions, ['연인과', '드라이브', '서쪽']);
      expect(c.turns.last.spots.single.title, '신창풍차해안도로');
    });

    test('서버가 꺼져 있으면 질문은 남기고 오류를 보여 주며, 다시 보내기로 이어진다', () async {
      final api = FakeApi(spots: [drive])..failChat = true;
      final c = ChatController(api: api);
      await c.send('안녕');
      expect(c.error, isNotNull);
      expect(c.turns.single.isUser, isTrue);

      api.failChat = false;
      await c.retry();
      expect(c.error, isNull);
      expect(c.turns, hasLength(2));
      expect(api.chatCalls, hasLength(2)); // 같은 질문을 한 번 더 보냄
    });
  });

  testWidgets('화면: 윤슬 도우미 탭 → 예시 질문 → 알아들은 조건·추천 카드', (tester) async {
    tester.view.physicalSize = const Size(400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(JejuApp(api: FakeApi(spots: [drive])));
    await tester.pump();

    await tester.tap(find.text(Brand.chatName).last);
    await tester.pumpAndSettle();
    expect(find.text(Brand.chatIntro), findsOneWidget);

    await tester.tap(find.text(Brand.chatSuggestions.first));
    await tester.pumpAndSettle();
    expect(find.text('알아들은 조건'), findsOneWidget);
    expect(find.text('#연인과'), findsOneWidget);
    expect(find.text('신창풍차해안도로'), findsWidgets);
    expect(find.text('#연인과 #친구와 #드라이브'), findsWidgets); // 추천 카드의 꼬리표
  });
}
