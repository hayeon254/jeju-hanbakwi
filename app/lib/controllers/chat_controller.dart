import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/ai_key.dart';
import '../models/chat.dart';
import '../storage/key_store.dart';
import 'safe_notifier.dart';

/// 윤슬 도우미 대화 상태: 쌓인 대화, 기다리는 중인지, 오류, 내 Gemini 키. (웹 hooks/useChat.ts · useAiKey.ts 와 같은 흐름)
/// 화면은 이 컨트롤러만 쓰고 서버나 저장소를 직접 부르지 않습니다.
class ChatController extends ChangeNotifier with SafeNotifier {
  ChatController({required this.api, KeyStore? keys}) : keys = keys ?? SecureKeyStore() {
    _loadKey();
  }

  final ApiClient api;
  final KeyStore keys;

  final List<ChatTurn> turns = [];
  bool loading = false;
  String? error;
  String? _key; // 폰에 저장한 내 Gemini 키. 화면에는 [maskedKey] 만 보여 줍니다.

  bool get hasKey => _key != null;
  String? get maskedKey => _key == null ? null : maskKey(_key!);

  Future<void> _loadKey() async {
    final saved = await keys.read();
    if (isDisposed) return;
    _key = (saved != null && isKeyShape(saved)) ? saved : null;
    notifyListeners();
  }

  /// 입력 칸의 키를 저장합니다. 성공하면 null, 아니면 까닭.
  Future<String?> saveKey(String raw) async {
    final cleaned = cleanKey(raw);
    if (cleaned.key == null) return cleaned.error;
    if (!await keys.write(cleaned.key!)) return '이 폰에 저장하지 못했어요.';
    if (isDisposed) return null;
    _key = cleaned.key;
    notifyListeners();
    return null;
  }

  Future<void> clearKey() async {
    await keys.delete();
    if (isDisposed) return;
    _key = null;
    notifyListeners();
  }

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
      final key = _key;
      final reply = await api.postChat(toServerMessages(turns), userKey: key);
      if (isDisposed) return;
      turns.add(reply.toTurn(sentKey: key != null));
    } on ApiException catch (e) {
      if (isDisposed) return;
      // 질문은 화면에 남겨 두고 오류만 보여 줍니다. "다시 보내기"로 같은 질문을 또 보낼 수 있습니다.
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }
}
