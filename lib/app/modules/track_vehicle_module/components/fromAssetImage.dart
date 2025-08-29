import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'dart:ui' as ui;

final Map<String, BitmapDescriptor> _iconCache = {};

Future<BitmapDescriptor> bitmapFromAsset(
    String assetPath, {
      int targetWidth = 80, // pick 48–96 depending on your design
    }) async {
  if (_iconCache.containsKey(assetPath)) return _iconCache[assetPath]!;

  final data = await rootBundle.load(assetPath);
  final codec = await ui.instantiateImageCodec(
    data.buffer.asUint8List(),
    targetWidth: targetWidth,
  );
  final frame = await codec.getNextFrame();
  final bytes = await frame.image.toByteData(format: ui.ImageByteFormat.png);
  final bmp = BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  _iconCache[assetPath] = bmp;
  return bmp;
}