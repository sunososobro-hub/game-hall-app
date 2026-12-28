import 'dart:convert';

import 'package:http/http.dart' as http;

import 'models/game.dart';

class Api {
  Api(String baseUrl, {http.Client? client})
      : base = Uri.parse(baseUrl),
        _client = client ?? http.Client();

  static const _timeout = Duration(seconds: 10);

  final Uri base;
  final http.Client _client;

  /// 伺服器已依點擊數排序。
  Future<List<Game>> games() async {
    final response = await _client.get(base.resolve('/api/games')).timeout(_timeout);
    if (response.statusCode != 200) throw Exception('HTTP ${response.statusCode}');
    final body = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    return [
      for (final item in body['games'] as List<dynamic>) Game.fromJson(item as Map<String, dynamic>, base),
    ];
  }

  /// 點擊數記不到也不影響遊玩。
  Future<void> click(String id) async {
    try {
      await _client.post(base.resolve('/api/games/$id/click')).timeout(_timeout);
    } catch (_) {}
  }

  Future<bool> report(String id, String reason, String detail) async {
    try {
      final response = await _client
          .post(
            base.resolve('/api/games/$id/report'),
            headers: {'content-type': 'application/json'},
            body: jsonEncode({'reason': reason, 'detail': detail}),
          )
          .timeout(_timeout);
      return response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }
}
