import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../theme.dart';
import '../widgets/theme_icons.dart';
import 'admin_screen.dart';
import 'chat_screen.dart';
import 'home_screen.dart';
import 'safety_screen.dart';
import 'spots_screen.dart';

/// 탭 4개(웹의 메뉴와 같음): 홈 · 명소 · 안전 · 윤슬 도우미 (+ 관리자로 로그인하면 "관리자").
/// 좁은 화면은 하단 탭, 넓은 화면(태블릿·웹)은 왼쪽 메뉴.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _tabs = [
    (icon: LucideIcons.house, selected: LucideIcons.house, label: '홈'),
    (icon: LucideIcons.mapPin, selected: LucideIcons.mapPin, label: '명소'),
    (icon: LucideIcons.lifeBuoy, selected: LucideIcons.lifeBuoy, label: '안전·준비물'),
    // 맨 뒤에 둡니다. 앞에 끼우면 홈·상세의 "안전 탭으로 가기"(2번)가 다른 탭을 열게 됩니다.
    (icon: LucideIcons.bot, selected: LucideIcons.bot, label: Brand.chatName),
  ];
  // 관리자로 확인됐을 때만 맨 뒤에 붙입니다. 막는 일은 서버가 하고, 탭을 숨기는 것은 편의일 뿐입니다.
  static const _adminTab = (icon: LucideIcons.shieldCheck, selected: LucideIcons.shieldCheck, label: Brand.adminMenu);

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final shell = scope.shell;
    final access = scope.adminAccess;
    return ListenableBuilder(
      listenable: Listenable.merge([shell, access]),
      builder: (context, _) {
        final tabs = [..._tabs, if (access.isAdmin) _adminTab];
        // 관리자 탭을 보다가 로그아웃하면 탭이 사라지므로 홈으로 돌려 둡니다.
        final index = shell.tab < tabs.length ? shell.tab : 0;
        // IndexedStack: 탭을 바꿔도 각 화면이 상태(스크롤 위치, 입력 중인 글)를 유지합니다.
        final body = IndexedStack(
          index: index,
          children: [const HomeScreen(), const SpotsScreen(), const SafetyScreen(), const ChatScreen(), if (access.isAdmin) const AdminScreen()],
        );
        final wide = MediaQuery.sizeOf(context).width >= 768;
        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: index,
                  onDestinationSelected: shell.goTab,
                  labelType: NavigationRailLabelType.all,
                  backgroundColor: AppColors.surface,
                  leading: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Column(
                      children: [
                        BrandLogo(size: 40),
                        SizedBox(height: 6),
                        Text(Brand.name, style: TextStyle(fontFamily: AppFonts.title, fontWeight: FontWeight.w800, color: AppColors.primary)),
                      ],
                    ),
                  ),
                  destinations: [
                    for (final t in tabs)
                      NavigationRailDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: Text(t.label)),
                  ],
                ),
                const VerticalDivider(width: 1, color: AppColors.line),
                Expanded(child: body),
              ],
            ),
          );
        }
        return Scaffold(
          body: body,
          bottomNavigationBar: NavigationBar(
            selectedIndex: index,
            onDestinationSelected: shell.goTab,
            destinations: [
              for (final t in tabs)
                NavigationDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: t.label),
            ],
          ),
        );
      },
    );
  }
}
