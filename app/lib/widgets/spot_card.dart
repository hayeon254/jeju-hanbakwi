import 'package:flutter/material.dart';

import '../models/spot.dart';
import '../tags.dart';
import '../theme.dart';
import '../water.dart';
import 'spot_image.dart';

/// 명소 카드: 큰 정사각 사진 + 아래에 이름·난이도, 지역·해안, 한 줄 소개, 내비 검색 건수.
/// 웹의 SpotCard 처럼 테두리 없이 사진 모서리만 둥글게 하고, 사진 왼쪽 위에 꼬리표를 붙입니다.
class SpotCard extends StatelessWidget {
  const SpotCard({super.key, required this.spot, required this.onTap, this.distanceKm});
  final Spot spot;
  final VoidCallback onTap;

  /// "가까운 순"으로 볼 때만 넘어오는 내 위치에서의 거리.
  final double? distanceKm;

  /// 사진 아래 글 여섯 줄(이름·위치·소개·개장 철·#꼬리표·검색 건수)이 차지하는 높이(여유 포함).
  /// 카드 높이 = 카드 폭(정사각 사진) + 이 값.
  static const double textHeight = 142;

  @override
  Widget build(BuildContext context) {
    final badge = cardBadge(spot);
    final tags = cardHashtags(spot);
    const muted = TextStyle(color: AppColors.muted, fontSize: 13);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.card),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  SpotImage(spot: spot),
                  if (badge != null)
                    Positioned(
                      left: 10,
                      top: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(AppRadius.pill),
                        ),
                        child: Text(badge, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  spot.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontFamily: AppFonts.title, fontWeight: FontWeight.w700, fontSize: 15),
                ),
              ),
              const SizedBox(width: 6),
              // 해안도로는 물에 들어가지 않으니 난이도를 쓰지 않습니다
              Text(
                isDry(spot) ? '' : levelLabel[spot.level] ?? '',
                style: const TextStyle(color: AppColors.secondary, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
          Text('${spot.area} · ${spot.coast}${distanceKm == null ? '' : ' · ${formatDistance(distanceKm!)}'}',
              maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
          Text(spot.oneLiner, maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
          // 개장(이용) 철: 철이면 청록 글씨로 "지금 개장 철", 아니면 회색으로 개장 달
          if (seasonNote(spot, koreaMonth()) case final season?)
            Text(season.text,
                style: TextStyle(color: season.now ? AppColors.secondary : AppColors.muted, fontSize: 12, fontWeight: FontWeight.w700)),
          // 누구랑·뭐할 때 꼬리표 3개까지 (예: #연인과 #친구와 #드라이브)
          if (tags.isNotEmpty)
            Text(
              tags.join(' '),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.secondary, fontSize: 12, fontWeight: FontWeight.w700),
            ),
          if (spot.searchCount != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text.rich(
                TextSpan(
                  text: '내비 검색 ',
                  children: [
                    TextSpan(
                      text: formatSearchCount(spot.searchCount!),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const TextSpan(text: '건 (2025)'),
                  ],
                ),
                style: const TextStyle(fontSize: 12),
              ),
            ),
        ],
      ),
    );
  }
}
