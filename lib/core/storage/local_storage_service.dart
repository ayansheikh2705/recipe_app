import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  final SharedPreferences _prefs;

  LocalStorageService(this._prefs);

  static const String _recipesKey = 'cached_recipes';

  Future<void> saveRecipesJson(String jsonString) async {
    await _prefs.setString(_recipesKey, jsonString);
  }

  String? getRecipesJson() {
    return _prefs.getString(_recipesKey);
  }

  Future<void> clearRecipesCache() async {
    await _prefs.remove(_recipesKey);
  }

  Future<void> saveStringList(String key, List<String> list) async {
    await _prefs.setStringList(key, list);
  }

  List<String>? getStringList(String key) {
    return _prefs.getStringList(key);
  }
}
