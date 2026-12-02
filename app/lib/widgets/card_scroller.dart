import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../scroll_math.dart';
import '../theme.dart';

/// 카드를 가로로 넘겨 보는 줄 + 양옆 화살표(웹의 CardScroller). 손가락으로 밀어도 됩니다.
/// 화살표는 더 넘길 곳이 있을 때만 보입니다.
class CardScroller extends StatefulWidget {
  const CardScroller({
    super.key,
    required this.itemCount,
    required this.itemWidth,
    required this.height,
    required this.arrowTop,
    required this.itemBuilder,
    this.gap = 16,
  });

  final int itemCount;
  final double itemWidth;
  final double height;

  /// 화살표 가운데의 높이(카드 사진의 가운데에 맞춥니다).
  final double arrowTop;
  final IndexedWidgetBuilder itemBuilder;
  final double gap;

  @override
  State<CardScroller> createState() => _CardScrollerState();
}

class _CardScrollerState extends State<CardScroller> {
  final _controller = ScrollController();
  var _canPrev = false;
  var _canNext = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_update);
    // 처음 그린 뒤에야 전체 길이를 알 수 있어서, 한 프레임 뒤에 화살표를 정합니다.
    WidgetsBinding.instance.addPostFrameCallback((_) => _update());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _update() {
    if (!mounted || !_controller.hasClients) return;
    final p = _controller.position;
    final edges = scrollEdges(p.pixels, p.maxScrollExtent);
    if (edges.canPrev != _canPrev || edges.canNext != _canNext) {
      setState(() {
        _canPrev = edges.canPrev;
        _canNext = edges.canNext;
      });
    }
  }

  void _move(int direction) {
    final p = _controller.position;
    final target = nextOffset(
      current: p.pixels,
      viewport: p.viewportDimension,
      itemExtent: widget.itemWidth + widget.gap,
      maxExtent: p.maxScrollExtent,
      direction: direction,
    );
    _controller.animateTo(target, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Stack(
        children: [
          // 화면 크기가 바뀌어 한 화면에 보이는 카드 수가 달라지면 화살표를 다시 정합니다.
          NotificationListener<ScrollMetricsNotification>(
            onNotification: (_) {
              WidgetsBinding.instance.addPostFrameCallback((_) => _update());
              return false;
            },
            child: ListView.separated(
              controller: _controller,
              scrollDirection: Axis.horizontal,
              itemCount: widget.itemCount,
              separatorBuilder: (_, _) => SizedBox(width: widget.gap),
              itemBuilder: (context, i) => SizedBox(width: widget.itemWidth, child: widget.itemBuilder(context, i)),
            ),
          ),
          if (_canPrev)
            Positioned(
              left: 4,
              top: widget.arrowTop - 20,
              child: ScrollArrowButton(icon: LucideIcons.chevronLeft, label: '앞 카드 보기', onTap: () => _move(-1)),
            ),
          if (_canNext)
            Positioned(
              right: 4,
              top: widget.arrowTop - 20,
              child: ScrollArrowButton(icon: LucideIcons.chevronRight, label: '다음 카드 보기', onTap: () => _move(1)),
            ),
        ],
      ),
    );
  }
}

/// 흰 동그라미 화살표 버튼. 카드 줄과 홈 카테고리 줄이 함께 씁니다.
class ScrollArrowButton extends StatelessWidget {
  const ScrollArrowButton({super.key, required this.icon, required this.label, required this.onTap, this.size = 40});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: label,
      child: Material(
        color: AppColors.surface.withValues(alpha: 0.95),
        shape: const CircleBorder(side: BorderSide(color: AppColors.line)),
        elevation: 3,
        shadowColor: const Color(0x55000000),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(width: size, height: size, child: Icon(icon, size: size * 0.55, color: AppColors.ink, semanticLabel: label)),
        ),
      ),
    );
  }
}
