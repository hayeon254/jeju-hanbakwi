import 'spot.dart';

/// 대화 한 줄. role 은 'user'(사람) · 'model'(챗봇). 챗봇 답에는 추천 명소·답한 방식·알아들은 조건이 붙습니다.
class ChatTurn {
  const ChatTurn({required this.role, required this.text, this.spots = const [], this.mode, this.conditions = const []});

  final String role;
  final String text;
  final List<Spot> spots;
  final String? mode; // 'ai' · 'rule'
  final List<String> conditions;

  bool get isUser => role == 'user';

  /// 서버에 보낼 모양(docs/api.md POST /chat). 화면용 칸은 빼고 role·text 만.
  Map<String, String> toServer() => {'role': role, 'text': text};
}

/// POST /chat 응답
class ChatReply {
  const ChatReply({required this.mode, required this.reply, this.conditions = const [], this.spots = const []});

  final String mode;
  final String reply;
  final List<String> conditions;
  final List<Spot> spots;

  factory ChatReply.fromJson(Map<String, dynamic> json) => ChatReply(
        mode: (json['mode'] ?? 'rule') as String,
        reply: (json['reply'] ?? '') as String,
        conditions: ((json['conditions'] ?? const []) as List).cast<String>(),
        spots: ((json['spots'] ?? const []) as List).map((e) => Spot.fromJson(e as Map<String, dynamic>)).toList(),
      );

  ChatTurn toTurn() => ChatTurn(role: 'model', text: reply, spots: spots, mode: mode, conditions: conditions);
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
