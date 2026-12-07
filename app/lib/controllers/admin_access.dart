import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import 'login_controller.dart';
import 'safe_notifier.dart';

/// "관리자" 탭을 보여 줄지 정합니다. 로그인할 때마다 서버에 관리자 목록을 1개만 물어 200 이면 관리자로 봅니다.
/// 탭을 숨기는 것은 편의일 뿐이고, 실제로 막는 일은 서버가 합니다(401·403).
class AdminAccess extends ChangeNotifier with SafeNotifier {
  AdminAccess({required this.api, required this.login}) {
    login.addListener(_check);
    _check();
  }

  final ApiClient api;
  final LoginController login;
  String? _adminToken; // 관리자로 확인된 토큰

  /// 로그아웃하면(토큰이 바뀌거나 없어지면) 바로 false 가 됩니다.
  bool get isAdmin => login.token != null && _adminToken == login.token;

  Future<void> _check() async {
    final token = login.token;
    notifyListeners(); // 토큰이 바뀐 것만으로도 isAdmin 이 바뀔 수 있습니다
    if (token == null || token == _adminToken) return;
    try {
      await api.getAdminSpots(token, size: 1);
      if (isDisposed || token != login.token) return;
      _adminToken = token;
    } on ApiException catch (_) {
      if (isDisposed) return;
      _adminToken = null;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    login.removeListener(_check);
    super.dispose();
  }
}
