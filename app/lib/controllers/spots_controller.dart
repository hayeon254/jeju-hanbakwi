import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/spot.dart';
import '../water.dart';
import 'safe_notifier.dart';

/// 명소 전체와 "명소" 탭의 조건(지역·테마·검색어).
/// 홈과 명소 탭이 같은 목록을 쓰므로 앱에 하나만 만들어 AppScope 로 나눠 씁니다.
/// 목록은 한 번 받아 두고, 조건이 바뀌면 서버를 다시 부르지 않고 [filterSpots] 로 거릅니다.
class SpotsController extends ChangeNotifier with SafeNotifier {
  SpotsController({required this.api});

  final ApiClient api;

  bool loading = false;
  String? error;
  List<Spot> all = [];

  String? city;
  String? theme;
  String query = '';

  /// 카드 목록은 한 번에 이만큼만 그리고, "더 보기"를 누를 때마다 이만큼 더 보여 줍니다(웹과 같음).
  static const int listStep = 20;

  /// 지금 카드로 보여 주는 개수. 조건이 바뀌면 다시 [listStep] 부터.
  int shown = listStep;

  /// 지금 조건에 맞는 명소(지도는 이것을 모두 그립니다).
  List<Spot> get visible => filterSpots(all, city: city, theme: theme, query: query);

  /// 카드 목록에 그릴 명소: [visible] 의 앞 [shown] 곳.
  List<Spot> get shownSpots => visible.take(shown).toList();

  /// 아직 안 보여 준 명소가 남았는지.
  bool get hasMore => visible.length > shown;

  /// "더 보기": 20곳 더. 명소는 이미 다 받아 두어 서버를 다시 부르지 않습니다.
  void showMore() {
    final total = visible.length;
    shown = shown + listStep > total ? total : shown + listStep;
    notifyListeners();
  }

  /// 홈 "많이 찾는 곳" 10곳.
  List<Spot> get popular => byPopularity(all).take(10).toList();

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final spots = await api.getSpots();
      if (isDisposed) return;
      all = spots;
    } on ApiException catch (e) {
      if (isDisposed) return;
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }

  /// 홈에서 테마·검색어로 넘어올 때: 앞의 조건을 모두 지우고 새 조건만 겁니다.
  void showOnly({String? theme, String query = ''}) {
    city = null;
    this.theme = theme;
    this.query = query.trim();
    shown = listStep;
    notifyListeners();
  }

  void setCity(String? value) {
    city = value;
    shown = listStep;
    notifyListeners();
  }

  /// 고른 테마를 다시 누르면 풉니다(웹의 칩과 같음).
  void toggleTheme(String value) {
    theme = theme == value ? null : value;
    shown = listStep;
    notifyListeners();
  }

  void setQuery(String value) {
    query = value.trim();
    shown = listStep;
    notifyListeners();
  }

  void clearFilters() => showOnly();
}
