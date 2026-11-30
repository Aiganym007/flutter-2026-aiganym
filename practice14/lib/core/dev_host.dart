import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'env.dart';

abstract final class DevHost {
  static const _key = 'dev_api_host';
  static Future<String> resolve() async {
    if (!kDebugMode) return Env.host;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key) ?? Env.host;
  }

  static Future<void> save(String? host) async {
    final prefs = await SharedPreferences.getInstance();
    if (host == null || host.trim().isEmpty) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, host.trim());
    }
  }
}
