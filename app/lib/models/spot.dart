/// 물놀이 명소 한 곳. 서버 `Spot` 모양(docs/api.md)과 1:1 로 맞춥니다.
class Spot {
  final int id;
  final String title;
  final String category; // 해수욕장 · 해변 · 포구 · 바위 해안 · 용천수 물놀이장 · 계곡 · 물놀이 체험
  final String area; // 제주시 · 서귀포시
  final String address;

  /// 위치. 공공 자료에 좌표가 없으면 둘 다 null 입니다(지도에는 그리지 않음).
  final double? lat;
  final double? lng;
  final String? imageUrl; // 지금은 웹 기준 경로("/photos/gwakji.jpg"). Config.photoUrl 로 완성합니다.
  final String? imageCredit; // 사진 저작자·라이선스. 있으면 상세에서 반드시 표시
  final String? imageSourceUrl;
  final String overview;
  final String oneLiner;
  final List<String> themeTags;
  final String coast; // 섬의 어느 쪽 해안
  final String level; // beginner · intermediate · advanced
  final String depth;
  final List<String> activities;
  final List<String> facilities;
  final String season;
  final List<String> cautions;
  final bool officialBeach; // 지정 해수욕장(개장 때 안전 요원 있음)
  final String phone;
  final String infoUrl;
  final int? searchCount; // 2025년 T map 검색 건수. 순위권 밖이면 null

  // 편의시설: true = 공공 관광 정보에 있다고 적힘, null = 자료에 없음(확인 필요)
  final bool? hasParking;
  final bool? hasToilet;
  final bool? hasShower;
  final bool? hasStore;
  final String amenityNote;

  // 여행 꼬리표(docs/api.md): 누구랑 · 뭐할 때 · 한라산 기준 서쪽/동쪽 · 물
  final List<String> companions; // 부모님과 · 아이랑 · 가족과 · 연인과 · 친구와
  final List<String> purposes; // 드라이브 · 물놀이 · 해수욕 · 산책 · 스노쿨링 · 해녀체험 · 낚시체험 · 카약체험 · 계곡
  final String side; // 서쪽 · 동쪽
  final String? waterType; // 해수 · 담수 · 해수+담수. 드라이브는 null

  const Spot({
    required this.id,
    required this.title,
    this.category = '',
    this.area = '',
    this.address = '',
    this.lat,
    this.lng,
    this.imageUrl,
    this.imageCredit,
    this.imageSourceUrl,
    this.overview = '',
    this.oneLiner = '',
    this.themeTags = const [],
    this.coast = '',
    this.level = 'beginner',
    this.depth = '',
    this.activities = const [],
    this.facilities = const [],
    this.season = '',
    this.cautions = const [],
    this.officialBeach = false,
    this.phone = '',
    this.infoUrl = '',
    this.searchCount,
    this.hasParking,
    this.hasToilet,
    this.hasShower,
    this.hasStore,
    this.amenityNote = '',
    this.companions = const [],
    this.purposes = const [],
    this.side = '',
    this.waterType,
  });

  bool get hasLocation => lat != null && lng != null;

  factory Spot.fromJson(Map<String, dynamic> json) {
    List<String> strings(String key) => ((json[key] ?? const []) as List).cast<String>();
    String text(String key) => (json[key] ?? '') as String;
    return Spot(
      id: json['id'] as int,
      title: json['title'] as String,
      category: text('category'),
      area: text('area'),
      address: text('address'),
      // 서버가 정수(33)로 줄 수도 있어서 num 으로 받아 double 로 바꿉니다.
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      imageUrl: json['image_url'] as String?,
      imageCredit: json['image_credit'] as String?,
      imageSourceUrl: json['image_source_url'] as String?,
      overview: text('overview'),
      oneLiner: text('one_liner'),
      themeTags: strings('theme_tags'),
      coast: text('coast'),
      level: (json['level'] ?? 'beginner') as String,
      depth: text('depth'),
      activities: strings('activities'),
      facilities: strings('facilities'),
      season: text('season'),
      cautions: strings('cautions'),
      officialBeach: (json['official_beach'] ?? false) as bool,
      phone: text('phone'),
      infoUrl: text('info_url'),
      searchCount: json['search_count'] as int?,
      hasParking: json['has_parking'] as bool?,
      hasToilet: json['has_toilet'] as bool?,
      hasShower: json['has_shower'] as bool?,
      hasStore: json['has_store'] as bool?,
      amenityNote: text('amenity_note'),
      // 새로 생긴 칸이라, 아직 바뀌지 않은 서버가 주지 않아도 빈 값으로 받습니다.
      companions: strings('companions'),
      purposes: strings('purposes'),
      side: text('side'),
      waterType: json['water_type'] as String?,
    );
  }
}
