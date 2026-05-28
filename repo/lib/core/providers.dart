import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/prediction.dart';
import 'repositories/history_repository.dart';
import 'services/prediction_service.dart';
import 'services/backend_prediction_service.dart';

import '../features/history/data/sqlite_history_repository.dart';
import '../features/history/controllers/history_controller.dart';

// ✅ Prediction Service (Backend)
final predictionServiceProvider = Provider<PredictionService>((ref) {
  return BackendPredictionService(unsureThreshold: 0.6);
});

// ✅ History
final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return SqliteHistoryRepository();
});

final historyControllerProvider =
StateNotifierProvider<HistoryController, AsyncValue<List<PredictionResult>>>(
      (ref) {
    final c = HistoryController(ref.read(historyRepositoryProvider));
    c.reload();
    return c;
  },
);

// ✅ Theme
class ThemeController extends StateNotifier<ThemeMode> {
  ThemeController() : super(ThemeMode.system) {
    _load();
  }

  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    final v = sp.getString('themeMode');
    if (v == 'dark') state = ThemeMode.dark;
    if (v == 'light') state = ThemeMode.light;
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final sp = await SharedPreferences.getInstance();
    await sp.setString(
      'themeMode',
      mode == ThemeMode.dark
          ? 'dark'
          : mode == ThemeMode.light
          ? 'light'
          : 'system',
    );
  }
}

final themeControllerProvider =
StateNotifierProvider<ThemeController, ThemeMode>((ref) => ThemeController());
