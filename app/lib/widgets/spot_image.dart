import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../config.dart';
import '../models/spot.dart';
import '../theme.dart';

/// 명소 사진. 사진이 없거나(null) 불러오기에 실패하면 [FallbackArt] 를 보여 줍니다.
/// 사진 파일은 웹(web/public/photos)에 있어서 Config.photoUrl 로 웹 주소를 붙여 받습니다.
class SpotImage extends StatelessWidget {
  const SpotImage({super.key, required this.spot, this.iconSize = 40});
  final Spot spot;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return NetworkPhoto(url: Config.photoUrl(spot.imageUrl), fallback: FallbackArt(iconSize: iconSize));
  }
}

/// 주소로 사진을 받아 칸을 가득 채웁니다. 받는 중이거나 실패하면 [fallback].
class NetworkPhoto extends StatelessWidget {
  const NetworkPhoto({super.key, required this.url, required this.fallback});
  final String? url;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    if (url == null) return fallback;
    return Image.network(
      url!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      // 사진을 받아 오는 동안에도 대체 그림을 깔아 두면 깜빡임이 적습니다.
      loadingBuilder: (context, child, progress) => progress == null ? child : fallback,
      errorBuilder: (context, error, stack) => fallback,
    );
  }
}

/// 대체 그림: 옅은 물빛 → 얕은 바다 하늘색 그라데이션 + 가운데 물결 아이콘 (docs/design.md, 웹과 같음).
class FallbackArt extends StatelessWidget {
  const FallbackArt({super.key, this.iconSize = 40});
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.seaPale, AppColors.sea],
        ),
      ),
      child: Center(child: Icon(LucideIcons.waves, size: iconSize, color: Colors.white.withValues(alpha: 0.9))),
    );
  }
}
