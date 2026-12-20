// Compose a user-uploaded image into launcher icons with an Android adaptive
// safe zone. Copied into the app by the factory; never authored by the agent.
// Usage: dart run tool/icon_compose.dart <input-image> <design-style>
// ignore: depend_on_referenced_packages
import 'dart:io';

// ignore: depend_on_referenced_packages
import 'package:image/image.dart' as img;

typedef _Rgb = ({int r, int g, int b});

final _base = <String, _Rgb>{
  'material3': (r: 0x41, g: 0x56, b: 0xD6),
  'minimal': (r: 0x22, g: 0x28, b: 0x33),
  'professional': (r: 0x12, g: 0x1A, b: 0x2B),
};

void main(List<String> args) {
  if (args.isEmpty) exit(2);
  final bytes = File(args[0]).readAsBytesSync();
  final source = img.decodeImage(bytes);
  if (source == null) exit(3);
  final style = args.length > 1 ? args[1] : 'material3';
  final base = _base[style] ?? _base['material3']!;

  final background = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(background, color: img.ColorRgba8(base.r, base.g, base.b, 255));
  final fitted = img.copyResize(source, width: 1024, height: 1024);
  img.compositeImage(background, fitted, dstX: 0, dstY: 0);

  // Android adaptive foreground: keep the mark inside the central 66% (676 px).
  final foreground = img.Image(width: 1024, height: 1024, numChannels: 4);
  img.fill(foreground, color: img.ColorRgba8(0, 0, 0, 0));
  final safe = img.copyResize(source, width: 676, height: 676);
  img.compositeImage(foreground, safe, dstX: 174, dstY: 174);

  Directory('assets/icon').createSync(recursive: true);
  File('assets/icon/app_icon.png').writeAsBytesSync(img.encodePng(background));
  File('assets/icon/app_icon_foreground.png')
      .writeAsBytesSync(img.encodePng(foreground));
}
