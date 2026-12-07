import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import 'safe_notifier.dart';

/// 앱(안드로이드)이 구글 로그인 뒤 돌아올 딥링크 주소.
/// AndroidManifest.xml 의 intent-filter, Supabase 의 Redirect URLs 와 글자까지 같아야 합니다.
const String appLoginCallback = 'com.goldmagnet.jejuhanbakwi://login-callback';

/// 로그인 뒤 돌아올 주소. 웹(크롬)은 지금 열린 주소의 origin, 앱은 딥링크.
String loginRedirectUrl({required bool isWeb, required Uri base}) => isWeb ? base.origin : appLoginCallback;

/// 구글 로그인 상태(토큰·이메일). Supabase 는 "로그인"에만 씁니다. 데이터는 늘 우리 서버(api)를 거칩니다.
/// 설정 값(SUPABASE_URL·SUPABASE_ANON_KEY)이 없으면 [configured] 가 false 이고 Supabase 를 건드리지 않습니다.
class LoginController extends ChangeNotifier with SafeNotifier {
  LoginController({required this.configured});

  /// 설정 값이 없을 때(테스트 등).
  LoginController.disabled() : configured = false;

  final bool configured;
  String? _token;
  String? _email;
  StreamSubscription<AuthState>? _subscription;

  bool get loggedIn => _token != null;

  /// 서버 요청의 `Authorization: Bearer` 에 넣을 토큰.
  String? get token => _token;
  String? get email => _email;

  void _apply(Session? session) {
    _token = session?.accessToken;
    _email = session?.user.email;
    notifyListeners();
  }

  /// Supabase.initialize 가 끝난 뒤에 부릅니다.
  void start() {
    if (!configured) return;
    final auth = Supabase.instance.client.auth;
    _apply(auth.currentSession);
    // 로그인·로그아웃·토큰 갱신 때마다 세션이 바뀝니다. 딥링크로 돌아온 직후의 로그인도 여기로 옵니다.
    _subscription = auth.onAuthStateChange.listen(
      (data) => _apply(data.session),
      // 오프라인이면 토큰 갱신 실패가 이 스트림으로 옵니다. 다음 갱신 때 다시 시도되므로 넘깁니다.
      onError: (_) {},
    );
  }

  /// 구글 로그인 창(브라우저)을 엽니다. 끝나면 딥링크로 앱에 돌아옵니다.
  Future<void> signIn() async {
    if (!configured) return;
    await Supabase.instance.client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: loginRedirectUrl(isWeb: kIsWeb, base: Uri.base),
    );
  }

  Future<void> signOut() async {
    if (!configured) {
      _apply(null);
      return;
    }
    try {
      await Supabase.instance.client.auth.signOut();
    } catch (_) {
      // 서버에 닿지 못해도 이 기기의 로그인 정보는 지웁니다(눌렀는데 그대로인 일이 없게).
      await Supabase.instance.client.auth.signOut(scope: SignOutScope.local);
    }
  }

  /// 테스트에서 로그인한 상태를 흉내 냅니다.
  @visibleForTesting
  void debugSetLogin({required String token, required String email}) {
    _token = token;
    _email = email;
    notifyListeners();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// main.dart 에서 한 번 부르는 준비 함수.
Future<LoginController> createLoginController() async {
  if (Config.hasSupabase) {
    await Supabase.initialize(url: Config.supabaseUrl, publishableKey: Config.supabaseAnonKey);
  }
  return LoginController(configured: Config.hasSupabase)..start();
}
