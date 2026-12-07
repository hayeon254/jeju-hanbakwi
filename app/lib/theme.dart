import 'package:flutter/material.dart';

/// 디자인 토큰(docs/design.md). 웹의 web/src/app/globals.css 와 같은 값입니다. 바꿀 때는 둘 다 고치세요.
class AppColors {
  static const primary = Color(0xFF0369A1); // 깊은 바다 파랑: 주요 버튼, 선택된 칩
  static const primaryDark = Color(0xFF075985); // 눌림
  static const secondary = Color(0xFF0E7490); // 물빛 청록: 태그, 링크, 아이콘
  static const ink = Color(0xFF222222); // 본문 글자
  static const muted = Color(0xFF6A6A6A); // 보조 글자
  static const line = Color(0xFFEBEBEB); // 테두리
  static const sand = Color(0xFFF7F7F7); // 옅은 회색: 안내 상자 바탕
  static const surface = Color(0xFFFFFFFF); // 페이지·카드 바탕
  static const sea = Color(0xFF38BDF8); // 얕은 바다 하늘색: 사진 자리 그라데이션 끝
  static const seaPale = Color(0xFFEAF5FB); // 옅은 물빛: 꼬리표, 추천 칩
  static const alert = Color(0xFFDC4C3F); // 산호 빨강: 응급 연락처·안전 경고
  static const experience = Color(0xFFC2410C); // 노을 주황: 해녀·카약·배·낚시 체험
  static const drive = Color(0xFF7C3AED); // 드라이브 보라: 드라이브(해안도로) 지도 점
  static const seaLight = Color(0xFF7DD3FC); // 로고의 위쪽 물결
  static const sparkle = Color(0xFFFDE68A); // 로고의 윤슬(반짝임)
}

/// 글꼴 이름(웹 globals.css 의 --font-sans · --font-title 과 같은 글꼴).
/// 웹에서 제목(h1·h2·h3)에 쓰는 글자는 앱에서도 [title] 을 씁니다.
class AppFonts {
  static const body = 'GowunDodum';
  static const title = 'GowunBatang';
}

class AppRadius {
  static const double card = 14;
  static const double hero = 28; // 첫 인사 사진
  static const double photo = 20; // 상세 사진
  static const double pill = 999;
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(seedColor: AppColors.primary, brightness: Brightness.light).copyWith(
    primary: AppColors.primary,
    secondary: AppColors.secondary,
    surface: AppColors.surface,
    onSurface: AppColors.ink,
    outline: AppColors.line,
  );
  const pill = StadiumBorder();
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    // 웹처럼 흰 바탕에 짙은 글자로 깔끔하게(숙소 예약 앱 느낌)
    scaffoldBackgroundColor: AppColors.surface,
    // 글꼴은 웹과 같은 고운돋움(본문)·고운바탕(제목). 앱에 함께 넣었습니다(pubspec.yaml 의 fonts).
    // textTheme 은 따로 주지 않습니다. Typography 를 넣으면 Roboto 가 fontFamily 를 덮어써 한글 너비가 틀어집니다.
    fontFamily: AppFonts.body,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.surface,
      foregroundColor: AppColors.ink,
      elevation: 0,
      scrolledUnderElevation: 0.5,
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.card),
        side: const BorderSide(color: AppColors.line),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        // 못 누르는 상태도 같은 파랑이면 눌러도 반응 없는 버튼처럼 보여서, 회색으로 구분합니다.
        backgroundColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.disabled)
              ? AppColors.line
              : s.contains(WidgetState.pressed)
                  ? AppColors.primaryDark
                  : AppColors.primary,
        ),
        foregroundColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.disabled) ? AppColors.muted : Colors.white),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shape: const WidgetStatePropertyAll(pill),
        side: const WidgetStatePropertyAll(BorderSide(color: AppColors.ink)),
        foregroundColor: const WidgetStatePropertyAll(AppColors.ink),
        padding: const WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 20, vertical: 14)),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(side: BorderSide(color: AppColors.line)),
      backgroundColor: AppColors.surface,
      selectedColor: AppColors.ink,
      // 칩 글자 스타일에는 글꼴과 크기를 꼭 함께 적습니다. 색만 적으면 기본 글꼴로 너비를 재서 한글이 잘립니다.
      labelStyle: const TextStyle(fontFamily: AppFonts.body, fontSize: 14, color: AppColors.ink),
      secondaryLabelStyle: const TextStyle(fontFamily: AppFonts.body, fontSize: 14, color: Colors.white),
      showCheckmark: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.pill),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: AppColors.surface,
      indicatorColor: AppColors.primary.withValues(alpha: 0.12),
    ),
  );
}
