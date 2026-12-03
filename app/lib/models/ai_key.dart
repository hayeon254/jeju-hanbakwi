// 사용자가 윤슬 도우미에 넣는 "내 Gemini 키"의 모양 검사와 가려 보이기. (웹 lib/aiKey.ts 와 같은 규칙)
// 키는 폰에만 보관하고(storage/key_store.dart), 질문할 때 X-Gemini-Key 머리글로 서버에 보냅니다.
// 서버는 그 질문에만 쓰고 저장하지 않습니다(docs/api.md).

/// 서버가 받는 모양과 같습니다: 영문 · 숫자 · _ · - · . 20~200자. 맞는 키인지는 Gemini 가 판단합니다.
bool isKeyShape(String key) => RegExp(r'^[A-Za-z0-9_.\-]{20,200}$').hasMatch(key);

/// 화면에는 앞 4자와 뒤 4자만. 키 전체를 화면에 다시 그리지 않습니다.
String maskKey(String key) => key.length >= 12 ? '${key.substring(0, 4)}…${key.substring(key.length - 4)}' : '…';

/// 입력 칸 글 → 저장할 키. 틀리면 null 과 까닭.
({String? key, String? error}) cleanKey(String raw) {
  final key = raw.trim();
  if (key.isEmpty) return (key: null, error: '키를 넣어 주세요.');
  if (!isKeyShape(key)) return (key: null, error: '키 모양이 맞지 않아요. 공백 없이 통째로 붙여 넣었는지 확인해 주세요.');
  return (key: key, error: null);
}
