import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../core/campus_sky.dart';
import '../layout/adaptive_layout.dart';
import 'shuyo_theme.dart';

class CampusSkyBackground extends StatelessWidget {
  const CampusSkyBackground({super.key, required this.sky});

  final CampusSky sky;
  static final _catalog = CampusStarCatalog.load();

  @override
  Widget build(BuildContext context) {
    final regular = usesExpandedLayout(context);
    final background = context.shuyoColors.background;
    final inset = MediaQuery.paddingOf(context).top;
    return IgnorePointer(
      child: SizedBox(
        height: regular
            ? 210
            : sky.isNight
                ? 162
                : 138,
        child: FutureBuilder(
          future: sky.isNight ? _catalog : null,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              Error.throwWithStackTrace(snapshot.error!, snapshot.stackTrace!);
            }
            return CustomPaint(
              painter:
                  _SkyPainter(sky, background, regular, inset, snapshot.data),
            );
          },
        ),
      ),
    );
  }
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(
      this.sky, this.background, this.regular, this.inset, this.catalog);

  final CampusSky sky;
  final Color background;
  final bool regular;
  final double inset;
  final CampusStarCatalog? catalog;

  // Solar altitude, zenith, middle sky, horizon and sunlight.
  static const _palette = [
    (
      -15,
      Color(0xff091226),
      Color(0xff18294c),
      Color(0xff354565),
      Color(0xff6178a1)
    ),
    (
      -8,
      Color(0xff0e214b),
      Color(0xff2b4d8a),
      Color(0xff827fac),
      Color(0xffe99d99)
    ),
    (
      -4,
      Color(0xff1f3f7c),
      Color(0xff697fc4),
      Color(0xffdf9eae),
      Color(0xffffb56d)
    ),
    (
      0,
      Color(0xff506e9b),
      Color(0xffb6b5cd),
      Color(0xfff1b6a6),
      Color(0xffffe2b0)
    ),
    (
      5,
      Color(0xff749cc5),
      Color(0xffc7d1de),
      Color(0xfff7d9c9),
      Color(0xffffebc8)
    ),
    (
      15,
      Color(0xff7aa5ce),
      Color(0xffbfd5e8),
      Color(0xffebe9e6),
      Color(0xfffff4dd)
    ),
    (
      40,
      Color(0xff659cd2),
      Color(0xffa9cbe9),
      Color(0xffd8e8f5),
      Color(0xffe9f4fc)
    ),
    (
      90,
      Color(0xff5089c7),
      Color(0xff9bc2e8),
      Color(0xffd6e8f7),
      Color(0xffe2f1fc)
    ),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final alt = sky.altitude;
    final i = _palette
        .lastIndexWhere((stop) => stop.$1 <= alt)
        .clamp(0, _palette.length - 2);
    final a = _palette[i];
    final b = _palette[i + 1];
    final t = ((alt - a.$1) / (b.$1 - a.$1)).clamp(0.0, 1.0);
    final top = Color.lerp(a.$2, b.$2, t)!;
    final mid = Color.lerp(a.$3, b.$3, t)!;
    final low = Color.lerp(a.$4, b.$4, t)!;
    final sun = Color.lerp(a.$5, b.$5, t)!;
    final east = sin(sky.azimuth * pi / 180) * cos(alt * pi / 180);
    final strength =
        ((alt + 13) / 10).clamp(0.0, 1.0) * (.09 + .6 * exp(-alt * alt / 100));
    final opacity = sky.isNight
        ? .32 + .64 * (-alt / 10).clamp(0.0, 1.0)
        : .52 - .28 * (-alt / 5).clamp(0.0, 1.0);
    final shade = sky.isNight ? .44 * ((alt + 12) / 6).clamp(0.0, 1.0) : 0.0;
    final rect = Offset.zero & size;
    final paint = Paint();
    canvas.drawRect(
        rect,
        paint
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [top, mid, low],
            stops: const [0, .36, .72],
          ).createShader(rect));
    canvas.drawRect(
        rect,
        paint
          ..shader = LinearGradient(colors: [
            sun.withValues(alpha: strength * (.5 + .5 * east)),
            sun.withValues(alpha: strength * (.5 - .5 * east)),
          ]).createShader(rect));
    if (shade > 0) {
      canvas.drawRect(
          rect, Paint()..color = Colors.black.withValues(alpha: shade));
    }
    canvas.drawRect(
        rect,
        paint
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [background.withValues(alpha: 1 - opacity), background],
            stops: sky.isNight ? const [.08, .96] : const [0, 1],
          ).createShader(rect));

    final visibility = ((-alt - 6) / 7).clamp(0.0, 1.0);
    final stars = catalog;
    if (visibility == 0 || stars == null) return;
    paint.shader = null;
    for (final star
        in stars.visibleStars(sky, horizontalFov: regular ? 150 : 90)) {
      final x = star.x * size.width;
      final y = inset * .7 + star.y * (size.height * .9 - inset * .7);
      if (y >= inset && y < inset + 56) {
        if (regular
            ? (x - size.width / 2).abs() < 205 || x > size.width - 112
            : x < 118 || x > size.width - 56) {
          continue;
        }
      } else if (y >= inset + 56 &&
          (!regular || x < size.width * .5 + 48 || x > size.width - 76)) {
        continue;
      }
      final color = Color.lerp(const Color(0xffc8dbff), const Color(0xffffe3c7),
          ((star.colorIndex + .3) / 2).clamp(0.0, 1.0))!;
      paint.color = color.withValues(
          alpha: visibility *
              (.26 + .64 * star.brightness) *
              (1 - star.y * star.y));
      canvas.drawCircle(Offset(x, y), .52 + star.brightness, paint);
    }
  }

  @override
  bool shouldRepaint(_SkyPainter old) =>
      sky != old.sky ||
      background != old.background ||
      regular != old.regular ||
      inset != old.inset ||
      catalog != old.catalog;
}
