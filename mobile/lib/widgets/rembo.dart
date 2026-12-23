import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// What the app is doing. Screens only choose the mood; Rembo decides which
/// animation to play.
///  * idle: nothing happening
///  * listen: uploading or transcribing
///  * think: finding decisions and tasks, writing the summary
///  * error: a step failed
///  * celebrate: the meeting is ready (plays once, then he rests)
enum RemboMood { idle, listen, think, error, celebrate }

// ---------------------------------------------------------------- clip data

/// One animation, described in assets/rembo/rembo.json.
class RemboClip {
  const RemboClip(this.name, this.file, this.frames, this.fps, this.loop, this.columns, this.frameSize);
  final String name, file;
  final int frames, columns, frameSize;
  final double fps;
  final bool loop;
}

class RemboSheets {
  RemboSheets._(this.clips, this.body, this.eyes);
  final Map<String, RemboClip> clips;

  /// Touch zones as [left, top, right, bottom] fractions of the frame.
  final List<double> body, eyes;

  static Future<RemboSheets>? _meta;
  static final _images = <String, Future<ui.Image>>{};
  static final _order = <String>[]; // least recently used first

  /// Reads rembo.json once.
  static Future<RemboSheets> load() => _meta ??= rootBundle.loadString('assets/rembo/rembo.json').then((text) {
        final j = jsonDecode(text) as Map<String, dynamic>;
        List<double> box(String k) => [for (final v in (j['hit'] as Map)[k] as List) (v as num).toDouble()];
        return RemboSheets._({
          for (final e in (j['clips'] as Map<String, dynamic>).entries)
            e.key: RemboClip(
              e.key,
              e.value['file'] as String,
              e.value['frames'] as int,
              (e.value['fps'] as num).toDouble(),
              e.value['loop'] as bool,
              e.value['columns'] as int,
              e.value['frameSize'] as int,
            ),
        }, box('body'), box('eyes'));
      });

  /// Decodes sheets ahead of time, so switching to them later does not stall.
  static Future<void> warm(List<String> clips) async {
    final s = await load();
    for (final c in clips) {
      await s.image(c);
    }
  }

  /// A decoded sheet is about 40 MB at full size, so sheets are loaded on
  /// demand, decoded at 75 percent size, and only the three most recently used
  /// stay in memory.
  Future<ui.Image> image(String clip) {
    _order.remove(clip);
    _order.add(clip);
    while (_order.length > 3) {
      _images.remove(_order.removeAt(0));
    }
    return _images[clip] ??= () async {
      final c = clips[clip]!;
      final data = await rootBundle.load('assets/rembo/${c.file}');
      final codec = await ui.instantiateImageCodec(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        targetWidth: (c.columns * c.frameSize * .75).round(),
      );
      return (await codec.getNextFrame()).image;
    }();
  }
}

// ------------------------------------------------------------------- widget

/// Rembo the tape recorder, alive and touchable.
///  * plays the loop that matches [mood] (breathing, spinning reels, thinking...)
///  * tap his body: squash and hop; tap an eye: he squeezes it shut
///  * four taps within 1.6 seconds: he celebrates
///  * drag sideways across him: the reels rewind and fast-forward under your
///    finger, and keep spinning a little when you let go
///  * [greet] makes him wave once when he first appears
/// With "reduce animations" on he stays on the first frame.
class RemboView extends StatefulWidget {
  const RemboView({super.key, this.mood = RemboMood.idle, this.width = 250, this.greet = false});
  final RemboMood mood;
  final double width;
  final bool greet;

  @override
  State<RemboView> createState() => _RemboViewState();
}

class _RemboViewState extends State<RemboView> with SingleTickerProviderStateMixin {
  RemboSheets? _sheets;
  late final Ticker _ticker = createTicker(_tick);
  Duration _last = Duration.zero;

  // What is showing now.
  String _clip = 'idle';
  ui.Image? _image;
  double _f = 0; // position inside the clip, in frames
  String? _busy; // a one-shot reaction (tap, poke, wave, celebrate, spin) in progress
  // Crossfade between two clips (140 ms).
  ui.Image? _prevImage;
  String? _prevClip;
  int _prevFrame = 0;
  double _mix = 1;
  // Drag (spin).
  double _spin = 0, _vel = 0;
  bool _dragging = false;
  Offset? _down;
  bool _moved = false;
  final _taps = <int>[]; // milliseconds of recent taps
  bool _disposed = false;

  String get _moodClip => switch (widget.mood) {
        RemboMood.idle => 'idle',
        RemboMood.listen => 'listen',
        RemboMood.think => 'think',
        RemboMood.error => 'error',
        RemboMood.celebrate => 'idle',
      };

  @override
  void initState() {
    super.initState();
    RemboSheets.load().then((s) {
      if (_disposed) return;
      _sheets = s;
      _start(widget.greet ? 'wave' : (widget.mood == RemboMood.celebrate ? 'celebrate' : _moodClip));
      _ticker.start();
    }).catchError((_) {/* no sheets: the still image stays */});
  }

  @override
  void didUpdateWidget(RemboView old) {
    super.didUpdateWidget(old);
    if (old.mood != widget.mood && _sheets != null) {
      if (widget.mood == RemboMood.celebrate) {
        _play('celebrate');
      } else if (_busy == null) {
        _start(_moodClip);
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _ticker.dispose();
    super.dispose();
  }

  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// Switch to a clip: load its sheet, then crossfade to it.
  Future<void> _start(String clip) async {
    final sheets = _sheets!;
    _wanted = clip;
    final img = await sheets.image(clip);
    if (_disposed || _wanted != clip) return;
    if (_image != null) {
      _prevImage = _image;
      _prevClip = _clip;
      _prevFrame = _frame();
      _mix = 0;
    }
    _image = img;
    _clip = clip;
    _f = 0;
  }

  String? _wanted;
  int _lastShown = -1;

  /// A one-shot reaction; afterwards we go back to the mood's loop.
  void _play(String clip) {
    if (_sheets == null || _still) return;
    if (_busy == clip) return;
    _busy = clip;
    _start(clip);
  }

  int _frame() {
    final k = _sheets!.clips[_clip]!;
    if (_clip == 'spin') return ((_spin.floor() % k.frames) + k.frames) % k.frames;
    return math.min(k.frames - 1, _f.floor());
  }

  void _tick(Duration now) {
    final dt = math.min(.1, (now - _last).inMicroseconds / 1e6);
    _last = now;
    final sheets = _sheets;
    if (sheets == null || _image == null || !mounted) return;
    final k = sheets.clips[_clip]!;
    if (_clip == 'spin') {
      if (!_dragging) {
        _spin += _vel * dt;
        _vel *= math.pow(.12, dt); // keeps 12 percent of its speed after a second
        if (_vel.abs() < 4 && _wanted == 'spin') {
          _busy = null;
          _start(_moodClip);
        }
      }
    } else if (_still) {
      _f = 0;
      if (!k.loop && _wanted == _clip) {
        _busy = null;
        _start(_moodClip);
      }
    } else {
      _f += dt * k.fps;
      if (_f >= k.frames) {
        if (k.loop) {
          _f %= k.frames;
        } else {
          _f = (k.frames - 1).toDouble();
          if (_wanted == _clip) {
            _busy = null;
            _start(_moodClip);
          }
        }
      }
    }
    if (_prevImage != null) {
      _mix += dt / .14;
      if (_mix >= 1) _prevImage = null;
    }
    // Sprite frames change at 8 to 16 per second, the ticker runs at 60:
    // rebuild only when what is on screen is different from last time.
    final shown = _frame() * 4 + (_prevImage == null ? 0 : 1) + (_prevImage == null ? 0 : (_mix * 20).floor() * 1000);
    if (shown == _lastShown && !_dragging && _clip != 'spin') return;
    _lastShown = shown;
    setState(() {});
  }

  // -------------------------------------------------------------- touch

  Offset _frac(Offset p) => Offset(p.dx / widget.width, p.dy / widget.width);

  bool _inBox(Offset f, List<double> b, {double padL = 0, double padR = 0}) =>
      f.dx >= b[0] - padL && f.dx <= b[2] + padR && f.dy >= b[1] && f.dy <= b[3];

  void _onDown(PointerDownEvent e) {
    final s = _sheets;
    if (s == null || _still) return;
    final f = _frac(e.localPosition);
    if (!_inBox(f, s.body, padL: .12, padR: .1)) return; // not on Rembo
    _down = e.localPosition;
    _moved = false;
  }

  void _onMove(PointerMoveEvent e) {
    final d = _down;
    if (d == null) return;
    final dx = e.localPosition.dx - d.dx;
    if (!_moved) {
      if (dx.abs() < 8) return; // a tap, not yet a drag
      _moved = true;
      _dragging = true;
      _busy = 'spin';
      _spin = 0;
      _start('spin');
    }
    final q = e.delta.dx * .35; // 0.35 frames per pixel
    _spin += q;
    final dt = math.max(.001, e.timeStamp.inMicroseconds / 1e6 - _lastMove);
    _lastMove = e.timeStamp.inMicroseconds / 1e6;
    _vel = _vel * .6 + .4 * (q / math.min(dt, .1)).clamp(-220.0, 220.0);
  }

  double _lastMove = 0;

  void _onUp(PointerUpEvent e) {
    final s = _sheets;
    final d = _down;
    _down = null;
    _dragging = false;
    if (s == null || d == null || _moved) return;
    final f = _frac(d);
    final now = DateTime.now().millisecondsSinceEpoch;
    _taps
      ..removeWhere((t) => now - t > 1600)
      ..add(now);
    HapticFeedback.lightImpact();
    if (_taps.length >= 4) {
      _taps.clear();
      _play('celebrate');
    } else if (_inBox(f, s.eyes)) {
      _play('poke');
    } else {
      _play('tap');
    }
  }

  // ---------------------------------------------------------------- draw

  String get _label => switch (widget.mood) {
        RemboMood.idle => 'Rembo the tape recorder. Tap him, or drag to rewind.',
        RemboMood.listen => 'Rembo listening',
        RemboMood.think => 'Rembo concentrating',
        RemboMood.error => 'Rembo with tangled tape',
        RemboMood.celebrate => 'Rembo cheering',
      };

  @override
  Widget build(BuildContext context) {
    final w = widget.width;
    final sheets = _sheets;
    final img = _image;
    final child = (sheets == null || img == null)
        // While the first sheet decodes (or if there are none), show a still.
        ? Image.asset('assets/img/mx-think.webp', width: w, excludeFromSemantics: true)
        : CustomPaint(
            size: Size.square(w),
            painter: _RemboPainter(
              sheets: sheets,
              clip: _clip,
              image: img,
              frame: _frame(),
              prevClip: _prevImage == null ? null : _prevClip,
              prevImage: _prevImage,
              prevFrame: _prevFrame,
              mix: _mix.clamp(0, 1),
            ),
          );
    // The floor shadow is not in the frames: it stays still under Rembo.
    final night = Theme.of(context).brightness == Brightness.dark;
    final drawn = Stack(alignment: Alignment.center, children: [
      Image.asset('assets/rembo/${night ? 'night-' : ''}shadow.webp', width: w, excludeFromSemantics: true),
      child,
    ]);
    return Semantics(
      label: _label,
      button: true,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _onDown,
        onPointerMove: _onMove,
        onPointerUp: _onUp,
        onPointerCancel: (_) {
          _down = null;
          _dragging = false;
        },
        child: RepaintBoundary(child: SizedBox(width: w, height: w, child: drawn)),
      ),
    );
  }
}

/// Draws one frame of a sprite sheet (and, during a crossfade, the previous
/// clip's frame underneath). A sheet is a grid of equal squares; frame i sits
/// at column i % columns, row i ~/ columns.
class _RemboPainter extends CustomPainter {
  _RemboPainter({
    required this.sheets,
    required this.clip,
    required this.image,
    required this.frame,
    required this.prevClip,
    required this.prevImage,
    required this.prevFrame,
    required this.mix,
  });
  final RemboSheets sheets;
  final String clip;
  final ui.Image image;
  final int frame;
  final String? prevClip;
  final ui.Image? prevImage;
  final int prevFrame;
  final double mix;

  void _draw(Canvas canvas, Size size, String name, ui.Image img, int f, double opacity) {
    final k = sheets.clips[name]!;
    final scale = img.width / (k.columns * k.frameSize); // the sheet may be decoded smaller
    final s = k.frameSize * scale;
    final src = Rect.fromLTWH((f % k.columns) * s, (f ~/ k.columns) * s, s, s);
    canvas.drawImageRect(
      img,
      src,
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.medium
        ..color = Color.fromRGBO(255, 255, 255, opacity),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (prevImage != null && prevClip != null) _draw(canvas, size, prevClip!, prevImage!, prevFrame, 1);
    _draw(canvas, size, clip, image, frame, prevImage == null ? 1 : mix);
  }

  @override
  bool shouldRepaint(_RemboPainter old) => true; // a new frame every tick
}
