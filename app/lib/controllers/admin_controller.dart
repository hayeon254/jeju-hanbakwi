import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/admin.dart';
import '../models/spot.dart';
import '../spot_form.dart';
import 'safe_notifier.dart';

/// loading 불러오는 중 · ready 목록 있음 · forbidden 관리자 아님(403) · login 다시 로그인(401) · error 서버 오류
enum AdminStatus { loading, ready, forbidden, login, error }

/// 보기 조건: 모두 · 보이는 곳 · 숨긴 곳 (서버 쿼리 hidden 의 null · false · true)
enum HiddenFilter { all, visible, hidden }

/// 관리자 명소 목록의 상태: 찾을 말 · 보기 조건 · 더 보기(커서) · 숨기기/다시 보이기 · 추가/수정 저장.
/// 관리자인지(403)도 여기서 알게 됩니다. 화면은 [status] 만 보고 무엇을 그릴지 정합니다.
class AdminController extends ChangeNotifier with SafeNotifier {
  AdminController({required this.api, required this.token});

  final ApiClient api;
  final String token;
  static const int pageSize = 20;

  AdminStatus status = AdminStatus.loading;
  AdminSpotPage? list;
  String? error; // 목록 오류 또는 숨기기 실패 안내
  String query = '';
  HiddenFilter filter = HiddenFilter.all;
  bool loadingMore = false; // "더 보기" 받는 중
  int? busyId; // 지금 숨기기/다시 보이기 요청 중인 명소
  Meta? meta;
  int _request = 0; // 빨리 여러 번 찾을 때 늦게 온 옛 응답(첫 쪽·더 보기)이 새 목록을 덮지 않게 번호를 붙입니다

  bool? get _hiddenQuery => switch (filter) { HiddenFilter.all => null, HiddenFilter.visible => false, HiddenFilter.hidden => true };

  Future<void> load() async {
    final mine = ++_request;
    status = AdminStatus.loading;
    loadingMore = false;
    error = null;
    notifyListeners();
    if (meta == null) {
      try {
        meta = await api.getMeta(); // 폼 선택지. 못 받아도 목록은 보여 주고 "명소 추가"만 막습니다
      } on ApiException catch (_) {}
    }
    try {
      final result = await api.getAdminSpots(token, q: query, hidden: _hiddenQuery, size: pageSize);
      if (isDisposed || mine != _request) return;
      list = result;
      status = AdminStatus.ready;
    } on ApiException catch (e) {
      if (isDisposed || mine != _request) return;
      error = e.message;
      status = switch (e.statusCode) { 403 => AdminStatus.forbidden, 401 => AdminStatus.login, _ => AdminStatus.error };
    }
    notifyListeners();
  }

  Future<void> search(String text) {
    query = text.trim();
    return load();
  }

  Future<void> setFilter(HiddenFilter value) {
    filter = value;
    return load();
  }

  /// 다음 쪽(nextCursor 부터)을 받아 목록 뒤에 붙입니다. 쪽 번호로 건너뛰지 않아, 그 사이 명소가 더해지거나 숨겨져도 겹치거나 빠지지 않습니다.
  Future<void> loadMore() async {
    final old = list;
    final cursor = old?.nextCursor;
    if (old == null || cursor == null || loadingMore) return;
    final mine = _request;
    loadingMore = true;
    error = null;
    notifyListeners();
    try {
      final next = await api.getAdminSpots(token, q: query, hidden: _hiddenQuery, cursor: cursor, size: pageSize);
      if (isDisposed || mine != _request) return; // 그 사이 찾을 말이 바뀜 → 새 첫 쪽을 쓰므로 버림
      list = list!.append(next);
    } on ApiException catch (e) {
      if (isDisposed || mine != _request) return;
      error = e.message;
    }
    loadingMore = false;
    notifyListeners();
  }

  /// 그 줄만 응답 값으로 바꿉니다. "보이는 곳"에서 숨겨도 줄이 바로 사라지지 않아, 잘못 눌렀을 때 그 자리에서 되돌릴 수 있습니다.
  void _replace(AdminSpot spot) {
    final old = list;
    if (old == null) return;
    list = old.withItems([for (final s in old.items) s.spot.id == spot.spot.id ? spot : s]);
  }

  Future<void> setHidden(AdminSpot spot, bool hidden) async {
    busyId = spot.spot.id;
    error = null;
    notifyListeners();
    try {
      _replace(await api.updateAdminSpot(token, spot.spot.id, {'hidden': hidden}));
    } on ApiException catch (e) {
      error = e.message;
    }
    busyId = null;
    notifyListeners();
  }

  /// 추가([original] 이 null) 또는 수정. 문제가 있으면 안내 글, 성공하면 null.
  Future<String?> save(Spot? original, SpotForm form) async {
    final problem = form.validate();
    if (problem != null) return problem;
    final body = original == null ? form.toBody() : form.patchBody(original);
    if (body.isEmpty) return '바뀐 내용이 없어요.';
    try {
      if (original == null) {
        final added = await api.createAdminSpot(token, body);
        final old = list;
        // 방금 넣은 곳을 맨 위에 보여 줍니다.
        if (old != null) list = old.withItems([added, ...old.items], total: old.total + 1);
      } else {
        _replace(await api.updateAdminSpot(token, original.id, body));
      }
    } on ApiException catch (e) {
      return e.message;
    }
    notifyListeners();
    return null;
  }
}
