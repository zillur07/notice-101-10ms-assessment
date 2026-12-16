import 'package:shared_preferences/shared_preferences.dart';

class LocalReadStorage {
  static const _readIdsKey = 'read_notice_ids_v1';

  Future<Set<String>> loadReadIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(_readIdsKey) ?? const [];
    return list.toSet();
  }

  Future<void> saveReadIds(Set<String> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_readIdsKey, ids.toList());
  }
}
