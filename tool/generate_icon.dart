import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  final canvas = img.Image(width: size, height: size);

  final bg = img.ColorRgba8(0x1F, 0x3A, 0x33, 0xFF); // #1F3A33
  final gold = img.ColorRgba8(0xD4, 0xAF, 0x6A, 0xFF); // #D4AF6A
  final ivory = img.ColorRgba8(0xF3, 0xF1, 0xEC, 0xFF); // #F3F1EC

  img.fill(canvas, color: bg);

  // Minimalist wallet body (rounded rectangle)
  img.fillRect(
    canvas,
    x1: 232,
    y1: 312,
    x2: 792,
    y2: 732,
    color: ivory,
    radius: 64,
  );

  // Wallet top flap accent
  img.fillRect(
    canvas,
    x1: 272,
    y1: 262,
    x2: 712,
    y2: 332,
    color: gold,
    radius: 32,
  );

  // Wallet clasp / card slot on the right
  img.fillRect(
    canvas,
    x1: 632,
    y1: 452,
    x2: 812,
    y2: 592,
    color: gold,
    radius: 36,
  );

  // Clasp dot
  img.fillCircle(
    canvas,
    x: 696,
    y: 522,
    radius: 22,
    color: bg,
  );

  final outDir = Directory('assets/images');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }
  File('assets/images/app_icon.png').writeAsBytesSync(img.encodePng(canvas));
  stdout.writeln('Generated assets/images/app_icon.png');
}
