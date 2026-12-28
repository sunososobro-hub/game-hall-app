import 'package:shared_preferences/shared_preferences.dart';

/// 玩家隱藏的遊戲，只存在這支手機。
class HiddenGames {
  static const _key = 'hidden_games';

  static Future<Set<String>> load() async =>
      (await SharedPreferences.getInstance()).getStringList(_key)?.toSet() ?? {};

  static Future<void> add(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, [...?prefs.getStringList(_key), id]);
  }

  static Future<void> clear() async => (await SharedPreferences.getInstance()).remove(_key);
}
