import 'package:flutter_test/flutter_test.dart';
import 'package:jeju_hanbakwi/brand.dart';
import 'package:jeju_hanbakwi/controllers/chat_controller.dart';
import 'package:jeju_hanbakwi/models/ai_key.dart';
import 'package:jeju_hanbakwi/models/chat.dart';
import 'package:jeju_hanbakwi/storage/key_store.dart';

import 'support.dart';

const good = 'AIzaUserKey_1234567890-abcdefghij';

void main() {
  group('키 모양·가리기(웹 aiKey.ts 와 같은 규칙)', () {
    test('isKeyShape: 영문·숫자·_·-·. 20~200자만', () {
      expect(isKeyShape(good), isTrue);
      expect(isKeyShape('AQ.fake-key-for-tests_0000000000.abcdef'), isTrue);
      expect(isKeyShape('short'), isFalse);
      expect(isKeyShape('has space in the key 1234567890'), isFalse);
      expect(isKeyShape('한글이들어간키1234567890abcdefgh'), isFalse);
    });

    test('maskKey: 앞 4자·뒤 4자만', () {
      expect(maskKey(good), 'AIza…ghij');
      expect(maskKey('abcd1234'), '…');
    });

    test('cleanKey: 앞뒤 공백을 떼고, 빈 글·틀린 모양은 까닭을 돌려준다', () {
      expect(cleanKey('  $good ').key, good);
      expect(cleanKey('   ').error, isNotNull);
      expect(cleanKey('짧은키').error, isNotNull);
    });
  });

  group('서버 usage 읽기', () {
    test('로그인 없이 AI 를 못 썼으면 앱은 로그인 대신 키 안내를 보여 준다', () {
      final reply = ChatReply.fromJson({
        'mode': 'rule',
        'reply': '네',
        'spots': [],
        'usage': {'logged_in': false, 'key_source': 'none', 'free_total': 3, 'free_left': null, 'notice': '로그인하면 AI 답변을 3번 무료로 써 볼 수 있어요.'},
      });
      expect(reply.toTurn().notice, Brand.chatKeyPitch);
    });

    test('키를 쓸 수 없으면 서버 안내를 그대로, usage 가 없으면(옛 서버) 안내 없음', () {
      final bad = ChatReply.fromJson({
        'mode': 'rule',
        'reply': '네',
        'spots': [],
        'usage': {'logged_in': false, 'key_source': 'none', 'notice': '넣은 Gemini 키로 AI 를 부르지 못했어요.'},
      });
      expect(bad.toTurn(sentKey: true).notice, '넣은 Gemini 키로 AI 를 부르지 못했어요.'); // 키를 보냈으면 키 오류 안내 그대로
      expect(appNotice(const ChatUsage(loggedIn: false, keySource: 'user'), sentKey: true), isNull);
      expect(ChatReply.fromJson({'mode': 'rule', 'reply': '네', 'spots': []}).toTurn().notice, isNull);
    });
  });

  group('ChatController 의 내 키', () {
    test('저장한 키를 불러와 질문할 때 보내고, 지우면 보내지 않는다', () async {
      final api = FakeApi(spots: [spotOf(id: 1, title: '판포포구')]);
      final store = MemoryKeyStore(good);
      final c = ChatController(api: api, keys: store);
      await Future<void>.delayed(Duration.zero); // 저장소 읽기를 기다림
      expect(c.hasKey, isTrue);
      expect(c.maskedKey, 'AIza…ghij');

      await c.send('안녕');
      expect(api.chatKeys.last, good);

      await c.clearKey();
      await c.send('또 안녕');
      expect(api.chatKeys.last, isNull);
      expect(store.value, isNull);
    });

    test('틀린 모양의 키는 저장하지 않고 까닭을 돌려준다', () async {
      final store = MemoryKeyStore();
      final c = ChatController(api: FakeApi(spots: const []), keys: store);
      expect(await c.saveKey('짧음'), isNotNull);
      expect(store.value, isNull);
      expect(await c.saveKey(' $good '), isNull);
      expect(store.value, good);
      expect(c.hasKey, isTrue);
    });
  });
}
