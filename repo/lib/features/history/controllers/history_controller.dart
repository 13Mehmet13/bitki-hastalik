import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/models/prediction.dart';
import '../../../core/repositories/history_repository.dart';

class HistoryController
    extends StateNotifier<AsyncValue<List<PredictionResult>>> {
  final HistoryRepository repo;
  HistoryController(this.repo) : super(const AsyncValue.data([]));

  Future<void> reload() async {
    state = const AsyncValue.loading();
    state = AsyncValue.data(await repo.all());
  }

  Future<void> add(PredictionResult item) async {
    await repo.add(item);
    await reload();
  }

  Future<void> clear() async {
    await repo.clear();
    await reload();
  }
}
