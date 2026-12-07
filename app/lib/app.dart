import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'app_scope.dart';
import 'brand.dart';
import 'controllers/admin_access.dart';
import 'controllers/login_controller.dart';
import 'controllers/spots_controller.dart';
import 'screens/home_shell.dart';
import 'theme.dart';

/// 앱의 뿌리. api 를 밖에서 받으므로 테스트에서 가짜 서버를 넣을 수 있습니다.
class JejuApp extends StatefulWidget {
  const JejuApp({super.key, required this.api, this.login});
  final ApiClient api;

  /// 구글 로그인. 테스트처럼 넣지 않으면 "로그인 준비 중"(설정 없음) 상태로 둡니다.
  final LoginController? login;

  @override
  State<JejuApp> createState() => _JejuAppState();
}

class _JejuAppState extends State<JejuApp> {
  late final ShellController _shell = ShellController();
  // 명소 목록은 앱이 켜질 때 한 번 받아 홈과 명소 탭이 함께 씁니다.
  late final SpotsController _spots = SpotsController(api: widget.api)..load();
  late final LoginController _login = widget.login ?? LoginController.disabled();
  late final AdminAccess _adminAccess = AdminAccess(api: widget.api, login: _login);

  @override
  void dispose() {
    _adminAccess.dispose();
    if (widget.login == null) _login.dispose(); // 밖에서 받은 것은 만든 쪽이 정리합니다
    _spots.dispose();
    _shell.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      api: widget.api,
      spots: _spots,
      shell: _shell,
      login: _login,
      adminAccess: _adminAccess,
      child: MaterialApp(
        title: Brand.name,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const HomeShell(),
      ),
    );
  }
}
