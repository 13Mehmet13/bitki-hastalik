import '../models/prediction.dart';

abstract class HistoryRepository {
  Future<void> add(PredictionResult item);
  Future<List<PredictionResult>> all();
  Future<void> clear();
}
