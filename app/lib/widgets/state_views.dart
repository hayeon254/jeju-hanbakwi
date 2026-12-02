import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../brand.dart';
import '../theme.dart';

/// 불러오는 중.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            if (message != null) ...[
              const SizedBox(height: 16),
              Text(message!, style: const TextStyle(color: AppColors.muted)),
            ],
          ],
        ),
      ),
    );
  }
}

/// 불러오기 실패. 서버가 꺼져 있어도 앱이 죽지 않고 이 안내와 "다시 시도" 버튼을 보여 줍니다.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, this.title = Brand.errorTitle, required this.message, required this.onRetry});
  final String title;
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.cloudOff, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
            const SizedBox(height: 16),
            FilledButton(onPressed: onRetry, child: const Text('다시 시도')),
          ],
        ),
      ),
    );
  }
}

/// 결과가 없을 때. [onReset] 을 주면 "조건 지우기" 버튼이 붙습니다.
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.title, this.hint, this.onReset});
  final String title;
  final String? hint;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.searchX, size: 48, color: AppColors.muted),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (hint != null) ...[
              const SizedBox(height: 4),
              Text(hint!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
            ],
            if (onReset != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(onPressed: onReset, child: const Text('조건 지우기')),
            ],
          ],
        ),
      ),
    );
  }
}

/// 넓은 화면(태블릿·웹)에서 내용이 너무 퍼지지 않게 가운데로 모아 줍니다.
class CenteredBody extends StatelessWidget {
  const CenteredBody({super.key, required this.child, this.maxWidth = 1100});
  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: maxWidth), child: child),
    );
  }
}

/// 회색 안내 상자 (안내용 예시 값이라는 알림 등).
class NoticeBox extends StatelessWidget {
  const NoticeBox(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.muted, height: 1.5)),
    );
  }
}

/// 모든 화면 맨 아래의 작은 글씨 "학습용 결과물(공식 안내 아님)".
class LearningFooter extends StatelessWidget {
  const LearningFooter({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Text(Brand.learningNotice, style: TextStyle(fontSize: 11, color: AppColors.muted)),
      ),
    );
  }
}

/// 칸 제목. [onMore] 를 주면 오른쪽에 "›" 버튼이 붙습니다(웹의 "전체 보기 ›").
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.onMore, this.moreLabel = '전체 보기'});
  final String title;
  final VoidCallback? onMore;
  final String moreLabel;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: const TextStyle(fontFamily: AppFonts.title, fontSize: 20, fontWeight: FontWeight.w700)),
        ),
        if (onMore != null)
          TextButton(
            onPressed: onMore,
            style: TextButton.styleFrom(foregroundColor: AppColors.ink),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text(moreLabel), const Icon(LucideIcons.chevronRight, size: 20)],
            ),
          ),
      ],
    );
  }
}

/// 알약 모양 검색바. 입력 후 키보드의 확인을 누르면 [onSubmitted] 가 불립니다.
class SearchPill extends StatelessWidget {
  const SearchPill({super.key, required this.controller, required this.hint, required this.onSubmitted});
  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onSubmitted;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textInputAction: TextInputAction.search,
      onSubmitted: onSubmitted,
      decoration: InputDecoration(
        hintText: hint,
        // 고운돋움은 글자 폭이 넓어 안내 문구가 잘리지 않게 조금 작게(웹 검색창 안내 글자와 비슷한 크기)
        hintStyle: const TextStyle(fontSize: 14, color: AppColors.muted),
        prefixIcon: const Icon(LucideIcons.search),
        suffixIcon: IconButton(
          tooltip: '검색',
          icon: const Icon(LucideIcons.arrowRight),
          onPressed: () => onSubmitted(controller.text),
        ),
      ),
    );
  }
}
