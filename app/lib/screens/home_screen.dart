import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_300.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../config.dart';
import '../controllers/sea_controller.dart';
import '../controllers/spots_controller.dart';
import '../hero_text.dart';
import '../scroll_math.dart';
import '../models/spot.dart';
import '../theme.dart';
import '../water.dart';
import '../widgets/card_scroller.dart';
import '../widgets/links.dart';
import '../widgets/sea_today_card.dart';
import '../widgets/spot_card.dart';
import '../widgets/spot_image.dart';
import '../widgets/spot_map.dart';
import '../widgets/theme_icons.dart';
import '../widgets/state_views.dart';
import 'admin_screen.dart';
import 'spot_detail_screen.dart';

/// 첫 화면 (웹의 홈과 같은 순서):
/// 인사(성산일출봉 새벽 사진) + 검색바 → 테마 아이콘 줄 → 오늘의 제주 바다 → 지도 → 많이 찾는 곳 → 안전 안내 → 체험
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  SeaController? _sea;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 바다 예보는 홈에서만 쓰므로 홈이 만듭니다. (명소 목록은 앱 전체가 함께 씀)
    _sea ??= SeaController(api: AppScope.of(context).api)..load();
  }

  @override
  void dispose() {
    _search.dispose();
    _sea?.dispose();
    super.dispose();
  }

  void _openDetail(Spot spot) => SpotDetailScreen.open(context, spot: spot);

  @override
  Widget build(BuildContext context) {
    final scope = AppScope.of(context);
    final spots = scope.spots;
    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () => Future.wait([spots.load(), _sea!.load()]),
        child: ListenableBuilder(
          listenable: spots,
          builder: (context, _) => CenteredBody(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              children: [
                _Hero(
                  search: _search,
                  onSearch: (text) => scope.openSpots(query: text),
                ),
                const SizedBox(height: 20),
                _ThemeRow(onTap: (theme) => scope.openSpots(theme: theme)),
                const SizedBox(height: 20),
                SeaTodayCard(controller: _sea!),
                const SizedBox(height: 28),
                ..._spotSections(spots, scope),
                const SizedBox(height: 28),
                _SafetyLinkCard(onTap: () => scope.shell.goTab(2)),
                if (spots.all.isNotEmpty) ...[
                  const SizedBox(height: 28),
                  _ExperienceSection(spots: spots.all, onOpen: _openDetail, onShowAll: (t) => scope.openSpots(theme: t)),
                ],
                const SizedBox(height: 28),
                const NoticeBox(Brand.sampleNotice),
                const LearningFooter(),
                // 관리자만 쓰는 화면으로 가는 작은 입구. 들어가도 관리자가 아니면 서버가 막습니다.
                Center(
                  child: TextButton(
                    onPressed: () => AdminScreen.open(context),
                    child: const Text(Brand.adminEntry, style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 지도와 "많이 찾는 곳". 명소를 못 받으면 이 자리에 오류 안내를 둡니다(다른 칸은 그대로).
  List<Widget> _spotSections(SpotsController spots, AppScope scope) {
    if (spots.loading && spots.all.isEmpty) {
      return const [SizedBox(height: 200, child: LoadingView(message: '명소를 불러오는 중이에요'))];
    }
    if (spots.error != null && spots.all.isEmpty) {
      return [ErrorView(message: spots.error!, onRetry: spots.load)];
    }
    return [
      SectionTitle('지도에서 보기', moreLabel: '목록으로 보기', onMore: () => scope.openSpots()),
      const SizedBox(height: 8),
      SizedBox(height: 380, child: SpotMap(spots: spots.all, numbered: true, onOpen: _openDetail)),
      const SizedBox(height: 8),
      const MapLegend(),
      const SizedBox(height: 28),
      SectionTitle('많이 찾는 곳', onMore: () => scope.openSpots()),
      const Text(Brand.popularityNote, style: TextStyle(fontSize: 12, color: AppColors.muted)),
      const SizedBox(height: 12),
      // 카드를 가로로 넘겨 봅니다(양옆 화살표, 또는 손가락으로 밀기). 화살표는 정사각 사진(220)의 가운데에.
      CardScroller(
        height: 220 + SpotCard.textHeight,
        itemWidth: 220,
        arrowTop: 110,
        itemCount: spots.popular.length,
        itemBuilder: (context, i) => SpotCard(spot: spots.popular[i], onTap: () => _openDetail(spots.popular[i])),
      ),
    ];
  }
}

/// 성산일출봉 새벽 사진 위의 인사와 검색바. 사진 출처는 오른쪽 아래에 작게, 누르면 원본으로 갑니다.
class _Hero extends StatelessWidget {
  const _Hero({required this.search, required this.onSearch});
  final TextEditingController search;
  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.hero),
      child: Stack(
        children: [
          Positioned.fill(
            child: NetworkPhoto(
              url: Config.photoUrl(Brand.heroPhotoPath),
              fallback: const ColoredBox(color: AppColors.primary),
            ),
          ),
          // 분홍빛 물빛이 살도록 위·아래만 살짝 어둡게 덮어 글자를 읽기 쉽게 합니다.
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x59000000), Color(0x26000000), Color(0x73000000)],
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 36, 20, 36),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                  child: const Text(Brand.tagline,
                      style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(height: 14),
                // 인사말은 크게(36). 좁은 폰에서 한 줄이 넘치면 줄이 꺾이지 않게 화면 폭에 맞춰 살짝 줄입니다.
                const FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    Brand.greeting,
                    textAlign: TextAlign.center,
                    style: TextStyle(fontFamily: AppFonts.title, color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800, height: 1.25),
                  ),
                ),
                const SizedBox(height: 10),
                const _HeroDescription(),
                const SizedBox(height: 18),
                SearchPill(controller: search, hint: Brand.searchHint, onSubmitted: onSearch),
              ],
            ),
          ),
          Positioned(
            right: 12,
            bottom: 2,
            child: LinkText(Brand.heroPhotoCredit, url: Brand.heroPhotoSource, color: Colors.white70, fontSize: 10),
          ),
        ],
      ),
    );
  }
}

/// 소개 글 두 문단. 문단이 한 줄에 들어가는지 실제 글자 폭으로 재어 보고, 넘치면 구절 경계에서만 줄을 바꿉니다.
class _HeroDescription extends StatelessWidget {
  const _HeroDescription();

  static const _style = TextStyle(color: Colors.white, fontSize: 14, height: 1.5);

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        bool fits(String line) {
          final painter = TextPainter(
            text: TextSpan(text: line, style: _style),
            textDirection: TextDirection.ltr,
            textScaler: scaler,
            maxLines: 1,
          )..layout(maxWidth: constraints.maxWidth);
          final ok = !painter.didExceedMaxLines;
          painter.dispose();
          return ok;
        }

        return Text(
          fitParagraphs(Brand.descriptionParagraphs, fits).join('\n'),
          textAlign: TextAlign.center,
          style: _style,
        );
      },
    );
  }
}

/// 테마 아이콘 줄(웹의 CategoryBar). 누르면 명소 탭에서 그 테마만 보여 줍니다.
class _ThemeRow extends StatefulWidget {
  const _ThemeRow({required this.onTap});
  final ValueChanged<String> onTap;

  static const icons = {
    '해수욕': LucideIcons300.waves,
    '스노쿨링': LucideIcons300.waves, // 실제로는 직접 그린 스노클 마스크(ThemeIcon)가 나옵니다
    '아이와': LucideIcons300.baby,
    '주차 편한': LucideIcons300.squareParking,
    '해녀 체험': LucideIcons300.anchor, // 실제로는 직접 그린 해녀 아이콘(ThemeIcon)이 나옵니다
    '카약·배 체험': LucideIcons300.sailboat,
    '낚시 체험': LucideIcons300.fish,
    '바다 풍경': LucideIcons300.mountain,
    '드라이브': LucideIcons300.car, // 실제로는 직접 그린 자동차(ThemeIcon)가 나옵니다
  };

  @override
  State<_ThemeRow> createState() => _ThemeRowState();
}

class _ThemeRowState extends State<_ThemeRow> {
  final _controller = ScrollController();
  var _canPrev = false;
  var _canNext = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_update);
    // 처음 그린 뒤에야 줄 길이를 알 수 있어서 한 프레임 뒤에 화살표를 정합니다.
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted || !_controller.hasClients) return;
    final edges = scrollEdges(_controller.position.pixels, _controller.position.maxScrollExtent);
    if (edges.canPrev != _canPrev || edges.canNext != _canNext) {
      setState(() {
        _canPrev = edges.canPrev;
        _canNext = edges.canNext;
      });
    }
  }

  void _move(int direction) {
    final p = _controller.position;
    _controller.animateTo(
      pageOffset(current: p.pixels, viewport: p.viewportDimension, maxExtent: p.maxScrollExtent, direction: direction),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    // 웹 홈처럼 위에 "카테고리" 제목, 제목과 줄을 가운데에. 줄이 화면보다 길면 화살표로 옆으로 넘깁니다.
    return Column(
      children: [
        const Text('카테고리', style: TextStyle(fontFamily: AppFonts.title, fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        SizedBox(
          height: 76,
          child: Stack(
            children: [
              NotificationListener<ScrollMetricsNotification>(
                onNotification: (_) {
                  WidgetsBinding.instance.addPostFrameCallback((_) => _update());
                  return false;
                },
                child: LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    controller: _controller,
                    scrollDirection: Axis.horizontal,
                    // 줄이 화면보다 짧으면 가운데, 길면 왼쪽부터(앞쪽이 잘리지 않게)
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minWidth: constraints.maxWidth),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (final theme in themes)
                            InkWell(
                              onTap: () => widget.onTap(theme),
                              borderRadius: BorderRadius.circular(AppRadius.card),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                child: Column(
                                  children: [
                                    ThemeIcon(theme, fallback: _ThemeRow.icons[theme] ?? LucideIcons.waves, size: 28),
                                    const SizedBox(height: 6),
                                    Text(theme, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (_canPrev)
                Positioned(
                  left: 0,
                  top: 6,
                  child: ScrollArrowButton(
                    icon: LucideIcons.chevronLeft,
                    label: '앞 카테고리 보기',
                    size: 32,
                    onTap: () => _move(-1),
                  ),
                ),
              if (_canNext)
                Positioned(
                  right: 0,
                  top: 6,
                  child: ScrollArrowButton(
                    icon: LucideIcons.chevronRight,
                    label: '다음 카테고리 보기',
                    size: 32,
                    onTap: () => _move(1),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// "들어가기 전에 꼭 읽어 주세요" → 안전 탭
class _SafetyLinkCard extends StatelessWidget {
  const _SafetyLinkCard({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: AppColors.alert.withValues(alpha: 0.1),
                child: const Icon(LucideIcons.lifeBuoy, color: AppColors.alert, size: 26),
              ),
              const SizedBox(width: 14),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('들어가기 전에 꼭 읽어 주세요', style: TextStyle(fontWeight: FontWeight.w700)),
                    Text('준비물 · 물때 · 위험한 날씨 · 응급 연락처', style: TextStyle(fontSize: 13, color: AppColors.muted)),
                  ],
                ),
              ),
              const Icon(LucideIcons.chevronRight, color: AppColors.muted),
            ],
          ),
        ),
      ),
    );
  }
}

/// 맨 아래 체험 칸: 해녀·카약·배·낚시를 종류별로. 이름 앞 번호는 홈 지도의 점 번호와 같습니다.
class _ExperienceSection extends StatelessWidget {
  const _ExperienceSection({required this.spots, required this.onOpen, required this.onShowAll});
  final List<Spot> spots;
  final ValueChanged<Spot> onOpen;
  final ValueChanged<String> onShowAll;

  static const icons = {'해녀 체험': LucideIcons.anchor, '카약·배 체험': LucideIcons.sailboat, '낚시 체험': LucideIcons.fish};

  @override
  Widget build(BuildContext context) {
    final located = withCoords(spots);
    final numberById = {for (var i = 0; i < located.length; i++) located[i].id: i + 1};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('체험'),
        const SizedBox(height: 8),
        for (final group in groupByExperience(spots)) ...[
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: AppColors.experience.withValues(alpha: 0.1),
                        child: ThemeIcon(
                          group.kind.theme,
                          fallback: icons[group.kind.theme] ?? LucideIcons.anchor,
                          color: AppColors.experience,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(group.kind.title, style: const TextStyle(fontFamily: AppFonts.title, fontWeight: FontWeight.w700, fontSize: 16)),
                      const SizedBox(width: 6),
                      Text('${group.spots.length}곳', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(group.kind.desc, style: const TextStyle(fontSize: 14, color: AppColors.muted)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final spot in group.spots)
                        ActionChip(
                          onPressed: () => onOpen(spot),
                          label: Text.rich(
                            TextSpan(
                              children: [
                                if (numberById.containsKey(spot.id))
                                  TextSpan(
                                    text: '${numberById[spot.id]} ',
                                    style: const TextStyle(color: AppColors.experience, fontWeight: FontWeight.w700),
                                  ),
                                TextSpan(text: spot.title),
                              ],
                            ),
                            style: const TextStyle(fontFamily: AppFonts.body, fontSize: 13),
                          ),
                        ),
                    ],
                  ),
                  TextButton(
                    onPressed: () => onShowAll(group.kind.theme),
                    style: TextButton.styleFrom(foregroundColor: AppColors.ink, padding: EdgeInsets.zero),
                    child: Text('${group.kind.title}만 보기'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        const Text(
          '${Brand.lookOnlyNotice} 체험은 업체·마을이 정한 장소와 시간에만 해요.',
          style: TextStyle(fontSize: 12, color: AppColors.muted),
        ),
      ],
    );
  }
}
