// 서버와 통하는 유일한 문: 화면과 컨트롤러는 http 를 직접 부르지 않고 여기 메서드만 씁니다.
// 새 서버 주소를 쓰려면 docs/api.md 를 먼저 고치고 이 파일에 메서드를 하나 더하세요.

import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/admin.dart';
import '../models/chat.dart';
import '../models/sea.dart';
import '../models/spot.dart';

/// 서버가 돌려준 오류(또는 서버에 닿지 못한 상황)를 한국어 메시지로 담습니다.
class ApiException implements Exception {
  final String message;
  final int? statusCode; // 서버에 닿지 못했으면 null

  const ApiException(this.message, {this.statusCode});

  bool get isNotFound => statusCode == 404;

  @override
  String toString() => message;
}

/// 서버(FastAPI)와 통하는 **유일한 문**. docs/api.md 의 주소를 하나씩 메서드로 만들었습니다.
/// 서버 오류는 모두 한국어 메시지를 담은 [ApiException] 으로 바뀌어 나옵니다.
/// [client] 를 밖에서 넣을 수 있게 해 두면 테스트에서 가짜 서버를 꽂을 수 있습니다.
class ApiClient {
  final http.Client _client;
  final String baseUrl;

  ApiClient({http.Client? client, String? baseUrl})
      : _client = client ?? http.Client(),
        baseUrl = baseUrl ?? Config.apiUrl;

  /// 명소 전체. 웹(lib/api.ts)과 같이 한 번에(최대 50곳) 받아 화면에서 거릅니다.
  /// 명소가 수십 곳뿐이라 조건마다 서버를 다시 부르는 것보다 빠르고 단순합니다.
  /// 명소 전체. 화면에서 거르려고 next_cursor 가 null 이 될 때까지 50곳씩 이어 받습니다(커서 방식).
  /// 한 번(50곳)만 받으면 명소가 51곳을 넘을 때 뒤쪽이 소리 없이 빠지기 때문입니다.
  /// 서버가 잘못돼 같은 커서를 계속 줘도 끝없이 부르지 않게 20번(1000곳)에서 멈춥니다.
  Future<List<Spot>> getSpots() async {
    final spots = <Spot>[];
    int? cursor;
    for (var page = 0; page < 20; page++) {
      final json = await _get('/spots', query: {'size': '50', if (cursor != null) 'cursor': '$cursor'}) as Map<String, dynamic>;
      spots.addAll((json['items'] as List).map((e) => Spot.fromJson(e as Map<String, dynamic>)));
      cursor = json['next_cursor'] as int?;
      if (cursor == null) break;
    }
    return spots;
  }

  Future<Spot> getSpot(int id) async => Spot.fromJson(await _get('/spots/$id') as Map<String, dynamic>);

  /// 오늘의 제주 바다. 예보 서비스가 멈추면 서버가 503 을 줍니다.
  Future<SeaToday> getSeaToday() async => SeaToday.fromJson(await _get('/sea/today') as Map<String, dynamic>);

  /// 윤슬 도우미 챗봇. 지난 대화를 함께 보냅니다(서버는 대화를 저장하지 않음).
  /// Gemini 키는 서버에만 있고, 앱은 우리 서버 주소만 부릅니다.
  /// [userKey]: 사용자가 넣은 본인 Gemini 키. 있으면 X-Gemini-Key 머리글로만 보냅니다(서버는 저장하지 않음).
  Future<ChatReply> postChat(List<Map<String, String>> messages, {String? userKey}) async => ChatReply.fromJson(
      await _post('/chat', {'messages': messages}, headers: {if (userKey != null) 'X-Gemini-Key': userKey})
          as Map<String, dynamic>);

  /// 화면 선택지. 관리자 폼이 이 목록에서만 고르게 합니다.
  Future<Meta> getMeta() async => Meta.fromJson(await _get('/meta') as Map<String, dynamic>);

  // ---- 관리자 (docs/api.md "관리자"). 로그인 토큰을 Authorization 머리글로 보냅니다.
  // 관리자인지는 서버가 정합니다: 토큰이 없거나 틀리면 401, 관리자 이메일이 아니면 403.

  /// [hidden]: null = 모두, true = 숨긴 곳만, false = 보이는 곳만
  /// [cursor]: 앞 쪽의 nextCursor. null 이면 처음부터.
  Future<AdminSpotPage> getAdminSpots(String token, {String q = '', bool? hidden, int? cursor, int size = 20}) async {
    final query = {
      if (q.trim().isNotEmpty) 'q': q.trim(),
      if (hidden != null) 'hidden': '$hidden',
      if (cursor != null) 'cursor': '$cursor',
      'size': '$size',
    };
    return AdminSpotPage.fromJson(await _get('/admin/spots', query: query, headers: _auth(token)) as Map<String, dynamic>);
  }

  Future<AdminSpot> createAdminSpot(String token, Map<String, Object?> body) async =>
      AdminSpot.fromJson(await _post('/admin/spots', body, headers: _auth(token)) as Map<String, dynamic>);

  /// 보낸 칸만 고칩니다. 숨기기 `{hidden: true}`, 다시 보이기 `{hidden: false}`.
  Future<AdminSpot> updateAdminSpot(String token, int id, Map<String, Object?> body) async =>
      AdminSpot.fromJson(await _post('/admin/spots/$id', body, headers: _auth(token), method: 'PATCH') as Map<String, dynamic>);

  Map<String, String> _auth(String token) => {'Authorization': 'Bearer $token'};

  // ---- 공통 처리 ----

  Future<dynamic> _get(String path, {Map<String, String>? query, Map<String, String> headers = const {}}) async {
    final uri = Uri.parse('$baseUrl$path').replace(queryParameters: (query == null || query.isEmpty) ? null : query);
    return _send(() => _client.get(uri, headers: {'Accept': 'application/json', ...headers}));
  }

  /// 본문을 JSON 으로 보냅니다. [method] 는 POST(기본) 또는 PATCH.
  Future<dynamic> _post(String path, Object body, {Map<String, String> headers = const {}, String method = 'POST'}) async {
    final uri = Uri.parse('$baseUrl$path');
    final allHeaders = {'Accept': 'application/json', 'Content-Type': 'application/json; charset=utf-8', ...headers};
    final bytes = utf8.encode(jsonEncode(body));
    return _send(() => method == 'PATCH'
        ? _client.patch(uri, headers: allHeaders, body: bytes)
        : _client.post(uri, headers: allHeaders, body: bytes));
  }

  /// 보내고 응답을 JSON 으로 풉니다. GET·POST 가 같은 오류 처리를 쓰게 한 곳에 모았습니다.
  Future<dynamic> _send(Future<http.Response> Function() request) async {
    final http.Response response;
    try {
      response = await request().timeout(const Duration(seconds: 30));
    } catch (_) {
      // 서버가 꺼져 있거나 주소가 틀린 경우. 앱이 죽지 않고 안내 문구를 보여 주게 합니다.
      throw const ApiException('서버에 연결할 수 없어요. 잠시 후 다시 시도해 주세요.');
    }

    // 한글이 깨지지 않도록 바이트를 직접 UTF-8 로 풉니다.
    final text = utf8.decode(response.bodyBytes);
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return jsonDecode(text);
    }
    throw ApiException(_detailOf(text, response.statusCode), statusCode: response.statusCode);
  }

  /// 오류 본문 `{detail: "..."}` 에서 설명을 꺼냅니다. 모양이 다르면 기본 문구.
  String _detailOf(String text, int status) {
    try {
      final json = jsonDecode(text);
      if (json is Map && json['detail'] is String) return json['detail'] as String;
      // 422(입력 모양이 틀림)는 detail 이 목록이라 첫 줄의 msg 를 씁니다.
      if (json is Map && json['detail'] is List && (json['detail'] as List).isNotEmpty) {
        final first = (json['detail'] as List).first;
        if (first is Map && first['msg'] is String) return first['msg'] as String;
      }
    } catch (_) {}
    if (status == 404) return '찾을 수 없어요.';
    if (status == 503) return '지금은 이 기능을 쓸 수 없어요. 잠시 후 다시 시도해 주세요.';
    return '문제가 생겼어요. (오류 $status)';
  }

  void close() => _client.close();
}
