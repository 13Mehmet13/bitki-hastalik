import 'dart:io';
import '../models/prediction.dart';

abstract class PredictionService {
  Future<PredictionResult> predict(File imageFile);
}
