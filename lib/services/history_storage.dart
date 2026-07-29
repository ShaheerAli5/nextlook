import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/generation_record.dart';

class HistoryStorage {
  static const String _historyKey = 'before_after_ai_history';

  Future<List<GenerationRecord>> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_historyKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (entry) => GenerationRecord.fromJson(
            Map<String, dynamic>.from(entry as Map),
          ),
        )
        .toList();
  }

  Future<void> save(List<GenerationRecord> records) async {
    final preferences = await SharedPreferences.getInstance();
    final raw = jsonEncode(records.map((record) => record.toJson()).toList());
    await preferences.setString(_historyKey, raw);
  }
}
