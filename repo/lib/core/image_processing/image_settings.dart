import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ImageSettings {
  final int displayMaxPx; // 720/1080/1440
  final int modelSize; // 224/256/299
  final int jpegQuality; // 60..95
  final bool autoEnhance;
  final bool cropSquare;
  final bool stripGps;
  final bool keepOriginal;
  final bool enabled;

  const ImageSettings({
    this.displayMaxPx = 1080,
    this.modelSize = 224,
    this.jpegQuality = 85,
    this.autoEnhance = true,
    this.cropSquare = true,
    this.stripGps = true,
    this.keepOriginal = true,
    this.enabled = false,
  });

  ImageSettings copyWith({
    int? displayMaxPx,
    int? modelSize,
    int? jpegQuality,
    bool? autoEnhance,
    bool? cropSquare,
    bool? stripGps,
    bool? keepOriginal,
    bool? enabled,
  }) => ImageSettings(
        displayMaxPx: displayMaxPx ?? this.displayMaxPx,
        modelSize: modelSize ?? this.modelSize,
        jpegQuality: jpegQuality ?? this.jpegQuality,
        autoEnhance: autoEnhance ?? this.autoEnhance,
        cropSquare: cropSquare ?? this.cropSquare,
        stripGps: stripGps ?? this.stripGps,
        keepOriginal: keepOriginal ?? this.keepOriginal,
        enabled: enabled ?? this.enabled,
      );
}

class ImageSettingsController extends StateNotifier<ImageSettings> {
  ImageSettingsController() : super(const ImageSettings()) {
    _load();
  }
  Future<void> _load() async {
    final sp = await SharedPreferences.getInstance();
    state = state.copyWith(
      displayMaxPx: sp.getInt('displayMaxPx') ?? state.displayMaxPx,
      modelSize: sp.getInt('modelSize') ?? state.modelSize,
      jpegQuality: sp.getInt('jpegQuality') ?? state.jpegQuality,
      autoEnhance: sp.getBool('autoEnhance') ?? state.autoEnhance,
      cropSquare: sp.getBool('cropSquare') ?? state.cropSquare,
      stripGps: sp.getBool('stripGps') ?? state.stripGps,
      keepOriginal: sp.getBool('keepOriginal') ?? state.keepOriginal,
      enabled: sp.getBool('imgProcEnabled') ?? state.enabled,
    );
  }
  Future<void> _save() async {
    final sp = await SharedPreferences.getInstance();
    await sp.setInt('displayMaxPx', state.displayMaxPx);
    await sp.setInt('modelSize', state.modelSize);
    await sp.setInt('jpegQuality', state.jpegQuality);
    await sp.setBool('autoEnhance', state.autoEnhance);
    await sp.setBool('cropSquare', state.cropSquare);
    await sp.setBool('stripGps', state.stripGps);
    await sp.setBool('keepOriginal', state.keepOriginal);
    await sp.setBool('imgProcEnabled', state.enabled);
  }
  void update(ImageSettings next) {
    state = next;
    _save();
  }
}

final imageSettingsProvider =
    StateNotifierProvider<ImageSettingsController, ImageSettings>(
        (ref) => ImageSettingsController());

