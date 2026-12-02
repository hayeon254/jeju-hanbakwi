import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../safety_links.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/state_views.dart';

/// 안전·준비물(웹의 /safety). 물놀이는 사고가 나면 위험하니 명소 정보와 따로 한 화면으로 모았습니다.
class SafetyScreen extends StatelessWidget {
  const SafetyScreen({super.key});

  static const _sections = [
    (
      icon: LucideIcons.backpack,
      title: '준비물',
      items: ['구명조끼(아이는 꼭)', '래시가드(햇볕·해파리 막기)', '아쿠아슈즈(바위·조개껍데기)', '스노클 마스크(스노클링할 때)', '마실 물'],
    ),
    (
      icon: LucideIcons.waves,
      title: '물때 보기',
      items: [
        '밀물·썰물 시간은 아래 "물때 확인" 링크에서 확인해요.',
        '썰물에는 수심이 얕아져 바위에 다치기 쉽고, 물이 빠져나가는 흐름이 생겨요.',
      ],
    ),
    (
      icon: LucideIcons.shieldAlert,
      title: '들어가지 말아야 할 때',
      items: [
        '풍랑·태풍 특보가 있을 때',
        '파도가 높거나 바람이 셀 때',
        '혼자일 때 — 꼭 일행과 함께 들어가요',
        '출입 통제·낙석 위험 안내판이 있을 때',
        '지정 해수욕장의 개장 기간·시간 밖일 때 (안전 요원이 없어요)',
        '술을 마셨을 때',
        '해녀 작업장·마을 어장·보호구역일 때 — 눈으로만 봐요',
      ],
    ),
  ];

  static const _contacts = [('119', '물놀이 사고·응급'), ('122', '해양경찰 (바다 사고)')];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: CenteredBody(
        maxWidth: 900,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          children: [
            const Text('안전·준비물', style: TextStyle(fontFamily: AppFonts.title, fontSize: 26, fontWeight: FontWeight.w800)),
            const SizedBox(height: 4),
            const Text('바다는 날마다 달라요. 들어가기 전에 물때와 날씨를 한 번 더 확인해 주세요.',
                style: TextStyle(color: AppColors.muted)),
            const SizedBox(height: 16),
            for (final s in _sections) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Icon(s.icon, color: AppColors.secondary, size: 22),
                        const SizedBox(width: 8),
                        Text(s.title, style: const TextStyle(fontFamily: AppFonts.title, fontWeight: FontWeight.w700, fontSize: 16)),
                      ]),
                      const SizedBox(height: 8),
                      for (final item in s.items)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text('•  $item', style: const TextStyle(fontSize: 14, height: 1.5)),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            const Text(
              '※ ${Brand.lookOnlyNotice} 해녀가 물질하는 곳 가까이에서는 배·카약·수영으로 다가가지 마세요.',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(height: 20),
            const _LinkGroup(icon: LucideIcons.waves, title: '물때 확인', links: tideLinks),
            const SizedBox(height: 20),
            const _LinkGroup(icon: LucideIcons.cloudSun, title: '날씨 확인', links: weatherLinks),
            const SizedBox(height: 20),
            const Row(children: [
              Icon(LucideIcons.phone, color: AppColors.alert, size: 22),
              SizedBox(width: 8),
              Text('응급 연락처', style: TextStyle(fontFamily: AppFonts.title, fontWeight: FontWeight.w700, fontSize: 18)),
            ]),
            const SizedBox(height: 10),
            for (final (number, desc) in _contacts) ...[
              Material(
                color: AppColors.alert,
                borderRadius: BorderRadius.circular(AppRadius.card),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  onTap: () => openLink(context, 'tel:$number'),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      Text(number,
                          style: const TextStyle(color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800)),
                      const SizedBox(width: 16),
                      Text(desc, style: const TextStyle(color: Colors.white, fontSize: 15)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],
            const LearningFooter(),
          ],
        ),
      ),
    );
  }
}

/// 공식 사이트 바로가기 묶음 (누르면 기기의 브라우저로 엽니다)
class _LinkGroup extends StatelessWidget {
  const _LinkGroup({required this.icon, required this.title, required this.links});
  final IconData icon;
  final String title;
  final List<SafetyLink> links;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Icon(icon, color: AppColors.secondary, size: 22),
          const SizedBox(width: 8),
          Text(title, style: const TextStyle(fontFamily: AppFonts.title, fontWeight: FontWeight.w700, fontSize: 18)),
        ]),
        const SizedBox(height: 10),
        for (final link in links) ...[
          Card(
            child: InkWell(
              onTap: () => openLink(context, link.href),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text.rich(TextSpan(
                            text: link.title,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                            children: [
                              TextSpan(
                                text: '  · ${link.by}',
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.muted),
                              ),
                            ],
                          )),
                          const SizedBox(height: 4),
                          Text(link.desc, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                        ],
                      ),
                    ),
                    const Icon(LucideIcons.externalLink, size: 18, color: AppColors.secondary),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ],
    );
  }
}
