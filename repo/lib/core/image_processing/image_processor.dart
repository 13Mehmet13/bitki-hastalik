import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as im;
import 'package:path/path.dart' as p;
import 'image_settings.dart';

class ProcessedImages {
  final String displayPath;
  final String modelPath;
  final String thumbPath;
  const ProcessedImages(this.displayPath, this.modelPath, this.thumbPath);
}

Future<ProcessedImages> processImageFile(
  File input,
  ImageSettings s,
  String docsDirPath,
) async {
  return compute(_process, (input.path, s, docsDirPath));
}

ProcessedImages _process((String path, ImageSettings s, String docsDirPath) args) {
  final path = args.$1;
  final s = args.$2;
  final docsDirPath = args.$3;
  final bytes = File(path).readAsBytesSync();
  final src = im.decodeImage(bytes)!;

  // Orientation fix (best effort)
  final oriented = im.bakeOrientation(src);

  // Resize for display
  im.Image display = oriented;
  if (display.width > display.height) {
    if (display.width > s.displayMaxPx) {
      display = im.copyResize(display, width: s.displayMaxPx);
    }
  } else {
    if (display.height > s.displayMaxPx) {
      display = im.copyResize(display, height: s.displayMaxPx);
    }
  }

  if (s.autoEnhance) {
    display = im.adjustColor(display, contrast: 1.05, saturation: 1.05, gamma: 1.0);
  }

  // Model input: square crop then resize
  im.Image model = oriented;
  if (s.cropSquare) {
    final side = model.width < model.height ? model.width : model.height;
    final x = (model.width - side) ~/ 2;
    final y = (model.height - side) ~/ 2;
    model = im.copyCrop(model, x: x, y: y, width: side, height: side);
  }
  model = im.copyResize(model, width: s.modelSize, height: s.modelSize);

  // Prepare paths
  final dir = Directory(p.join(docsDirPath, 'images', _ym()));
  if (!dir.existsSync()) dir.createSync(recursive: true);
  final ts = DateTime.now().millisecondsSinceEpoch;
  final displayPath = p.join(dir.path, 'display_$ts.jpg');
  final modelPath = p.join(dir.path, 'model_$ts.png');
  final thumbPath = p.join(dir.path, 'thumb_$ts.jpg');

  File(displayPath).writeAsBytesSync(im.encodeJpg(display, quality: s.jpegQuality));
  File(modelPath).writeAsBytesSync(im.encodePng(model));
  File(thumbPath).writeAsBytesSync(
      im.encodeJpg(im.copyResize(display, width: 256), quality: 70));

  return ProcessedImages(displayPath, modelPath, thumbPath);
}

String _ym() {
  final d = DateTime.now();
  return '${d.year}${d.month.toString().padLeft(2, '0')}';
}

