import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'core.dart';

final rootMessenger = GlobalKey<ScaffoldMessengerState>();

void toast(String m) {
  rootMessenger.currentState
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(m),
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0xE6202024),
      duration: const Duration(seconds: 2),
    ));
}

Color w(double o) => Color.fromRGBO(255, 255, 255, o);

const subStyle = TextStyle(color: Color(0xA6EAF6FF), fontSize: 13);
const h1 = TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -.5);

String fmt(Duration d) {
  final s = d.inSeconds % 60;
  return '${d.inMinutes}:${s.toString().padLeft(2, '0')}';
}

int hashOf(String s) {
  var h = 0;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return h;
}

Future<T?> push<T>(BuildContext c, Widget page) =>
    Navigator.of(c).push<T>(MaterialPageRoute<T>(builder: (_) => page));

// ------------------------------------------------------------------ glass
class Glass extends StatelessWidget {
  const Glass({
    super.key,
    required this.child,
    this.radius = 28,
    this.padding = EdgeInsets.zero,
    this.onTap,
  });

  final Widget child;
  final double radius;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(radius);
    final body = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: r,
        boxShadow: const [
          BoxShadow(color: Color(0x8C000000), blurRadius: 28, offset: Offset(0, 10)),
        ],
      ),
      child: ClipRRect(
        borderRadius: r,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Stack(children: [
            Container(
              padding: padding,
              decoration: BoxDecoration(
                borderRadius: r,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [w(.20), w(.04), w(.10)],
                  stops: const [0, .42, 1],
                ),
                border: Border.all(color: w(.28)),
              ),
              child: child,
            ),
            Positioned(
              top: 0,
              left: radius * .7,
              right: radius * .7,
              child: Container(
                height: 1.5,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [w(0), w(.75), w(0)]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
    if (onTap == null) return body;
    return GestureDetector(behavior: HitTestBehavior.opaque, onTap: onTap, child: body);
  }
}

class GlassCircle extends StatelessWidget {
  const GlassCircle({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 52,
    this.color,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => Glass(
        radius: size / 2,
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: size * .46, color: color ?? Colors.white),
        ),
      );
}

class GlassPill extends StatelessWidget {
  const GlassPill(this.label, this.icon, this.onTap, {super.key, this.strong = false});

  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool strong;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 28,
        onTap: onTap,
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          if (icon != null) ...[Icon(icon, size: 20), const SizedBox(width: 8)],
          Flexible(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    fontWeight: strong ? FontWeight.w700 : FontWeight.w500, fontSize: 15)),
          ),
        ]),
      );
}

class GlassField extends StatelessWidget {
  const GlassField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.obscure = false,
    this.onSubmit,
    this.keyboard,
  });

  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final bool obscure;
  final ValueChanged<String>? onSubmit;
  final TextInputType? keyboard;

  @override
  Widget build(BuildContext context) => Glass(
        radius: 30,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Row(children: [
          if (icon != null) ...[Icon(icon, color: Colors.white60), const SizedBox(width: 12)],
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: obscure,
              keyboardType: keyboard,
              onSubmitted: onSubmit,
              cursorColor: Colors.white,
              style: const TextStyle(fontSize: 16),
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: hint,
                hintStyle: const TextStyle(color: Colors.white54),
                contentPadding: const EdgeInsets.symmetric(vertical: 17),
              ),
            ),
          ),
        ]),
      );
}

// ------------------------------------------------------------------ cover
class CoverImage extends StatelessWidget {
  const CoverImage({super.key, this.track, this.url, this.seed, this.fit = BoxFit.cover});

  final Track? track;
  final String? url;
  final String? seed;
  final BoxFit fit;

  Widget _fallback(String s) {
    final h = hashOf(s);
    final a = (h % 360).toDouble();
    final b = (a + 70 + (h % 90)) % 360;
    final x = ((h % 60) - 30) / 40.0;
    final y = (((h >> 3) % 40) - 20) / 30.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(x, y),
          radius: 1.25,
          colors: [
            HSLColor.fromAHSL(1, a, .85, .58).toColor(),
            HSLColor.fromAHSL(1, b, .7, .10).toColor(),
          ],
        ),
      ),
      child: const SizedBox.expand(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = track;
    final s = seed ?? t?.id ?? 'x';
    final cp = t?.coverPath;
    if (cp != null && File(cp).existsSync()) {
      return Image.file(File(cp), fit: fit, width: double.infinity, height: double.infinity);
    }
    final u = url ?? t?.coverUrl;
    if (u != null && u.isNotEmpty) {
      return Image.network(
        u,
        fit: fit,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (_, __, ___) => _fallback(s),
      );
    }
    return _fallback(s);
  }
}

class CoverThumb extends StatelessWidget {
  const CoverThumb({super.key, this.track, this.url, this.seed, this.size = 46, this.radius = 12});

  final Track? track;
  final String? url;
  final String? seed;
  final double size, radius;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          width: size,
          height: size,
          child: CoverImage(track: track, url: url, seed: seed),
        ),
      );
}

// --------------------------------------------------------------- waveform
class Waveform extends StatelessWidget {
  const Waveform({
    super.key,
    required this.seed,
    required this.progress,
    required this.onSeek,
  });

  final String seed;
  final double progress;
  final ValueChanged<double> onSeek;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (c, box) {
        void seek(double dx) => onSeek((dx / box.maxWidth).clamp(0.0, 1.0).toDouble());
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => seek(d.localPosition.dx),
          onHorizontalDragUpdate: (d) => seek(d.localPosition.dx),
          child: CustomPaint(size: Size.infinite, painter: _WavePainter(seed, progress)),
        );
      });
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.seed, this.progress);

  final String seed;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const n = 56;
    const gap = 2.0;
    final rnd = math.Random(hashOf(seed));
    final bw = (size.width - gap * (n - 1)) / n;
    final base = size.height * .62;
    for (var i = 0; i < n; i++) {
      final a = .25 + .75 * (0.5 + 0.5 * math.sin(i * .55 + rnd.nextDouble() * 3));
      final played = i / n < progress;
      final x = i * (bw + gap);
      final top = base - a * base;
      final bottom = base + a * (size.height - base) * .7;
      final p1 = Paint()..color = played ? const Color(0xFFFF5500) : const Color(0xE0FFFFFF);
      final p2 = Paint()..color = played ? const Color(0x66FF5500) : const Color(0x4DFFFFFF);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTRB(x, top, x + bw, base), Radius.circular(bw / 2)), p1);
      canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTRB(x, base + 1, x + bw, bottom), Radius.circular(bw / 2)),
          p2);
    }
  }

  @override
  bool shouldRepaint(_WavePainter o) => o.progress != progress || o.seed != seed;
}

// ------------------------------------------------------------ track bits
class DlButton extends StatelessWidget {
  const DlButton(this.t, {super.key, this.size = 24});

  final Track t;
  final double size;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) {
          if (app.isLocal(t)) {
            return SizedBox(
              width: 40,
              height: 40,
              child: Icon(Icons.download_done_rounded, color: const Color(0xFF7FFFD4), size: size),
            );
          }
          if (app.downloading.contains(t.id)) {
            return SizedBox(
              width: 40,
              height: 40,
              child: Center(
                child: SizedBox(
                  width: size * .75,
                  height: size * .75,
                  child: const CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            );
          }
          return IconButton(
            visualDensity: VisualDensity.compact,
            icon: Icon(Icons.download_rounded,
                size: size, color: t.downloadable ? Colors.white : Colors.white30),
            onPressed: () async {
              final e = await app.download(t);
              if (e != null) toast(e);
            },
          );
        },
      );
}

class TrackTile extends StatelessWidget {
  const TrackTile({
    super.key,
    required this.track,
    required this.onTap,
    this.onLongPress,
    this.trailing = const [],
  });

  final Track track;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final playing = app.current?.id == track.id;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(children: [
          CoverThumb(track: track),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(track.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: playing ? const Color(0xFFFF8A4C) : Colors.white)),
              Text(track.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: subStyle),
            ]),
          ),
          ...trailing,
        ]),
      ),
    );
  }
}
