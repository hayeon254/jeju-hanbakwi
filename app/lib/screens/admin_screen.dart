import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../app_scope.dart';
import '../brand.dart';
import '../config.dart';
import '../controllers/admin_controller.dart';
import '../controllers/login_controller.dart';
import '../models/admin.dart';
import '../theme.dart';
import '../widgets/links.dart';
import '../widgets/state_views.dart';
import 'admin_spot_form_screen.dart';

/// 관리자 화면: 로그인 확인 → (관리자면) 찾기 · 보기 조건 · 목록 · 추가/수정 · 쪽 넘기기. (웹의 /admin 과 같음)
/// 관리자인지는 서버가 정합니다. 관리자가 아니면 서버가 403 을 주고, 여기서는 그 안내만 보여 줍니다.
class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  /// 홈 맨 아래 "관리자 로그인"에서 엽니다.
  static Future<void> open(BuildContext context) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AdminScreen()));

  @override
  Widget build(BuildContext context) {
    final login = AppScope.of(context).login;
    return Scaffold(
      appBar: AppBar(title: const Text(Brand.adminName)),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: login,
          builder: (context, _) {
            if (!login.configured) return const _Padded(child: NoticeBox(Brand.loginNotReady));
            final token = login.token;
            if (token == null) return _LoginGate(login: login);
            // 토큰이 바뀌면(다시 로그인) 목록을 새로 받도록 key 로 묶습니다.
            return _AdminBody(key: ValueKey(token), token: token, login: login);
          },
        ),
      ),
    );
  }
}

class _Padded extends StatelessWidget {
  const _Padded({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.all(16), child: child);
}

/// 로그인 전: 동의 체크 + 구글 로그인 버튼.
class _LoginGate extends StatefulWidget {
  const _LoginGate({required this.login});
  final LoginController login;

  @override
  State<_LoginGate> createState() => _LoginGateState();
}

class _LoginGateState extends State<_LoginGate> {
  bool _agreed = false;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(Brand.adminIntro, style: TextStyle(color: AppColors.muted, height: 1.5)),
        const SizedBox(height: 16),
        const Text(Brand.adminLoginPitch, style: TextStyle(fontWeight: FontWeight.w700)),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _agreed,
          onChanged: (v) => setState(() => _agreed = v ?? false),
          title: const Text(Brand.consentLabel, style: TextStyle(fontSize: 14)),
        ),
        LinkText(Brand.privacyTitle, url: '${Config.webUrl}/privacy', color: AppColors.secondary),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _agreed ? widget.login.signIn : null,
          icon: const Icon(LucideIcons.logIn, size: 18),
          label: const Text(Brand.loginButton),
        ),
        if (!_agreed) ...[
          const SizedBox(height: 6),
          const Text(Brand.consentNeeded, style: TextStyle(fontSize: 12, color: AppColors.muted)),
        ],
      ],
    );
  }
}

/// 로그인 뒤: 관리자 목록. 컨트롤러는 이 화면이 만들고 닫힐 때 정리합니다.
class _AdminBody extends StatefulWidget {
  const _AdminBody({super.key, required this.token, required this.login});
  final String token;
  final LoginController login;

  @override
  State<_AdminBody> createState() => _AdminBodyState();
}

class _AdminBodyState extends State<_AdminBody> {
  late final AdminController _admin = AdminController(api: AppScope.of(context).api, token: widget.token)..load();
  final _search = TextEditingController();

  @override
  void dispose() {
    _admin.dispose();
    _search.dispose();
    super.dispose();
  }

  Future<void> _openForm(AdminSpot? original) async {
    final meta = _admin.meta;
    if (meta == null) return;
    await AdminSpotFormScreen.open(context, original: original?.spot, meta: meta, onSave: _admin.save);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _admin,
      builder: (context, _) {
        final who = Row(
          children: [
            Expanded(child: Text(widget.login.email ?? '', style: const TextStyle(fontWeight: FontWeight.w700))),
            OutlinedButton.icon(onPressed: widget.login.signOut, icon: const Icon(LucideIcons.logOut, size: 16), label: const Text('로그아웃')),
          ],
        );
        switch (_admin.status) {
          case AdminStatus.forbidden:
            return _Padded(child: Column(children: [who, const SizedBox(height: 24), const NoticeBox(Brand.adminForbidden)]));
          case AdminStatus.login:
            return _Padded(child: Column(children: [who, const SizedBox(height: 24), const NoticeBox('로그인 정보가 만료됐어요. 로그아웃한 뒤 다시 로그인해 주세요.')]));
          default:
        }
        final list = _admin.list;
        return RefreshIndicator(
          onRefresh: _admin.load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              who,
              const SizedBox(height: 12),
              TextField(
                controller: _search,
                maxLength: 50,
                textInputAction: TextInputAction.search,
                onSubmitted: _admin.search,
                decoration: InputDecoration(
                  hintText: Brand.adminSearchHint,
                  counterText: '',
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  suffixIcon: IconButton(tooltip: '찾기', icon: const Icon(LucideIcons.arrowRight), onPressed: () => _admin.search(_search.text)),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.pill)),
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  for (final (value, label) in const [(HiddenFilter.all, '모두'), (HiddenFilter.visible, '보이는 곳'), (HiddenFilter.hidden, '숨긴 곳')])
                    ChoiceChip(label: Text(label), selected: _admin.filter == value, onSelected: (_) => _admin.setFilter(value)),
                  FilledButton.icon(
                    onPressed: _admin.meta == null ? null : () => _openForm(null),
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: const Text('명소 추가'),
                  ),
                ],
              ),
              if (_admin.error != null && _admin.status == AdminStatus.ready) ...[
                const SizedBox(height: 8),
                Text(_admin.error!, style: const TextStyle(color: AppColors.alert)),
              ],
              const SizedBox(height: 12),
              ..._listPart(list),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _listPart(AdminSpotPage? list) {
    if (_admin.status == AdminStatus.loading) return const [SizedBox(height: 200, child: LoadingView(message: '명소를 불러오는 중이에요'))];
    if (_admin.status == AdminStatus.error) {
      return [ErrorView(title: Brand.adminErrorTitle, message: _admin.error ?? '', onRetry: _admin.load)];
    }
    if (list == null || list.items.isEmpty) return const [EmptyView(title: Brand.adminEmptyTitle, hint: Brand.adminEmptyHint)];
    return [
      Text(_admin.query.isEmpty ? '전체 ${list.total}곳' : '"${_admin.query}" 찾은 결과 ${list.total}곳',
          style: const TextStyle(fontSize: 13, color: AppColors.muted)),
      const SizedBox(height: 8),
      for (final item in list.items) _AdminSpotTile(item: item, busy: _admin.busyId == item.spot.id, onEdit: () => _openForm(item), onSetHidden: _admin.setHidden),
      if (list.lastPage > 1)
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(onPressed: _admin.page > 1 ? () => _admin.goPage(_admin.page - 1) : null, child: const Text('이전')),
            Text('${_admin.page} / ${list.lastPage}'),
            TextButton(onPressed: _admin.page < list.lastPage ? () => _admin.goPage(_admin.page + 1) : null, child: const Text('다음')),
          ],
        ),
    ];
  }
}

/// 목록 한 줄: 번호·이름·숨김 표시 / 분류·지역·쪽·주소 / 고치기 · 숨기기(다시 보이기)
class _AdminSpotTile extends StatelessWidget {
  const _AdminSpotTile({required this.item, required this.busy, required this.onEdit, required this.onSetHidden});
  final AdminSpot item;
  final bool busy;
  final VoidCallback onEdit;
  final void Function(AdminSpot, bool) onSetHidden;

  @override
  Widget build(BuildContext context) {
    final s = item.spot;
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: item.hidden ? AppColors.sand : AppColors.surface,
        border: Border.all(color: AppColors.line),
        borderRadius: BorderRadius.circular(AppRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('${s.id}번 ', style: const TextStyle(fontSize: 12, color: AppColors.muted)),
              Flexible(child: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w700))),
              if (item.hidden) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(AppRadius.pill)),
                  child: const Text('숨김', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ],
            ],
          ),
          const SizedBox(height: 2),
          Text(
            [s.category, s.area, if (s.side.isNotEmpty) s.side, if (s.address.isNotEmpty) s.address].join(' · '),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, color: AppColors.muted),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(onPressed: onEdit, child: const Text('고치기')),
              const SizedBox(width: 8),
              item.hidden
                  ? FilledButton(onPressed: busy ? null : () => onSetHidden(item, false), child: Text(busy ? '바꾸는 중…' : '다시 보이기'))
                  : OutlinedButton(
                      onPressed: busy ? null : () => onSetHidden(item, true),
                      style: OutlinedButton.styleFrom(foregroundColor: AppColors.alert, side: const BorderSide(color: AppColors.alert)),
                      child: Text(busy ? '바꾸는 중…' : '숨기기'),
                    ),
            ],
          ),
        ],
      ),
    );
  }
}
