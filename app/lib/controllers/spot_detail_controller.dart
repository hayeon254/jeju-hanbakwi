import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/sea.dart';
import '../models/spot.dart';
import '../tide.dart';
import '../water.dart';
import 'safe_notifier.dart';

/// 상세 화면의 상태. 목록에서 누른 카드의 자료([initial])를 먼저 보여 주고, 서버의 최신 값으로 바꿉니다.
class SpotDetailController extends ChangeNotifier with SafeNotifier {
  SpotDetailController({required this.api, required this.spotId, Spot? initial}) : spot = initial;

  final ApiClient api;
  final int spotId;

  Spot? spot;
  bool loading = false;
  String? error;
  bool notFound = false;

  /// 오늘 물때를 볼 앞바다. 물에 들어가지 않는 곳(해안도로·풍경)은 부르지 않아 null 로 남습니다.
  SeaArea? sea;

  /// 바다 예보를 못 받았을 때. 상세 화면은 그대로 보이고 물때 칸만 안내로 바뀝니다.
  bool seaFailed = false;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await api.getSpot(spotId);
      if (isDisposed) return;
      spot = result;
      notFound = false;
    } on ApiException catch (e) {
      if (isDisposed) return;
      // 404 는 "없는 명소", 그 밖은 "불러오기 실패"로 나눠 보여 줍니다.
      notFound = e.isNotFound;
      if (!notFound) error = e.message;
    }
    loading = false;
    notifyListeners();
    final current = spot;
    if (current != null && !isDry(current)) await _loadSea(current);
  }

  Future<void> _loadSea(Spot current) async {
    try {
      final today = await api.getSeaToday();
      if (isDisposed) return;
      sea = seaAreaFor(current, today.areas);
      seaFailed = sea == null;
    } on ApiException {
      if (isDisposed) return;
      seaFailed = true;
    }
    notifyListeners();
  }
}
