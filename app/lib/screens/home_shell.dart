import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../theme.dart';
import '../widgets/theme_icons.dart';
import 'home_screen.dart';
import 'safety_screen.dart';
import 'spots_screen.dart';

/// 탭 3개(웹의 메뉴와 같음): 홈 · 명소 · 안전. 좁은 화면은 하단 탭, 넓은 화면(태블릿·웹)은 왼쪽 메뉴.
class HomeShell extends StatelessWidget {
  const HomeShell({super.key});

  static const _tabs = [
    (icon: LucideIcons.house, selected: LucideIcons.house, label: '홈'),
    (icon: LucideIcons.mapPin, selected: LucideIcons.mapPin, label: '명소'),
    (icon: LucideIcons.lifeBuoy, selected: LucideIcons.lifeBuoy, label: '안전·준비물'),
  ];

  @override
  Widget build(BuildContext context) {
    final shell = AppScope.of(context).shell;
    return ListenableBuilder(
      listenable: shell,
      builder: (context, _) {
        // IndexedStack: 탭을 바꿔도 각 화면이 상태(스크롤 위치, 입력 중인 글)를 유지합니다.
        final body = IndexedStack(
          index: shell.tab,
          children: const [HomeScreen(), SpotsScreen(), SafetyScreen()],
        );
        final wide = MediaQuery.sizeOf(context).width >= 768;
        if (wide) {
          return Scaffold(
            body: Row(
              children: [
                NavigationRail(
                  selectedIndex: shell.tab,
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
                    for (final t in _tabs)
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
            selectedIndex: shell.tab,
            onDestinationSelected: shell.goTab,
            destinations: [
              for (final t in _tabs)
                NavigationDestination(icon: Icon(t.icon), selectedIcon: Icon(t.selected), label: t.label),
            ],
          ),
        );
      },
    );
  }
}
