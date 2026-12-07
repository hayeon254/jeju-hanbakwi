// 관리자 명소 폼의 계산(화면 없이 테스트합니다): 빈 폼 · 명소 → 폼 · 폼 → 서버로 보낼 본문 · 입력 확인.
// 웹의 web/src/lib/spotForm.ts 와 같은 규칙입니다. 바꿀 때는 둘 다 고치세요.

import 'dart:convert';

import 'models/spot.dart';

/// 편의시설 칸: (서버 이름, 화면 이름). 체크 = 있음(true), 비우면 확인 필요(null).
const amenityFields = [
  ('has_parking', '주차장'),
  ('has_toilet', '화장실'),
  ('has_shower', '샤워시설'),
  ('has_store', '편의점·매점'),
];

final _photoPath = RegExp(r'^/photos/[\w-]+(/[\w-]+)*\.(jpg|jpeg|png|webp)$');
final _httpsUrl = RegExp(r'^https://\S+$');

/// 입력 상자에 맞게 글자로 들고 있다가, 보낼 때 서버 모양(docs/api.md 의 POST·PATCH /admin/spots)으로 바꿉니다.
class SpotForm {
  String title = '';
  String category = '';
  String area = '';
  String side = '';
  String address = '';
  String lat = '';
  String lng = '';
  String oneLiner = '';
  String overview = '';
  String level = 'beginner';
  bool officialBeach = false;
  List<String> themeTags = [];
  List<String> companions = [];
  List<String> purposes = [];
  String waterType = ''; // '' = 물에 들어가지 않는 곳(null)
  Set<String> amenities = {}; // 있음으로 체크한 편의시설(서버 이름)
  String amenityNote = '';
  String imageUrl = '';
  String imageCredit = '';
  String imageSourceUrl = '';

  SpotForm();

  factory SpotForm.fromSpot(Spot s) => SpotForm()
    ..title = s.title
    ..category = s.category
    ..area = s.area
    ..side = s.side
    ..address = s.address
    ..lat = s.lat?.toString() ?? ''
    ..lng = s.lng?.toString() ?? ''
    ..oneLiner = s.oneLiner
    ..overview = s.overview
    ..level = s.level
    ..officialBeach = s.officialBeach
    ..themeTags = [...s.themeTags]
    ..companions = [...s.companions]
    ..purposes = [...s.purposes]
    ..waterType = s.waterType ?? ''
    ..amenities = {
      if (s.hasParking == true) 'has_parking',
      if (s.hasToilet == true) 'has_toilet',
      if (s.hasShower == true) 'has_shower',
      if (s.hasStore == true) 'has_store',
    }
    ..amenityNote = s.amenityNote
    ..imageUrl = s.imageUrl ?? ''
    ..imageCredit = s.imageCredit ?? ''
    ..imageSourceUrl = s.imageSourceUrl ?? '';

  static String? _orNull(String text) => text.trim().isEmpty ? null : text.trim();
  static double? _number(String text) => text.trim().isEmpty ? null : double.tryParse(text.trim());

  /// 서버로 보낼 전체 본문. 빈 칸은 서버가 "없음"으로 알아듣는 값(null · 빈 글자)으로 바꿉니다.
  Map<String, Object?> toBody() => {
        'title': title.trim(),
        'category': category,
        'area': area,
        'side': side,
        'address': address.trim(),
        'lat': _number(lat),
        'lng': _number(lng),
        'one_liner': oneLiner.trim(),
        'overview': overview.trim(),
        'level': level,
        'official_beach': officialBeach,
        'theme_tags': themeTags,
        'companions': companions,
        'purposes': purposes,
        'water_type': waterType.isEmpty ? null : waterType,
        for (final (key, _) in amenityFields) key: amenities.contains(key) ? true : null,
        'amenity_note': amenityNote.trim(),
        'image_url': _orNull(imageUrl),
        'image_credit': _orNull(imageCredit),
        'image_source_url': _orNull(imageSourceUrl),
      };

  /// 수정할 때는 바뀐 칸만 보냅니다. 다른 사람이 그사이 고친 칸을 덮어쓰지 않게 하려는 것입니다.
  Map<String, Object?> patchBody(Spot original) {
    final before = SpotForm.fromSpot(original).toBody();
    return Map.fromEntries(toBody().entries.where((e) => jsonEncode(e.value) != jsonEncode(before[e.key])));
  }

  /// 지도에서 고른 점을 위도·경도 칸에 넣습니다. 소수 4자리(약 10m)면 명소 위치로 충분합니다.
  void pick(double latitude, double longitude) {
    lat = latitude.toStringAsFixed(4);
    lng = longitude.toStringAsFixed(4);
  }

  /// 위도·경도 칸 → 지도에 찍을 점. 비었거나 숫자가 아니면 null(점을 찍지 않음).
  (double, double)? get point {
    final la = _number(lat), ln = _number(lng);
    return la == null || ln == null ? null : (la, ln);
  }

  /// 보내기 전에 화면에서 먼저 확인합니다. 문제가 없으면 null. (같은 검사를 서버도 합니다)
  String? validate() {
    if (title.trim().isEmpty) return '이름을 적어 주세요.';
    if (category.isEmpty) return '분류를 골라 주세요.';
    if (area.isEmpty) return '제주시·서귀포시를 골라 주세요.';
    if (side.isEmpty) return '서쪽·동쪽을 골라 주세요.';
    final hasLat = lat.trim().isNotEmpty, hasLng = lng.trim().isNotEmpty;
    if (hasLat != hasLng) return '위도와 경도는 함께 적거나 함께 비워 주세요.';
    final la = _number(lat), ln = _number(lng);
    if (hasLat && (la == null || la < 32.5 || la > 34.5)) return '위도는 제주 근처(32.5~34.5)여야 해요.';
    if (hasLng && (ln == null || ln < 125.5 || ln > 127.5)) return '경도는 제주 근처(125.5~127.5)여야 해요.';
    final photo = imageUrl.trim();
    if (photo.isNotEmpty && !_httpsUrl.hasMatch(photo) && !_photoPath.hasMatch(photo)) {
      return '사진 주소는 https:// 로 시작하거나 /photos/파일.jpg 모양이어야 해요.';
    }
    final source = imageSourceUrl.trim();
    if (source.isNotEmpty && !source.startsWith('https://')) return '사진 출처 주소는 https:// 로 시작해야 해요.';
    return null;
  }
}

/// 목록 칸(꼬리표)에서 하나를 넣거나 뺍니다.
List<String> toggled(List<String> list, String item) =>
    list.contains(item) ? list.where((x) => x != item).toList() : [...list, item];
