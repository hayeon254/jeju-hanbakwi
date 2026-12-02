import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../models/spot.dart';
import '../theme.dart';
import '../water.dart';
import 'links.dart';

/// OpenStreetMap 지도(키 필요 없음). 웹의 SpotMap 처럼 점 위에 짧은 이름, 점 안에 번호를 씁니다.
/// 체험 마을·업체는 노을 주황, 고른 곳은 깊은 파랑, 나머지는 물빛 청록 점입니다.
/// 점을 누르면 이름과 "자세히 보기"가 아래에서 올라옵니다.
class SpotMap extends StatelessWidget {
  const SpotMap({super.key, required this.spots, this.onOpen, this.numbered = false, this.selectedId});
  final List<Spot> spots;

  /// "자세히 보기"를 눌렀을 때. null 이면 점을 눌러도 아무 일도 없습니다(상세 화면의 작은 지도).
  final void Function(Spot spot)? onOpen;

  /// 점 안에 1, 2, 3… 번호를 씁니다(홈 지도). 홈 "체험" 칸의 번호와 같습니다.
  final bool numbered;
  final int? selectedId;

  // 제주도 한가운데쯤
  static const _jejuCenter = LatLng(33.37, 126.55);

  /// 지도를 끌어도 화면 가운데가 이 네모(제주도 땅) 밖으로 나가지 않게 합니다.
  static final jejuLand = LatLngBounds(const LatLng(33.1, 126.15), const LatLng(33.57, 126.98));

  @override
  Widget build(BuildContext context) {
    // 좌표가 없는 곳은 지도에 그릴 수 없으니 뺍니다.
    final points = withCoords(spots);
    final single = points.length == 1;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.card),
      child: FlutterMap(
        // 점 목록이 바뀌면 지도를 새로 만들어 중심을 다시 잡습니다.
        key: ValueKey(points.map((s) => s.id).join(',')),
        options: MapOptions(
          initialCenter: single ? LatLng(points.first.lat!, points.first.lng!) : _jejuCenter,
          initialZoom: single ? 12.5 : 9.2,
          // 점이 여럿이면 첫 화면을 점들에 맞춥니다.
          initialCameraFit: points.length > 1
              ? CameraFit.coordinates(
                  coordinates: [for (final s in points) LatLng(s.lat!, s.lng!)],
                  padding: const EdgeInsets.all(28),
                  maxZoom: 13,
                )
              : null,
          // 제주 밖으로 나가지 않기: 화면 "가운데"만 제주 땅 안에 묶고, 너무 멀리 줄이지 못하게 합니다.
          // (화면 "가장자리"를 묶는 contain 은 폰 화면 비율에서 첫 화면부터 범위를 넘어 지도가 멈춰 버려서 쓰지 않습니다)
          cameraConstraint: CameraConstraint.containCenter(bounds: jejuLand),
          minZoom: 8.5,
          maxZoom: 17,
          interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            // OSM 타일 서버는 앱을 알아볼 수 있는 이름을 요구합니다.
            userAgentPackageName: 'com.goldmagnet.jejuhanbakwi',
          ),
          MarkerLayer(
            markers: [
              for (var i = 0; i < points.length; i++)
                Marker(
                  point: LatLng(points[i].lat!, points[i].lng!),
                  width: 120,
                  height: 46,
                  // 점(아래쪽)의 가운데가 좌표에 오도록 위로 올립니다.
                  alignment: const Alignment(0, -0.52),
                  child: _Pin(
                    spot: points[i],
                    number: numbered ? '${i + 1}' : '',
                    selected: points[i].id == selectedId,
                    onTap: onOpen == null ? null : () => _showSheet(context, points[i]),
                  ),
                ),
            ],
          ),
          // 지도 출처(OpenStreetMap). 작은 ⓘ 단추로 접어 두어 좁은 폰 화면에서 지도를 가리지 않게 합니다.
          RichAttributionWidget(
            attributions: [
              TextSourceAttribution(
                'OpenStreetMap contributors',
                onTap: () => openLink(context, 'https://www.openstreetmap.org/copyright'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSheet(BuildContext context, Spot spot) {
    showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(spot.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              Text('${spot.category} · ${spot.area}', style: const TextStyle(color: AppColors.muted)),
              const SizedBox(height: 4),
              Text(spot.oneLiner),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  onOpen!(spot);
                },
                child: const Text('자세히 보기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 지도 표시 하나: 위에 흰 알약 이름표, 아래에 번호 점.
class _Pin extends StatelessWidget {
  const _Pin({required this.spot, required this.number, required this.selected, this.onTap});
  final Spot spot;
  final String number;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.primary
        : isExperience(spot)
            ? AppColors.experience
            : isDrive(spot)
                ? AppColors.drive
                : AppColors.secondary;
    return GestureDetector(
      onTap: onTap,
      // 점이 표시 칸의 맨 아래에 오게 해서, Marker 의 alignment 로 점 가운데를 좌표에 맞춥니다.
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: const [BoxShadow(color: Color(0x400F2A3D), blurRadius: 2, offset: Offset(0, 1))],
            ),
            child: Text(
              shortName(spot.title),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, height: 1.45),
            ),
          ),
          const SizedBox(height: 2),
          Container(
            height: 22,
            // alignment 를 주면 Container 가 가로로 꽉 차게 늘어나므로, 대신 Center(widthFactor: 1)로 글자 폭에 맞춥니다.
            constraints: const BoxConstraints(minWidth: 22),
            padding: const EdgeInsets.symmetric(horizontal: 4),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: const [BoxShadow(color: Color(0x660F2A3D), blurRadius: 3, offset: Offset(0, 1))],
            ),
            child: Center(
              widthFactor: 1,
              child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }
}

/// 지도 아래 범례: 점 색의 뜻.
class MapLegend extends StatelessWidget {
  const MapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    Widget dot(Color color, String label) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
            const SizedBox(width: 6),
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ],
        );
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        dot(AppColors.secondary, '물놀이 명소'),
        dot(AppColors.experience, '체험 (해녀·카약·배·낚시)'),
        dot(AppColors.drive, '바다 드라이브'),
        const Text('점을 누르면 자세히 볼 수 있어요', style: TextStyle(fontSize: 12, color: AppColors.muted)),
      ],
    );
  }
}
