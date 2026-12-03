import 'package:flutter/material.dart';

import '../models/spot.dart';
import '../tags.dart';
import '../theme.dart';

/// 상세 화면의 여행 꼬리표: "누구랑 #연인과 #친구와" 처럼 묶음마다 한 줄 (웹 TripTags 와 같은 모양).
/// 누구랑은 물빛 바탕, 나머지는 옅은 회색 바탕으로 나눠 한눈에 구분되게 합니다.
class TripTags extends StatelessWidget {
  const TripTags({super.key, required this.spot});
  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final groups = tagGroups(spot);
    if (groups.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final g in groups)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 56,
                  child: Text(g.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.muted)),
                ),
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [for (final tag in g.tags) TagPill(tag, strong: g.label == '누구랑')],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 둥근 꼬리표 하나. [strong] 이면 물빛 바탕 + 파란 글자, [small] 이면 작게(챗봇 조건 표시).
class TagPill extends StatelessWidget {
  const TagPill(this.text, {super.key, this.strong = false, this.small = false});
  final String text;
  final bool strong;
  final bool small;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 9 : 12, vertical: small ? 2 : 4),
      decoration: BoxDecoration(
        color: strong ? AppColors.seaPale : AppColors.sand,
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: small ? 12 : 14, fontWeight: FontWeight.w700, color: strong ? AppColors.primary : AppColors.ink),
      ),
    );
  }
}
