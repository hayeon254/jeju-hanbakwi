import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../controllers/sea_controller.dart';
import '../models/sea.dart';
import '../safety_links.dart';
import '../theme.dart';
import 'links.dart';

/// 홈의 "오늘의 제주 바다" 카드: 북쪽(제주시)·남쪽(서귀포) 앞바다의 날씨·바람·파도·물때.
/// 값은 서버(GET /sea/today)가 Open-Meteo 예보로 만든 참고용입니다. 받지 못하면 공식 사이트로 안내합니다.
class SeaTodayCard extends StatelessWidget {
  const SeaTodayCard({super.key, required this.controller});
  final SeaController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final sea = controller.sea;
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.seaPale, AppColors.surface],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 8,
                children: [
                  const Text('오늘의 제주 바다', style: TextStyle(fontFamily: AppFonts.title, fontSize: 20, fontWeight: FontWeight.w700)),
                  if (sea != null)
                    Text(
                      '${sea.updatedAt.replaceFirst('T', ' ')} 기준',
                      style: const TextStyle(fontSize: 12, color: AppColors.muted),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              if (controller.loading && sea == null)
                const Padding(padding: EdgeInsets.all(16), child: Center(child: CircularProgressIndicator()))
              else if (sea == null)
                _Unavailable(onRetry: controller.load)
              else ...[
                for (final area in sea.areas) ...[_AreaPanel(area: area), const SizedBox(height: 12)],
                Text(
                  '${sea.source}. 바다에 들어가기 전에는 공식 예보로 꼭 다시 확인하세요.',
                  style: const TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                Wrap(
                  spacing: 12,
                  children: [
                    LinkText('${tideLinks[0].by} ${tideLinks[0].title}', url: tideLinks[0].href),
                    LinkText('${weatherLinks[1].by} ${weatherLinks[1].title}', url: weatherLinks[1].href),
                  ],
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// 예보 서버가 멈춰도 홈 화면은 그대로 보이게, 공식 사이트로 안내합니다.
class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.onRetry});
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('지금은 바다 예보를 불러오지 못했어요. 공식 사이트에서 확인해 주세요.',
            style: TextStyle(color: AppColors.muted)),
        LinkText('기상청 해상예보', url: weatherLinks[1].href, color: AppColors.secondary, fontSize: 14),
        LinkText('국립해양조사원 조석예보', url: tideLinks[0].href, color: AppColors.secondary, fontSize: 14),
        TextButton(onPressed: onRetry, child: const Text('다시 불러오기')),
      ],
    );
  }
}

const _weatherIcon = {
  'sun': LucideIcons.sun,
  'cloud': LucideIcons.cloud,
  'rain': LucideIcons.cloudRain,
  'snow': LucideIcons.cloudSnow,
  'fog': LucideIcons.cloudFog,
};

class _AreaPanel extends StatelessWidget {
  const _AreaPanel({required this.area});
  final SeaArea area;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(area.area, style: const TextStyle(fontFamily: AppFonts.title, fontWeight: FontWeight.w700, fontSize: 16)),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _Row(
                  icon: _weatherIcon[area.weatherIcon] ?? LucideIcons.cloud,
                  label: '날씨',
                  value: '${area.weatherLabel} ${area.temp}°',
                ),
              ),
              Expanded(
                child: _Row(
                  icon: LucideIcons.wind,
                  label: '바람',
                  value: '${area.windDirection}풍 ${area.windSpeed}m/s',
                  sub: '${area.windLevel} · 순간 ${area.windGust}m/s',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _Row(
            icon: LucideIcons.waves,
            label: '파도',
            value: '${area.waveHeight}m',
            sub: '${area.waveLevel} · 주기 ${area.wavePeriod}초',
          ),
          const SizedBox(height: 12),
          // 물때는 하루 네 번쯤이라 한 줄을 따로 씁니다.
          const Text(
            '물때 (대략 · 만조는 물이 가장 높을 때, 간조는 가장 낮을 때)',
            style: TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 6),
          if (area.tides.isEmpty) const Text('오늘 예보 없음'),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [for (final tide in area.tides) _TideChip(tide: tide)],
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: AppColors.seaPale, borderRadius: BorderRadius.circular(10)),
            child: Text(area.advice, style: const TextStyle(fontSize: 14)),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value, this.sub});
  final IconData icon;
  final String label;
  final String value;
  final String? sub;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: AppColors.secondary),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (sub != null) Text(sub!, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
            ],
          ),
        ),
      ],
    );
  }
}

/// 만조는 파란 칸, 간조는 테두리 칸 (웹과 같음).
class _TideChip extends StatelessWidget {
  const _TideChip({required this.tide});
  final Tide tide;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: tide.isHigh ? AppColors.primary : null,
        border: tide.isHigh ? null : Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        '${tide.type} ${tide.time}',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: tide.isHigh ? Colors.white : AppColors.ink,
        ),
      ),
    );
  }
}
