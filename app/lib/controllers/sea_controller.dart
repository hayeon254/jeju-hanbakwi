import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/sea.dart';
import 'safe_notifier.dart';

/// 홈 "오늘의 제주 바다" 카드의 상태. 예보를 못 받아도(503) 홈의 다른 칸은 그대로 보입니다.
class SeaController extends ChangeNotifier with SafeNotifier {
  SeaController({required this.api});

  final ApiClient api;

  bool loading = false;
  String? error;
  SeaToday? sea;

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      final result = await api.getSeaToday();
      if (isDisposed) return;
      sea = result;
    } on ApiException catch (e) {
      if (isDisposed) return;
      error = e.message;
    }
    loading = false;
    notifyListeners();
  }
}
