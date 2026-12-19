import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'world_state.dart';

/// Dünyayı cihazda saklar. Çok oyunculu aşamada bunun yerine sunucuya
/// kaydeden bir sürüm yazılabilir.
class WorldRepository {
  static const _key = 'world_v1';

  Future<WorldState> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return WorldState();
    try {
      return WorldState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      // Bozuk kayıt: boş araziyle yeniden başla.
      return WorldState();
    }
  }

  Future<void> save(WorldState world) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(world.toJson()));
  }

  Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
