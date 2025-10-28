import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/grade_model.dart';

class GradeStorage {
  static const _key = 'final_grade_data_v2';

  static Future<void> save(GradeModel model) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_key, jsonEncode(model.toJson()));
  }

  static Future<GradeModel> load() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_key);
    if (raw == null) return GradeModel.defaults();
    try {
      final jsonMap = jsonDecode(raw);
      if (jsonMap is Map<String, dynamic>) return GradeModel.fromJson(jsonMap);
      return GradeModel.defaults();
    } catch (_) {
      return GradeModel.defaults();
    }
  }

  static Future<void> clear() async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_key);
  }
}
