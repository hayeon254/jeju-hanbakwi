import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../theme.dart';
import 'links.dart';

/// 관리자 폼의 "지도에서 위치 고르기". 지도를 누른 곳이 명소 위치가 됩니다(웹 LocationPicker 와 같음).
/// 숫자만 보고 좌표를 넣으면 호텔·주차장 자리가 들어가도 알아채기 어려워, 저장 전에 눈으로 확인하게 합니다.
class LocationPicker extends StatelessWidget {
  const LocationPicker({super.key, required this.point, required this.onPick});

  /// 지금 고른 점(위도, 경도). null 이면 점 없이 제주도 전체를 보여 줍니다.
  final (double, double)? point;
  final void Function(double lat, double lng) onPick;

  static const _jejuCenter = LatLng(33.38, 126.55);

  @override
  Widget build(BuildContext context) {
    final p = point;
    final here = p == null ? null : LatLng(p.$1, p.$2);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('지도에서 위치 고르기', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        const Text('지도를 누르면 그곳으로 위도·경도 칸이 바뀌어요. 해변·포구 위에 있는지 확인해 주세요.',
            style: TextStyle(color: AppColors.muted, fontSize: 13)),
        const SizedBox(height: 8),
        SizedBox(
          height: 240,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.card),
            child: FlutterMap(
              options: MapOptions(
                initialCenter: here ?? _jejuCenter,
                initialZoom: here == null ? 9.5 : 15.5,
                minZoom: 8.5,
                maxZoom: 18,
                onTap: (_, latLng) => onPick(latLng.latitude, latLng.longitude),
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all & ~InteractiveFlag.rotate),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.goldmagnet.jejuhanbakwi',
                ),
                if (here != null)
                  MarkerLayer(markers: [
                    Marker(
                      point: here,
                      width: 28,
                      height: 28,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                  ]),
                RichAttributionWidget(attributions: [
                  TextSourceAttribution('OpenStreetMap contributors',
                      onTap: () => openLink(context, 'https://www.openstreetmap.org/copyright')),
                ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
