import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract interface class AppStateStore {
  Future<Map<String, dynamic>?> read();

  Future<void> write(Map<String, dynamic> state);
}

class LocalAppStore implements AppStateStore {
  static const _stateKey = 'eunseonwoo_state_v1';

  @override
  Future<Map<String, dynamic>?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_stateKey);
    if (raw == null || raw.isEmpty) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  @override
  Future<void> write(Map<String, dynamic> state) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_stateKey, jsonEncode(state));
  }
}
