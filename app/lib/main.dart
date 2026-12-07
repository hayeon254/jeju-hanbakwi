import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'api/api_client.dart';
import 'app.dart';
import 'controllers/login_controller.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 한글 글꼴을 먼저 다 불러온 뒤 화면을 그립니다.
  // 글꼴이 늦게 오면 첫 화면의 칩·버튼 너비가 잘못 계산되어 글자가 잘립니다(웹 실행에서 발생).
  await _loadFonts();

  // 구글 로그인 준비(설정 값이 없으면 아무것도 하지 않음). 관리자 화면에서만 씁니다.
  final login = await createLoginController();

  runApp(JejuApp(api: ApiClient(), login: login));
}

Future<void> _loadFonts() async {
  // 웹과 같은 글꼴: 본문 고운돋움, 제목 고운바탕
  final body = FontLoader(AppFonts.body)..addFont(rootBundle.load('assets/fonts/GowunDodum-Regular.ttf'));
  final title = FontLoader(AppFonts.title)
    ..addFont(rootBundle.load('assets/fonts/GowunBatang-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/GowunBatang-Bold.ttf'));
  await Future.wait([body.load(), title.load()]);
}
