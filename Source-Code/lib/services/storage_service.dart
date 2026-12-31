import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/progress.dart';

class StorageService {
  Future<TalkoraProgress> loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConstants.storageProgressKey);
    if (raw == null || raw.isEmpty) {
      return const TalkoraProgress();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return TalkoraProgress.fromJson(decoded);
      }
      return const TalkoraProgress();
    } catch (_) {
      return const TalkoraProgress();
    }
  }

  Future<void> saveProgress(TalkoraProgress progress) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(progress.toJson());
    await prefs.setString(AppConstants.storageProgressKey, encoded);
  }

  Future<void> clearProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.storageProgressKey);
  }
}
