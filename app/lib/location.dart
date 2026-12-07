import 'package:geolocator/geolocator.dart';

/// 지금 내 위치(위도, 경도)를 한 번 묻는 함수. 못 받으면 null.
/// 컨트롤러는 이 모양만 알아서, 테스트에서는 가짜 위치를 넣습니다.
typedef Locate = Future<(double, double)?> Function();

/// 폰에게 위치를 한 번 묻습니다(계속 따라다니지 않음). 위치는 화면 안에서만 쓰고 서버로 보내지 않습니다.
/// "가까운 순"에는 대략적인 위치면 충분해 정확도를 낮게 잡습니다(배터리·개인정보 배려).
Future<(double, double)?> deviceLocation() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) return null;
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 10)),
      );
      return (pos.latitude, pos.longitude);
    } catch (_) {
      // 와이파이·기지국 위치를 못 쓰는 곳(실내, 에뮬레이터 등)에서는 시간이 넘을 수 있어, 폰이 마지막으로 안 위치를 씁니다.
      final last = await Geolocator.getLastKnownPosition();
      return last == null ? null : (last.latitude, last.longitude);
    }
  } catch (_) {
    return null; // 시간 초과 · 권한 문제 모두 "위치를 알 수 없음"으로 같게 안내합니다
  }
}
