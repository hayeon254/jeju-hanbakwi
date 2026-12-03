import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/chat.dart';
import 'safe_notifier.dart';

/// 윤슬 도우미 대화 상태: 쌓인 대화, 기다리는 중인지, 오류. (웹 hooks/useChat.ts 와 같은 흐름)
/// 화면은 이 컨트롤러만 쓰고 서버를 직접 부르지 않습니다.
class ChatController extends ChangeNotifier with SafeNotifier {
  ChatController({required this.api});

  final ApiClient api;

  final List<ChatTurn> turns = [];
  bool loading = false;
  String? error;

  /// 새 질문 보내기. 빈 글이거나 답을 기다리는 중이면 무시합니다.
  Future<void> send(String text) async {
    final question = cleanQuestion(text);
    if (question == null || loading) return;
    turns.add(ChatTurn(role: 'user', text: question));
    await _ask();
  }

  /// 오류가 난 마지막 질문을 다시 보내기
  Future<void> retry() async {
    if (loading || turns.isEmpty || !turns.last.isUser) return;
    await _ask();
  }

  Future<void> _ask() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final reply = await api.postChat(toServerMessages(turns));
      if (isDisposed) return;
      turns.add(reply.toTurn());
    } on ApiException catch (e) {
      if (isDisposed) return;
      // 질문은 화면에 남겨 두고 오류만 보여 줍니다. "다시 보내기"로 같은 질문을 또 보낼 수 있습니다.
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }
}
