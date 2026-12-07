import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/spots_controller.dart';
import '../models/spot.dart';
import '../theme.dart';
import '../water.dart';
import '../widgets/spot_card.dart';
import '../widgets/spot_map.dart';
import '../widgets/state_views.dart';
import 'spot_detail_screen.dart';

/// 명소 목록 화면(웹의 /spots). 검색바 · 테마 칩 · 지역 칩 → 카드 목록 ↔ 지도 보기 전환.
/// 조건은 SpotsController 가 들고 있어서 홈에서 고른 테마·검색어가 그대로 이어집니다.
class SpotsScreen extends StatefulWidget {
  const SpotsScreen({super.key});

  @override
  State<SpotsScreen> createState() => _SpotsScreenState();
}

class _SpotsScreenState extends State<SpotsScreen> {
  final _search = TextEditingController();
  bool _showMap = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spots = AppScope.of(context).spots;
    return SafeArea(
      child: ListenableBuilder(
        listenable: spots,
        builder: (context, _) {
          // 홈에서 검색어를 들고 왔으면 검색창에도 같은 글을 보여 줍니다.
          if (_search.text != spots.query) _search.text = spots.query;
          final visible = spots.visible;
          return CenteredBody(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: SearchPill(controller: _search, hint: Brand.searchHint, onSubmitted: spots.setQuery),
                ),
                _ChipRow(
                  children: [
                    for (final theme in themes)
                      ChoiceChip(
                        label: Text(theme),
                        selected: spots.theme == theme,
                        onSelected: (_) => spots.toggleTheme(theme),
                      ),
                  ],
                ),
                _ChipRow(
                  children: [
                    ChoiceChip(label: const Text('전체'), selected: spots.city == null, onSelected: (_) => spots.setCity(null)),
                    for (final city in cities)
                      ChoiceChip(label: Text(city), selected: spots.city == city, onSelected: (_) => spots.setCity(city)),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: spots.theme ?? '물놀이 명소',
                            children: [
                              TextSpan(
                                text: '  ${visible.length}곳',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
                              ),
                            ],
                          ),
                          style: const TextStyle(fontFamily: AppFonts.title, fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                      ),
                      // 목록 ↔ 지도 전환
                      SegmentedButton<bool>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(value: false, icon: Icon(LucideIcons.layoutGrid), label: Text('목록')),
                          ButtonSegment(value: true, icon: Icon(LucideIcons.map), label: Text('지도')),
                        ],
                        selected: {_showMap},
                        onSelectionChanged: (s) => setState(() => _showMap = s.first),
                      ),
                    ],
                  ),
                ),
                Expanded(child: _body(spots)),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _body(SpotsController spots) {
    if (spots.loading && spots.all.isEmpty) return const LoadingView(message: '명소를 불러오는 중이에요');
    if (spots.error != null && spots.all.isEmpty) return ErrorView(message: spots.error!, onRetry: spots.load);
    final visible = spots.visible;
    if (visible.isEmpty) {
      return EmptyView(title: Brand.emptyTitle, hint: Brand.emptyHint, onReset: spots.clearFilters);
    }
    void open(Spot spot) => SpotDetailScreen.open(context, spot: spot);
    if (_showMap) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        child: Column(
          children: [
            Expanded(child: SpotMap(spots: visible, onOpen: open)),
            const SizedBox(height: 8),
            const MapLegend(),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: spots.load,
      child: LayoutBuilder(
        builder: (context, box) {
          // 폰은 2열, 넓은 화면은 3~4열. 카드 높이 = 정사각 사진 + 글 네 줄(SpotCard.textHeight)
          final columns = box.maxWidth >= 900 ? 4 : (box.maxWidth >= 600 ? 3 : 2);
          final cardWidth = (box.maxWidth - 32 - (columns - 1) * 14) / columns;
          final shown = spots.shownSpots; // 20곳씩, "더 보기"로 더
          return CustomScrollView(
            slivers: [
              // "내 위치에서 가까운 순" 단추와 찾는 중 · 실패 안내
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                sliver: SliverToBoxAdapter(
                  child: Wrap(
                    spacing: 10,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      spots.here == null
                          ? OutlinedButton.icon(
                              onPressed: spots.locating ? null : spots.sortByNear,
                              icon: const Icon(Icons.near_me_outlined, size: 18),
                              label: const Text(Brand.nearButton),
                            )
                          : FilledButton.icon(
                              onPressed: spots.clearNear,
                              icon: const Icon(Icons.close, size: 18),
                              label: const Text(Brand.nearOff),
                            ),
                      if (spots.locating) const Text(Brand.nearLoading, style: TextStyle(color: AppColors.muted)),
                      if (spots.locateFailed) const Text(Brand.nearError, style: TextStyle(color: AppColors.alert)),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverGrid.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 20,
                    mainAxisExtent: cardWidth + SpotCard.textHeight,
                  ),
                  itemCount: shown.length,
                  itemBuilder: (context, i) =>
                      SpotCard(spot: shown[i], distanceKm: spots.distanceTo(shown[i]), onTap: () => open(shown[i])),
                ),
              ),
              if (spots.hasMore)
                SliverPadding(
                  padding: const EdgeInsets.only(top: 20),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: OutlinedButton(
                        onPressed: spots.showMore,
                        child: Text('${Brand.moreButton} (${shown.length} / ${visible.length})'),
                      ),
                    ),
                  ),
                ),
              // 맨 아래: 안내용 예시 값이라는 알림과 학습용 표시
              const SliverPadding(
                padding: EdgeInsets.fromLTRB(16, 24, 16, 0),
                sliver: SliverToBoxAdapter(child: Column(children: [NoticeBox(Brand.sampleNotice), LearningFooter()])),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// 칩 가로 스크롤 줄.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: children.length,
        separatorBuilder: (_, _) => const SizedBox(width: 6),
        itemBuilder: (_, i) => Center(child: children[i]),
      ),
    );
  }
}
