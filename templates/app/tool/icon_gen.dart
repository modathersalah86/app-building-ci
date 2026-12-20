// Deterministic fallback launcher icon generator for generated apps.
// Copied into the app by the factory when the agent did not author one.
// Usage: dart run tool/icon_gen.dart <display-name> <design-style>
import 'dart:io';

// ignore: depend_on_referenced_packages
import 'package:image/image.dart' as img;

typedef _Rgb = ({int r, int g, int b});

final _base = <String, _Rgb>{
  'material3': (r: 0x41, g: 0x56, b: 0xD6),
  'minimal': (r: 0x22, g: 0x28, b: 0x33),
  'professional': (r: 0x12, g: 0x1A, b: 0x2B),
};

int _hash(String value) => value.codeUnits
    .fold(0, (h, c) => (h * 31 + c) & 0xffffffff);

_Rgb _accent(String style) => switch (style) {
      'minimal' => (r: 0x9A, g: 0x7B, b: 0x4A),
      'professional' => (r: 0xC0, g: 0x8A, b: 0x3E),
      _ => (r: 0x62, g: 0xA0, b: 0xFF),
    };

img.Image _background(_Rgb base, _Rgb accent) {
  final image = img.Image(width: 1024, height: 1024, numChannels: 4);
  for (var y = 0; y < 1024; y++) {
    final t = y / 1023;
    img.fillRect(
      image,
      x1: 0,
      y1: y,
      x2: 1023,
      y2: y,
      color: img.ColorRgba8(
        base.r + ((accent.r - base.r) * t).round(),
        base.g + ((accent.g - base.g) * t).round(),
        base.b + ((accent.b - base.b) * t).round(),
        255,
      ),
    );
  }
  return image;
}

void main(List<String> args) {
  final name = args.isNotEmpty && args[0].trim().isNotEmpty ? args[0].trim() : 'App';
  final style = args.length > 1 ? args[1] : 'material3';
  final seed = _hash(name);
  final base = _base[style] ?? _base['material3']!;
  final accent = _accent(style);

  final background = _background(base, accent);
  img.fillCircle(
    background,
    x: 512,
    y: 470,
    radius: 250,
    color: img.ColorRgba8(255, 255, 255, 40),
    antialias: true,
  );
  img.fillCircle(
    background,
    x: 512,
    y: 470,
    radius: 170,
    color: img.ColorRgba8(255, 255, 255, 235),
    antialias: true,
  );
  final barWidth = 56 + (seed % 40);
  img.fillRect(
    background,
    x1: 512 - barWidth ~/ 2,
    y1: 430,
    x2: 512 + barWidth ~/ 2,
    y2: 450,
    color: img.ColorRgba8(base.r, base.g, base.b, 255),
  );
  img.fillRect(
    background,
    x1: 512 - barWidth ~/ 4,
    y1: 480,
    x2: 512 + barWidth ~/ 4,
    y2: 500,
    color: img.ColorRgba8(accent.r, accent.g, accent.b, 255),
  );

  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  img.fillCircle(
    foreground,
    x: 512,
    y: 512,
    radius: 260,
    color: img.ColorRgba8(255, 255, 255, 255),
    antialias: true,
  );
  img.fillRect(
    foreground,
    x1: 420,
    y1: 470,
    x2: 604,
    y2: 502,
    color: img.ColorRgba8(base.r, base.g, base.b, 255),
  );
  img.fillRect(
    foreground,
    x1: 460,
    y1: 530,
    x2: 564,
    y2: 562,
    color: img.ColorRgba8(accent.r, accent.g, accent.b, 255),
  );

  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png')
      .writeAsBytesSync(img.encodePng(background));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
  stdout.writeln('Generated launcher icon for "$name" ($style)');
}
