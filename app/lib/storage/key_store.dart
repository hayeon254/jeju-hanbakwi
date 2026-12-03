import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// "내 Gemini 키"를 보관하는 곳. 컨트롤러는 이 모양만 알고, 테스트에서는 [MemoryKeyStore] 로 바꿔 끼웁니다.
abstract class KeyStore {
  Future<String?> read();
  Future<bool> write(String key);
  Future<void> delete();
}

/// 폰의 안전한 저장소(안드로이드 Keystore)에 암호화해 둡니다.
/// 저장소를 쓸 수 없는 환경(테스트·일부 웹)에서도 앱이 죽지 않게 오류는 삼키고 "없음"으로 봅니다.
class SecureKeyStore implements KeyStore {
  static const _name = 'jeju-hanbakwi:ai-key';
  final _storage = const FlutterSecureStorage();

  @override
  Future<String?> read() async {
    try {
      return await _storage.read(key: _name);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<bool> write(String key) async {
    try {
      await _storage.write(key: _name, value: key);
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> delete() async {
    try {
      await _storage.delete(key: _name);
    } catch (_) {
      // 쓸 수 없는 저장소면 지울 것도 없습니다.
    }
  }
}

/// 테스트용: 메모리에만 둡니다.
class MemoryKeyStore implements KeyStore {
  MemoryKeyStore([this.value]);
  String? value;

  @override
  Future<String?> read() async => value;

  @override
  Future<bool> write(String key) async {
    value = key;
    return true;
  }

  @override
  Future<void> delete() async => value = null;
}
