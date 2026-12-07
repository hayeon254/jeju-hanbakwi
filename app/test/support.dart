import 'package:jeju_hanbakwi/api/api_client.dart';
import 'package:jeju_hanbakwi/models/admin.dart';
import 'package:jeju_hanbakwi/models/chat.dart';
import 'package:jeju_hanbakwi/models/sea.dart';
import 'package:jeju_hanbakwi/models/spot.dart';

/// 테스트용 명소 JSON (docs/api.md 의 Spot 모양). 필요한 칸만 [extra] 로 바꿉니다.
Map<String, dynamic> spotJson({int id = 1, String title = '곽지해수욕장', Map<String, dynamic> extra = const {}}) => {
      'id': id,
      'title': title,
      'category': '해수욕장',
      'area': '제주시',
      'address': '제주특별자치도 제주시 애월읍 곽지리',
      'lat': 33.4505,
      'lng': 126.3048,
      'image_url': null,
      'image_credit': null,
      'image_source_url': null,
      'overview': '긴 소개 글',
      'one_liner': '한 줄 소개',
      'theme_tags': ['해수욕'],
      'indoor': false,
      'coast': '서쪽 해안',
      'level': 'beginner',
      'depth': '0.5~2m',
      'activities': ['해수욕'],
      'facilities': ['주차장'],
      'season': '7~8월',
      'cautions': ['안전 요원이 없는 시간에는 들어가지 마세요'],
      'official_beach': true,
      'phone': '064-728-3989',
      'info_url': 'https://example.com/info',
      'search_count': null,
      'has_parking': true,
      'has_toilet': null,
      'has_shower': null,
      'has_store': null,
      'amenity_note': '',
      'water_type': '해수', // 물에 들어가는 곳(바닷물). 드라이브·바다 풍경은 extra 로 null 을 넣습니다
      ...extra,
    };

Spot spotOf({int id = 1, String title = '곽지해수욕장', Map<String, dynamic> extra = const {}}) =>
    Spot.fromJson(spotJson(id: id, title: title, extra: extra));

Map<String, dynamic> seaJson() => {
      'updated_at': '2026-12-01T16:15',
      'source': 'Open-Meteo 날씨·해양 예보 (참고용)',
      'areas': [
        {
          'area': '제주시 앞바다',
          'weather': {'label': '맑음', 'icon': 'sun', 'temp': 16.1},
          'wind': {'speed': 2.6, 'gust': 5.1, 'direction': '북', 'level': '약함'},
          'wave': {'height': 0.6, 'period': 5.2, 'level': '보통'},
          'tides': [
            {'time': '04:00', 'type': '만조', 'height': 0.4},
            {'time': '10:00', 'type': '간조', 'height': -0.75},
          ],
          'advice': '잔잔한 편이에요. 그래도 구명조끼는 꼭 챙기세요.',
        },
      ],
    };

/// 서버 없이 화면·컨트롤러를 시험하기 위한 가짜 ApiClient.
class FakeApi extends ApiClient {
  FakeApi({this.spots = const [], this.failSpots = false, this.failSea = false, this.missingIds = const {}})
      : super(baseUrl: 'http://fake');

  final List<Spot> spots;
  bool failSpots;
  bool failSea;
  final Set<int> missingIds; // getSpot 에서 404 를 줄 번호
  int spotCalls = 0;

  @override
  Future<List<Spot>> getSpots() async {
    spotCalls++;
    if (failSpots) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    return spots;
  }

  @override
  Future<Spot> getSpot(int id) async {
    if (missingIds.contains(id)) throw const ApiException('관광지를 찾을 수 없어요.', statusCode: 404);
    if (failSpots) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    return spots.firstWhere((s) => s.id == id);
  }

  /// 챗봇: [failChat] 이면 서버에 닿지 못한 척, 아니면 받은 대화를 기록하고 첫 명소를 추천합니다.
  bool failChat = false;
  final List<List<Map<String, String>>> chatCalls = [];
  final List<String?> chatKeys = []; // 질문마다 보낸 본인 키(없으면 null)

  @override
  Future<ChatReply> postChat(List<Map<String, String>> messages, {String? userKey}) async {
    chatCalls.add(messages);
    chatKeys.add(userKey);
    if (failChat) throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    return ChatReply(
      mode: 'rule',
      reply: '#연인과 #드라이브 #서쪽 조건으로 찾은 곳이에요.',
      conditions: const ['연인과', '드라이브', '서쪽'],
      spots: spots.take(1).toList(),
    );
  }

  // ---- 관리자: 토큰이 'admin-token' 이면 관리자, 다른 토큰이면 403 (서버의 문지기 흉내)
  final Set<int> hiddenIds = {};
  final List<Map<String, Object?>> adminBodies = []; // 추가·수정으로 보낸 본문
  final List<String> adminQueries = []; // 목록을 부를 때의 찾을 말

  void _gate(String token) {
    if (token != 'admin-token') throw const ApiException('관리자만 쓸 수 있습니다.', statusCode: 403);
  }

  AdminSpot _admin(Spot s) => AdminSpot(spot: s, hidden: hiddenIds.contains(s.id));

  @override
  Future<Meta> getMeta() async => Meta.fromJson(metaJson);

  @override
  Future<AdminSpotPage> getAdminSpots(String token, {String q = '', bool? hidden, int? cursor, int size = 20}) async {
    _gate(token);
    adminQueries.add(q);
    final rows = spots
        .where((s) => q.isEmpty || s.title.contains(q))
        .where((s) => hidden == null || hiddenIds.contains(s.id) == hidden)
        .map(_admin)
        .toList()
      ..sort((a, b) => a.spot.id.compareTo(b.spot.id));
    // 서버처럼 커서(앞 쪽 마지막 id) 다음부터 size 개, 더 있으면 이번 쪽 마지막 id 가 다음 커서
    final after = rows.where((s) => cursor == null || s.spot.id > cursor).toList();
    final items = after.take(size).toList();
    return AdminSpotPage(items: items, total: rows.length, size: size, nextCursor: after.length > size ? items.last.spot.id : null);
  }

  @override
  Future<AdminSpot> createAdminSpot(String token, Map<String, Object?> body) async {
    _gate(token);
    adminBodies.add(body);
    return AdminSpot(spot: Spot.fromJson({...spotJson(id: 99), ...body}));
  }

  @override
  Future<AdminSpot> updateAdminSpot(String token, int id, Map<String, Object?> body) async {
    _gate(token);
    adminBodies.add(body);
    if (body['hidden'] == true) hiddenIds.add(id);
    if (body['hidden'] == false) hiddenIds.remove(id);
    final s = spots.firstWhere((s) => s.id == id);
    return _admin(Spot.fromJson({...spotJson(id: s.id, title: s.title), ...body}..remove('hidden')));
  }

  @override
  Future<SeaToday> getSeaToday() async {
    if (failSea) throw const ApiException('지금은 이 기능을 쓸 수 없어요.', statusCode: 503);
    return SeaToday.fromJson(seaJson());
  }
}

/// GET /meta 응답 (docs/api.md)
const metaJson = {
  'themes': ['해수욕', '스노쿨링', '아이와'],
  'areas': ['제주시', '서귀포시'],
  'categories': ['해수욕장', '해변', '포구'],
  'levels': ['beginner', 'intermediate', 'advanced'],
  'sides': ['서쪽', '동쪽'],
  'companions': ['부모님과', '아이랑', '가족과', '연인과', '친구와'],
  'purposes': ['드라이브', '물놀이', '해수욕'],
  'water_types': ['해수', '담수', '해수+담수'],
};
