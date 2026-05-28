import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../core/models/prediction.dart';
import '../../../core/repositories/history_repository.dart';

class InMemoryHistoryRepository implements HistoryRepository {
  final List<PredictionResult> _items = [];
  File? _dbFile;

  Future<File> _file() async {
    if (_dbFile != null) return _dbFile!;
    final dir = await getApplicationDocumentsDirectory();
    _dbFile = File('${dir.path}/history.json');
    if (!await _dbFile!.exists()) {
      await _dbFile!.create(recursive: true);
      await _dbFile!.writeAsString('[]');
    }
    return _dbFile!;
  }

  Future<void> _save() async {
    final f = await _file();
    final jsonList = _items.map((e) => e.toJson()).toList();
    await f.writeAsString(jsonEncode(jsonList));
  }

  Future<void> _load() async {
    final f = await _file();
    final txt = await f.readAsString();
    final data = (jsonDecode(txt) as List<dynamic>)
        .map((e) => PredictionResult.fromJson(e as Map<String, dynamic>))
        .toList();
    _items
      ..clear()
      ..addAll(data);
  }

  @override
  Future<void> add(PredictionResult item) async {
    await _load();
    _items.insert(0, item);
    await _save();
  }

  @override
  Future<List<PredictionResult>> all() async {
    await _load();
    return List.unmodifiable(_items);
  }

  @override
  Future<void> clear() async {
    _items.clear();
    await _save();
  }
}
