import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:movie_app/core/theme/app_theme.dart';

const _materialIconsFont =
    '/home/sergiomorales/fvm/versions/3.44.0/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf';

Color get _primaryColor => AppTheme.light().colorScheme.primary;

Future<void> _renderIcon({
  required int size,
  required double iconFraction,
  required Color? background,
  required Color iconColor,
  required String outputPath,
}) async {
  final fontBytes = File(_materialIconsFont).readAsBytesSync();
  final loader = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(fontBytes.buffer)));
  await loader.load();

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  if (background != null) {
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
      Paint()..color = background,
    );
  }

  final painter = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(Icons.local_movies_rounded.codePoint),
      style: TextStyle(
        fontFamily: 'MaterialIcons',
        fontSize: size * iconFraction,
        color: iconColor,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  painter.paint(
    canvas,
    Offset((size - painter.width) / 2, (size - painter.height) / 2),
  );

  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(outputPath)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('genera app_icon.png (icono completo)', () async {
    await _renderIcon(
      size: 1024,
      iconFraction: 0.72,
      background: Colors.white,
      iconColor: _primaryColor,
      outputPath:
          '/home/sergiomorales/Proyectos/movie_app/assets/icon/app_icon.png',
    );
  });

  test('genera app_icon_fg.png (foreground adaptativo)', () async {
    await _renderIcon(
      size: 1024,
      iconFraction: 0.60,
      background: null,
      iconColor: _primaryColor,
      outputPath:
          '/home/sergiomorales/Proyectos/movie_app/assets/icon/app_icon_fg.png',
    );
  });

  test('genera logo.png (splash)', () async {
    await _renderIcon(
      size: 512,
      iconFraction: 0.62,
      background: Colors.white,
      iconColor: _primaryColor,
      outputPath:
          '/home/sergiomorales/Proyectos/movie_app/assets/icon/logo.png',
    );
  });
}
