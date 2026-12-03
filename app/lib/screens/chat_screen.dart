import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../controllers/chat_controller.dart';
import '../models/chat.dart';
import '../models/spot.dart';
import '../tags.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/state_views.dart';
import '../widgets/trip_tags.dart';
import 'spot_detail_screen.dart';

/// 윤슬 도우미(웹의 /chat). 말풍선 목록 + 추천 명소 카드 + 아래 입력 칸.
/// 상태와 서버 부르기는 ChatController 가 맡고, 여기서는 그리기만 합니다.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  ChatController? _controller;
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _controller ??= ChatController(api: AppScope.of(context).api)..addListener(_scrollToEnd);
  }

  @override
  void dispose() {
    _controller?.dispose();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// 새 말풍선이 생기면 맨 아래로 내려 보여 줍니다.
  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 250), curve: Curves.easeOut);
      }
    });
  }

  void _submit(String text) {
    final c = _controller!;
    if (c.loading) return;
    c.send(text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final c = _controller!;
    return SafeArea(
      child: CenteredBody(
        maxWidth: 900,
        child: ListenableBuilder(
          listenable: c,
          builder: (context, _) => Column(
            children: [
              Expanded(
                child: ListView(
                  controller: _scroll,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  children: [
                    const Text(Brand.chatName, style: TextStyle(fontFamily: AppFonts.title, fontSize: 26, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    const Text(Brand.chatIntro, style: TextStyle(color: AppColors.muted)),
                    const SizedBox(height: 12),
                    _KeyBar(controller: c),
                    const SizedBox(height: 16),
                    if (c.turns.isEmpty) _Suggestions(onTap: _submit),
                    for (final turn in c.turns) _Bubble(turn: turn),
                    if (c.loading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Row(children: [_BotIcon(), SizedBox(width: 8), Text('답을 찾고 있어요…', style: TextStyle(color: AppColors.muted))]),
                      ),
                    if (c.error != null) _ErrorBox(message: c.error!, onRetry: c.retry),
                    const SizedBox(height: 8),
                    const NoticeBox(Brand.chatNotice),
                  ],
                ),
              ),
              _InputBar(controller: _input, loading: c.loading, onSubmit: _submit),
            ],
          ),
        ),
      ),
    );
  }
}

/// 위쪽 "내 Gemini 키" 막대: 저장한 키(앞뒤 4자만) · 넣기 · 지우기. 앱에는 로그인이 없어 키로만 AI 를 씁니다.
class _KeyBar extends StatefulWidget {
  const _KeyBar({required this.controller});
  final ChatController controller;

  @override
  State<_KeyBar> createState() => _KeyBarState();
}

class _KeyBarState extends State<_KeyBar> {
  final _draft = TextEditingController();
  bool _open = false;
  String? _message;

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final error = await widget.controller.saveKey(_draft.text);
    if (!mounted) return;
    setState(() {
      _message = error ?? '저장했어요. 다음 질문부터 내 키로 물어봐요.';
      if (error == null) _draft.clear(); // 넣은 키를 입력 칸에 남겨 두지 않습니다
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(border: Border.all(color: AppColors.line), borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  c.hasKey ? '내 Gemini 키로 AI 답변 중' : Brand.chatKeyPitch,
                  style: TextStyle(fontWeight: c.hasKey ? FontWeight.w700 : FontWeight.w400, color: c.hasKey ? AppColors.primary : AppColors.muted),
                ),
              ),
              TextButton.icon(
                onPressed: () => setState(() => _open = !_open),
                icon: const Icon(LucideIcons.keyRound, size: 16),
                label: Text(c.maskedKey == null ? Brand.chatKeyTitle : '${Brand.chatKeyTitle} (${c.maskedKey})'),
              ),
            ],
          ),
          if (_open) ...[
            const Divider(),
            const Text(Brand.chatKeyHelp, style: TextStyle(fontSize: 13, color: AppColors.muted)),
            TextButton(
              onPressed: () => openLink(context, Brand.chatKeyLink),
              style: TextButton.styleFrom(padding: EdgeInsets.zero, alignment: Alignment.centerLeft),
              child: const Text('키 받으러 가기'),
            ),
            if (c.hasKey)
              Row(
                children: [
                  Text('저장한 키 ${c.maskedKey}'),
                  TextButton(
                    onPressed: () async {
                      await c.clearKey();
                      if (mounted) setState(() => _message = '이 폰에서 키를 지웠어요.');
                    },
                    child: const Text('지우기'),
                  ),
                ],
              )
            else
              Row(
                children: [
                  Expanded(
                    // obscureText: 옆 사람이 화면으로 키를 보지 않게 가립니다
                    child: TextField(
                      controller: _draft,
                      obscureText: true,
                      autocorrect: false,
                      enableSuggestions: false,
                      decoration: const InputDecoration(hintText: 'AI Studio 에서 받은 키 붙여 넣기', isDense: true),
                      onSubmitted: (_) => _save(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: _save, child: const Text('저장')),
                ],
              ),
            if (_message != null)
              Padding(padding: const EdgeInsets.only(top: 6), child: Text(_message!, style: const TextStyle(fontSize: 13, color: AppColors.muted))),
          ],
        ],
      ),
    );
  }
}

class _BotIcon extends StatelessWidget {
  const _BotIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: const BoxDecoration(color: AppColors.seaPale, shape: BoxShape.circle),
      child: const Icon(LucideIcons.bot, size: 20, color: AppColors.primary, semanticLabel: Brand.chatName),
    );
  }
}

/// 처음 화면(대화 없음): 눌러서 바로 물어볼 수 있는 예시 질문
class _Suggestions extends StatelessWidget {
  const _Suggestions({required this.onTap});
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('무엇이 궁금하세요? 아래를 눌러 바로 물어볼 수도 있어요.', style: TextStyle(color: AppColors.muted)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final q in Brand.chatSuggestions) ActionChip(label: Text(q), onPressed: () => onTap(q)),
          ],
        ),
      ],
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.turn});
  final ChatTurn turn;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width * 0.8;
    if (turn.isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          constraints: BoxConstraints(maxWidth: maxWidth),
          margin: const EdgeInsets.symmetric(vertical: 6),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.card)),
          child: Text(turn.text, style: const TextStyle(color: Colors.white)),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _BotIcon(),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 서버가 정해 둔 낱말로 알아들은 조건. 내가 말한 게 제대로 잡혔는지 바로 보이게 합니다.
                if (turn.conditions.isNotEmpty) ...[
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('알아들은 조건', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                      for (final tag in turn.conditions) TagPill(hashtag(tag), strong: true, small: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(AppRadius.card)),
                  child: Text(turn.text),
                ),
                if (turn.mode == 'rule')
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('${Brand.chatRuleBadge} · ${Brand.chatRuleHint}', style: TextStyle(fontSize: 12, color: AppColors.muted)),
                  ),
                // 서버 안내: 키를 넣어 주세요 · 넣은 키를 쓸 수 없어요 등
                if (turn.notice != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(turn.notice!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondary)),
                  ),
                for (final spot in turn.spots) _SpotLink(spot: spot),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 추천 명소 한 곳: 누르면 상세 화면으로
class _SpotLink extends StatelessWidget {
  const _SpotLink({required this.spot});
  final Spot spot;

  @override
  Widget build(BuildContext context) {
    final tags = cardHashtags(spot);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: InkWell(
        onTap: () => SpotDetailScreen.open(context, spot: spot),
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.line),
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(LucideIcons.mapPin, size: 18, color: AppColors.secondary),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(spot.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                    Text(placeLabel(spot), style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    Text(spot.oneLiner, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                    if (tags.isNotEmpty)
                      Text(tags.join(' '), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondary)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 서버가 꺼져 있거나 오류일 때. 질문은 남아 있고, 다시 보낼 수 있습니다.
class _ErrorBox extends StatelessWidget {
  const _ErrorBox({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.4)),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(Brand.chatErrorTitle, style: TextStyle(fontWeight: FontWeight.w700)),
          Text(message, style: const TextStyle(color: AppColors.muted)),
          TextButton.icon(onPressed: onRetry, icon: const Icon(LucideIcons.rotateCcw, size: 16), label: const Text('다시 보내기')),
        ],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({required this.controller, required this.loading, required this.onSubmit});
  final TextEditingController controller;
  final bool loading;
  final ValueChanged<String> onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      decoration: const BoxDecoration(color: AppColors.surface, border: Border(top: BorderSide(color: AppColors.line))),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              maxLength: maxChatText,
              textInputAction: TextInputAction.send,
              onSubmitted: onSubmit,
              decoration: const InputDecoration(hintText: Brand.chatPlaceholder, counterText: '', isDense: true),
            ),
          ),
          const SizedBox(width: 8),
          ListenableBuilder(
            listenable: controller,
            builder: (context, _) => FilledButton.icon(
              onPressed: loading || controller.text.trim().isEmpty ? null : () => onSubmit(controller.text),
              icon: const Icon(LucideIcons.send, size: 16),
              label: const Text('보내기'),
            ),
          ),
        ],
      ),
    );
  }
}
