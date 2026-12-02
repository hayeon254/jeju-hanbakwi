import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/spot.dart';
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
  }
}
