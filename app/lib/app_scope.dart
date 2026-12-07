import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'controllers/admin_access.dart';
import 'controllers/login_controller.dart';
import 'controllers/spots_controller.dart';

/// 탭 이동을 맡는 작은 컨트롤러. 0 = 홈, 1 = 명소, 2 = 안전, 3 = 윤슬 도우미, 4 = 관리자(관리자에게만)
class ShellController extends ChangeNotifier {
  int tab = 0;

  void goTab(int index) {
    tab = index;
    notifyListeners();
  }
}

/// 화면 어디서든 api · 명소 목록 · 탭 컨트롤러 · 로그인을 꺼내 쓰게 해 주는 통로.
/// (provider 같은 패키지 없이 Flutter 기본 InheritedWidget 만 씁니다.)
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.api,
    required this.spots,
    required this.shell,
    required this.login,
    required this.adminAccess,
    required super.child,
  });

  final ApiClient api;
  final SpotsController spots;
  final ShellController shell;
  final LoginController login; // 구글 로그인(관리자 화면에만 씀)
  final AdminAccess adminAccess; // "관리자" 탭을 보여 줄지

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 가 위젯 트리에 없어요.');
    return scope!;
  }

  /// 홈의 테마 칩·검색바에서 명소 탭으로 조건을 들고 넘어갑니다.
  void openSpots({String? theme, String query = ''}) {
    spots.showOnly(theme: theme, query: query);
    shell.goTab(1);
  }

  // 안에 든 객체들은 바뀌지 않으므로 다시 그릴 필요가 없습니다.
  @override
  bool updateShouldNotify(AppScope oldWidget) => false;
}
