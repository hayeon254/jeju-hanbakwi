import '../brand.dart';
import 'spot.dart';

/// 대화 한 줄. role 은 'user'(사람) · 'model'(챗봇). 챗봇 답에는 추천 명소·답한 방식·알아들은 조건·안내가 붙습니다.
class ChatTurn {
  const ChatTurn({required this.role, required this.text, this.spots = const [], this.mode, this.conditions = const [], this.notice});

  final String role;
  final String text;
  final List<Spot> spots;
  final String? mode; // 'ai' · 'rule'
  final List<String> conditions;
  final String? notice; // 답 아래 안내(키를 넣어 주세요 · 넣은 키를 쓸 수 없어요 등)

  bool get isUser => role == 'user';

  /// 서버에 보낼 모양(docs/api.md POST /chat). 화면용 칸은 빼고 role·text 만.
  Map<String, String> toServer() => {'role': role, 'text': text};
}

/// 이번 답에 쓴 키와 남은 무료 횟수 (docs/api.md POST /chat 의 usage)
class ChatUsage {
  const ChatUsage({required this.loggedIn, required this.keySource, this.freeTotal = 3, this.freeLeft, this.notice});

  final bool loggedIn;
  final String keySource; // 'server' · 'user' · 'none'
  final int freeTotal;
  final int? freeLeft;
  final String? notice;

  factory ChatUsage.fromJson(Map<String, dynamic> json) => ChatUsage(
        loggedIn: (json['logged_in'] ?? false) as bool,
        keySource: (json['key_source'] ?? 'none') as String,
        freeTotal: (json['free_total'] ?? 3) as int,
        freeLeft: json['free_left'] as int?,
        notice: json['notice'] as String?,
      );
}

/// 답 아래에 보여 줄 안내. 앱에는 로그인이 없어서, 키를 안 보냈을 때는 서버의 "로그인하면 3번 무료" 대신 키 안내를 보여 줍니다.
/// 키를 보냈는데 AI 를 못 썼으면(키가 틀림) 서버 안내("넣은 키를 쓸 수 없어요")를 그대로 보여 줍니다.
String? appNotice(ChatUsage? usage, {required bool sentKey}) {
  if (usage == null) return null;
  if (!sentKey && !usage.loggedIn && usage.keySource == 'none') return Brand.chatKeyPitch;
  return usage.notice;
}

/// POST /chat 응답
class ChatReply {
  const ChatReply({required this.mode, required this.reply, this.conditions = const [], this.spots = const [], this.usage});

  final String mode;
  final String reply;
  final List<String> conditions;
  final List<Spot> spots;
  final ChatUsage? usage; // 이용 규칙이 생기기 전 서버는 주지 않습니다

  factory ChatReply.fromJson(Map<String, dynamic> json) => ChatReply(
        mode: (json['mode'] ?? 'rule') as String,
        reply: (json['reply'] ?? '') as String,
        conditions: ((json['conditions'] ?? const []) as List).cast<String>(),
        spots: ((json['spots'] ?? const []) as List).map((e) => Spot.fromJson(e as Map<String, dynamic>)).toList(),
        usage: json['usage'] is Map ? ChatUsage.fromJson(json['usage'] as Map<String, dynamic>) : null,
      );

  ChatTurn toTurn({bool sentKey = false}) =>
      ChatTurn(role: 'model', text: reply, spots: spots, mode: mode, conditions: conditions, notice: appNotice(usage, sentKey: sentKey));
}

/// 서버(docs/api.md)가 받는 한도: 글 500자, 대화 20개
const maxChatText = 500;
const maxChatMessages = 20;

/// 입력 칸 글 → 보낼 질문. 빈 글이면 null(보내지 않음), 너무 길면 자릅니다. (웹 lib/chat.ts 와 같은 규칙)
String? cleanQuestion(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty) return null;
  return trimmed.length > maxChatText ? trimmed.substring(0, maxChatText) : trimmed;
}

/// 화면의 대화 → 서버에 보낼 대화. 최근 20개만, 맨 앞이 챗봇 말이면 빼서 늘 사람 질문으로 시작합니다.
List<Map<String, String>> toServerMessages(List<ChatTurn> turns) {
  var recent = turns.length > maxChatMessages ? turns.sublist(turns.length - maxChatMessages) : turns;
  while (recent.isNotEmpty && !recent.first.isUser) {
    recent = recent.sublist(1);
  }
  return recent.map((t) => t.toServer()).toList();
}
