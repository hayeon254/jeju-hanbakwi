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

/// GET /admin/spots 의 한 쪽(커서 방식, docs/api.md). 다음 쪽은 ?cursor=[nextCursor], 끝이면 null.
class AdminSpotPage {
  final List<AdminSpot> items;
  final int total; // 커서와 상관없이 조건에 맞는 전체 개수
  final int size;
  final int? nextCursor;

  const AdminSpotPage({required this.items, required this.total, required this.size, this.nextCursor});

  bool get hasMore => nextCursor != null;

  /// 바꾼 목록으로 새 쪽을 만듭니다(전체 수·다음 커서는 그대로 또는 [total] 로).
  AdminSpotPage withItems(List<AdminSpot> items, {int? total}) =>
      AdminSpotPage(items: items, total: total ?? this.total, size: size, nextCursor: nextCursor);

  /// "더 보기"로 받은 [next] 를 뒤에 붙입니다. 방금 추가한 곳처럼 이미 있는 줄은 두 번 넣지 않습니다.
  AdminSpotPage append(AdminSpotPage next) {
    final have = {for (final s in items) s.spot.id};
    return AdminSpotPage(
      items: [...items, ...next.items.where((s) => !have.contains(s.spot.id))],
      total: next.total,
      size: next.size,
      nextCursor: next.nextCursor,
    );
  }

  factory AdminSpotPage.fromJson(Map<String, dynamic> json) => AdminSpotPage(
        items: (json['items'] as List).map((e) => AdminSpot.fromJson(e as Map<String, dynamic>)).toList(),
        total: json['total'] as int,
        size: json['size'] as int,
        nextCursor: json['next_cursor'] as int?,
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
