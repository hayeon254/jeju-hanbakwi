import 'spot.dart';

/// 관리자 화면의 명소 한 곳: 명소 칸 + 숨김 여부 · 고친 시각 (docs/api.md 의 AdminSpot).
class AdminSpot {
  final Spot spot;
  final bool hidden;
  final String? updatedAt;

  const AdminSpot({required this.spot, this.hidden = false, this.updatedAt});

  factory AdminSpot.fromJson(Map<String, dynamic> json) => AdminSpot(
        spot: Spot.fromJson(json),
        hidden: (json['hidden'] ?? false) as bool,
        updatedAt: json['updated_at'] as String?,
      );
}

/// GET /admin/spots 의 한 쪽.
class AdminSpotPage {
  final List<AdminSpot> items;
  final int total;
  final int page;
  final int size;

  const AdminSpotPage({required this.items, required this.total, required this.page, required this.size});

  int get lastPage => total == 0 ? 1 : (total + size - 1) ~/ size;

  factory AdminSpotPage.fromJson(Map<String, dynamic> json) => AdminSpotPage(
        items: (json['items'] as List).map((e) => AdminSpot.fromJson(e as Map<String, dynamic>)).toList(),
        total: json['total'] as int,
        page: json['page'] as int,
        size: json['size'] as int,
      );
}

/// GET /meta — 관리자 폼이 이 목록에서만 고르게 합니다(서버도 목록 밖이면 422).
class Meta {
  final List<String> themes;
  final List<String> areas;
  final List<String> categories;
  final List<String> levels;
  final List<String> sides;
  final List<String> companions;
  final List<String> purposes;
  final List<String> waterTypes;

  const Meta({
    required this.themes,
    required this.areas,
    required this.categories,
    required this.levels,
    required this.sides,
    required this.companions,
    required this.purposes,
    required this.waterTypes,
  });

  factory Meta.fromJson(Map<String, dynamic> json) {
    List<String> strings(String key) => ((json[key] ?? const []) as List).cast<String>();
    return Meta(
      themes: strings('themes'),
      areas: strings('areas'),
      categories: strings('categories'),
      levels: strings('levels'),
      sides: strings('sides'),
      companions: strings('companions'),
      purposes: strings('purposes'),
      waterTypes: strings('water_types'),
    );
  }
}
