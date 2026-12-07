import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../amenities.dart';
import '../app_scope.dart';
import '../brand.dart';
import '../controllers/spot_detail_controller.dart';
import '../models/sea.dart';
import '../models/spot.dart';
import '../safety_links.dart';
import '../theme.dart';
import '../tide.dart';
import '../water.dart';
import '../widgets/links.dart';
import '../widgets/spot_image.dart';
import '../widgets/spot_map.dart';
import '../widgets/state_views.dart';
import '../widgets/trip_tags.dart';

/// 상세 화면(웹의 /spots/[id]). 순서도 웹과 같습니다:
/// 제목 → 큰 사진(+출처) → 한 줄 소개 → 핵심 네 가지 → 편의시설 → 추천 대상 → 소개 → 안전 정보 → 위치 → 기본 정보
class SpotDetailScreen extends StatefulWidget {
  const SpotDetailScreen({super.key, required this.spotId, this.initial});
  final int spotId;
  final Spot? initial;

  /// 어디서든 상세 화면을 엽니다. 누른 카드의 자료를 먼저 보여 주고, 서버의 최신 값으로 바꿉니다.
  static Future<void> open(BuildContext context, {required Spot spot}) => Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => SpotDetailScreen(spotId: spot.id, initial: spot)));

  @override
  State<SpotDetailScreen> createState() => _SpotDetailScreenState();
}

class _SpotDetailScreenState extends State<SpotDetailScreen> {
  SpotDetailController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= SpotDetailController(api: AppScope.of(context).api, spotId: widget.spotId, initial: widget.initial)
      ..load();
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller!;
    return Scaffold(
      appBar: AppBar(title: const Text('명소 정보')),
      body: ListenableBuilder(
        listenable: c,
        builder: (context, _) {
          final spot = c.spot;
          if (c.notFound) {
            return EmptyView(title: Brand.notFoundTitle, hint: '목록에서 다시 골라 주세요.', onReset: () => Navigator.pop(context));
          }
          if (spot == null) {
            if (c.error != null) return ErrorView(message: c.error!, onRetry: c.load);
            return const LoadingView();
          }
          return CenteredBody(maxWidth: 900, child: _DetailBody(spot: spot, controller: c));
        },
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.spot, required this.controller});
  final Spot spot;
  final SpotDetailController controller; // 오늘 물때(sea · seaFailed)

  @override
  Widget build(BuildContext context) {
    // 해안도로·바다 풍경은 물에 들어가는 곳이 아니라 난이도·수심·안전 요원 대신 추천 시간만 보여 줍니다.
    final drive = isDry(spot);
    final season = spot.season.isEmpty ? '정보 없음' : spot.season;
    final highlights = drive
        ? [(icon: LucideIcons300.calendarDays, label: '추천 시간', value: season)]
        : [
            (icon: LucideIcons300.gauge, label: '난이도', value: levelLabel[spot.level] ?? spot.level),
            (icon: LucideIcons300.waves, label: '수심', value: spot.depth.isEmpty ? '정보 없음' : spot.depth),
            (icon: LucideIcons300.lifeBuoy, label: '안전 요원', value: spot.officialBeach ? '개장 기간에 있음' : '없음'),
            (icon: LucideIcons300.calendarDays, label: '시기', value: season),
          ];
    final recommends = recommendFor(spot);
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      children: [
        Text(spot.title, style: const TextStyle(fontFamily: AppFonts.title, fontSize: 26, fontWeight: FontWeight.w800)),
        Text('${spot.category} · ${spot.area} · ${spot.coast}', style: const TextStyle(color: AppColors.muted)),
        // 누구랑 · 뭐할 때 · 위치 · 물을 제목 바로 아래에 두어 "나한테 맞는 곳인지" 먼저 보이게 합니다(웹과 같은 자리).
        const SizedBox(height: 10),
        TripTags(spot: spot),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.photo),
          child: AspectRatio(aspectRatio: 16 / 10, child: SpotImage(spot: spot, iconSize: 56)),
        ),
        // 사진 출처는 꼭 보여 주고, 원본 주소가 있으면 링크로 엽니다(docs/api.md).
        if (spot.imageCredit != null)
          Align(
            alignment: Alignment.centerRight,
            child: spot.imageSourceUrl != null
                ? LinkText('사진: ${spot.imageCredit} (원본 보기)', url: spot.imageSourceUrl!)
                : Text('사진: ${spot.imageCredit}', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
          ),
        const SizedBox(height: 14),
        Text(spot.oneLiner, style: const TextStyle(fontFamily: AppFonts.title, fontSize: 19, fontWeight: FontWeight.w700)),
        const _Divider(),
        // 핵심 네 가지: 아이콘 + 이름 + 값
        for (final h in highlights)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(h.icon, size: 26),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(h.label, style: const TextStyle(fontWeight: FontWeight.w700)),
                      Text(h.value, style: const TextStyle(color: AppColors.muted, fontSize: 14)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        const _Divider(),
        _Amenities(spot: spot),
        if (recommends.isNotEmpty) ...[
          const _Divider(),
          const _Heading('이런 분께 추천해요'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [for (final who in recommends) _RecommendChip(who)],
          ),
        ],
        const _Divider(),
        const _Heading('소개'),
        Text(spot.overview, style: const TextStyle(height: 1.6)),
        const _Divider(),
        const _Heading('안전 정보', icon: LucideIcons.triangleAlert),
        for (final caution in spot.cautions)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text('•  $caution', style: const TextStyle(height: 1.5)),
          ),
        // 포구·바위 해안·해녀·낚시 체험처럼 마을 어장이 가까운 곳에만 작게 붙입니다.
        if (needsLookOnlyNotice(spot))
          const Padding(
            padding: EdgeInsets.only(top: 4),
            child: Text('※ ${Brand.lookOnlyNotice}', style: TextStyle(fontSize: 12, color: AppColors.muted)),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () {
              // 화면을 닫기 전에 탭 컨트롤러를 먼저 꺼내 둡니다.
              final shell = AppScope.of(context).shell;
              Navigator.pop(context);
              shell.goTab(2);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.ink, padding: EdgeInsets.zero),
            child: const Text('공통 안전 수칙 보기', style: TextStyle(decoration: TextDecoration.underline)),
          ),
        ),
        if (!drive) ...[
          const _Divider(),
          _TideSection(sea: controller.sea, failed: controller.seaFailed),
        ],
        const _Divider(),
        const _Heading('위치'),
        Text(spot.address, style: const TextStyle(color: AppColors.muted, fontSize: 14)),
        const SizedBox(height: 10),
        if (spot.hasLocation)
          SizedBox(height: 260, child: SpotMap(spots: [spot], selectedId: spot.id))
        else
          const NoticeBox('공공 자료에 좌표가 없어 지도에 표시하지 않았어요. 주소 안내를 참고해 주세요.'),
        const SizedBox(height: 24),
        _BasicInfoCard(spot: spot),
        const SizedBox(height: 24),
        const NoticeBox(Brand.sampleNotice),
        const LearningFooter(),
      ],
    );
  }
}

/// 편의시설: 공공 관광 정보에 있다고 적힌 것만 "있음". 없다고 단정하지 않고 "확인 필요"로 둡니다.
class _Amenities extends StatelessWidget {
  const _Amenities({required this.spot});
  final Spot spot;

  static const icons = {
    'parking': LucideIcons300.car,
    'toilet': LucideIcons300.toilet,
    'shower': LucideIcons.showerHead,
    'store': LucideIcons.store,
  };

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading('편의시설'),
        GridView.count(
          crossAxisCount: 4,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 8,
          childAspectRatio: 0.82,
          children: [
            for (final row in amenityRows(spot))
              Container(
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(AppRadius.card),
                  border: Border.all(color: row.available ? AppColors.line : AppColors.line.withValues(alpha: 0.6)),
                  color: row.available ? AppColors.surface : AppColors.sand,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icons[row.key], size: 26, color: row.available ? AppColors.ink : AppColors.muted),
                    const SizedBox(height: 6),
                    Text(row.label,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    Text(
                      row.available ? '있음' : '확인 필요',
                      style: TextStyle(
                        fontSize: 11,
                        color: row.available ? AppColors.secondary : AppColors.muted,
                        fontWeight: row.available ? FontWeight.w700 : FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        if (spot.amenityNote.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('※ ${spot.amenityNote}', style: const TextStyle(fontSize: 14, color: AppColors.muted)),
          ),
        const SizedBox(height: 8),
        const Text(
          '공공 관광 정보(TourAPI)에 적힌 것만 ‘있음’으로 표시했어요. ‘확인 필요’는 없다는 뜻이 아니에요.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}

/// 맨 아래 기본 정보 카드 + 전화 · 정보 출처 버튼 (웹의 오른쪽 정보 상자)
class _BasicInfoCard extends StatelessWidget {
  const _BasicInfoCard({required this.spot});
  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final rows = [
      ('종류', spot.category),
      ('주소', spot.address),
      ('지역', '${spot.area} · ${spot.coast}'),
      (isDry(spot) ? '즐길 거리' : '물놀이', spot.activities.join(', ')),
      ('시설', spot.facilities.join(', ')),
      ('문의', spot.phone),
    ].where((r) => r.$2.isNotEmpty);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('기본 정보', style: TextStyle(fontFamily: AppFonts.title, fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            for (final (label, value) in rows)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 56, child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 14))),
                    Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
                  ],
                ),
              ),
            if (spot.phone.isNotEmpty) ...[
              const SizedBox(height: 8),
              FilledButton.icon(
                onPressed: () => openLink(context, 'tel:${spot.phone}'),
                icon: const Icon(LucideIcons.phone),
                label: const Text('전화로 문의하기'),
              ),
            ],
            if (spot.infoUrl.isNotEmpty) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => openLink(context, spot.infoUrl),
                child: const Text('정보 출처 보기 (공공 관광 정보)'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RecommendChip extends StatelessWidget {
  const _RecommendChip(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppColors.seaPale, borderRadius: BorderRadius.circular(AppRadius.pill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.check, size: 16, color: AppColors.secondary),
          const SizedBox(width: 6),
          Flexible(child: Text(text, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.text, {this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          if (icon != null) ...[Icon(icon, color: AppColors.alert, size: 22), const SizedBox(width: 6)],
          Text(text, style: const TextStyle(fontFamily: AppFonts.title, fontSize: 19, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 18),
        child: Divider(height: 1, color: AppColors.line),
      );
}

/// 오늘 물때. 썰물 때 놀기 좋은 곳(용천수·얕은 해변)이 많아 그날 만조·간조 시각을 보여 줍니다(웹 SpotTide 와 같음).
/// 값은 대략적인 예보라, 정확한 물때는 국립해양조사원 링크로 안내합니다.
class _TideSection extends StatelessWidget {
  const _TideSection({required this.sea, required this.failed});
  final SeaArea? sea;
  final bool failed;

  @override
  Widget build(BuildContext context) {
    final area = sea;
    final next = area == null ? null : nextTide(area.tides, koreaTime());
    const muted = TextStyle(color: AppColors.muted, fontSize: 14);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _Heading('오늘 물때'),
        if (area == null)
          Text(failed ? '지금은 물때 예보를 불러오지 못했어요. 아래 링크에서 확인해 주세요.' : '물때를 불러오는 중이에요...', style: muted)
        else ...[
          Text('${area.area} 기준 · 대략 (만조는 물이 가장 높을 때, 간조는 가장 낮을 때)', style: muted),
          const SizedBox(height: 8),
          if (area.tides.isEmpty)
            const Text('오늘 예보 없음')
          else
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in area.tides)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: t.isHigh ? AppColors.primary : null,
                      borderRadius: BorderRadius.circular(AppRadius.pill),
                      border: Border.all(color: identical(t, next) ? AppColors.secondary : (t.isHigh ? AppColors.primary : AppColors.line), width: identical(t, next) ? 2 : 1),
                    ),
                    child: Text('${t.type} ${t.time}',
                        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: t.isHigh ? Colors.white : AppColors.ink)),
                  ),
              ],
            ),
          if (next != null) ...[
            const SizedBox(height: 8),
            Text('다음 물때: ${next.type} ${next.time}', style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ],
        const SizedBox(height: 6),
        LinkText('${tideLinks.first.by} ${tideLinks.first.title}에서 정확한 물때 보기', url: tideLinks.first.href, fontSize: 14),
      ],
    );
  }
}
