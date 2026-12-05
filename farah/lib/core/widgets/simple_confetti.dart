import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

enum BlastDirectionality { directional, explosive }

enum ConfettiControllerState { playing, stopped }

class ConfettiController extends ChangeNotifier {
  ConfettiController({this.duration = const Duration(seconds: 30)});

  final Duration duration;
  ConfettiControllerState _state = ConfettiControllerState.stopped;
  Timer? _timer;
  bool _disposed = false;

  ConfettiControllerState get state => _state;
  bool get isPlaying => _state == ConfettiControllerState.playing;

  void play() {
    if (_disposed) return;
    _timer?.cancel();
    _state = ConfettiControllerState.playing;
    _timer = Timer(duration, stop);
    notifyListeners();
  }

  void stop() {
    _timer?.cancel();
    if (_disposed || _state == ConfettiControllerState.stopped) return;
    _state = ConfettiControllerState.stopped;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}

class _Particle {
  double x, y, vx, vy, w, h, rot, rotSpeed, life;
  double age = 0;
  Color color;
  _Particle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.w,
    required this.h,
    required this.rot,
    required this.rotSpeed,
    required this.life,
    required this.color,
  });
}

class ConfettiWidget extends StatefulWidget {
  const ConfettiWidget({
    super.key,
    required this.confettiController,
    this.blastDirectionality = BlastDirectionality.directional,
    this.blastDirection = pi,
    this.emissionFrequency = 0.02,
    this.numberOfParticles = 10,
    this.maxBlastForce = 20,
    this.minBlastForce = 5,
    this.gravity = 0.2,
    this.particleDrag = 0.05,
    this.shouldLoop = false,
    this.colors,
    this.minimumSize = const Size(20, 10),
    this.maximumSize = const Size(30, 15),
    this.child,
  });

  final ConfettiController confettiController;
  final BlastDirectionality blastDirectionality;
  final double blastDirection;
  final double emissionFrequency;
  final int numberOfParticles;
  final double maxBlastForce;
  final double minBlastForce;
  final double gravity;
  final double particleDrag;
  final bool shouldLoop;
  final List<Color>? colors;
  final Size minimumSize;
  final Size maximumSize;
  final Widget? child;

  @override
  State<ConfettiWidget> createState() => _ConfettiWidgetState();
}

class _ConfettiWidgetState extends State<ConfettiWidget>
    with SingleTickerProviderStateMixin {
  static const List<Color> _defaultColors = [
    Colors.green,
    Colors.blue,
    Colors.pink,
    Colors.orange,
    Colors.purple,
  ];

  final Random _rnd = Random();
  final List<_Particle> _ps = [];
  late final Ticker _ticker;
  Duration _last = Duration.zero;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick);
    widget.confettiController.addListener(_onController);
    if (widget.confettiController.isPlaying) _start();
  }

  @override
  void didUpdateWidget(covariant ConfettiWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.confettiController != widget.confettiController) {
      oldWidget.confettiController.removeListener(_onController);
      widget.confettiController.addListener(_onController);
    }
  }

  @override
  void dispose() {
    widget.confettiController.removeListener(_onController);
    _ticker.dispose();
    super.dispose();
  }

  void _onController() {
    if (widget.confettiController.isPlaying) _start();
  }

  void _start() {
    if (!_ticker.isActive) {
      _last = Duration.zero;
      _ticker.start();
    }
  }

  void _emit() {
    final colors = widget.colors ?? _defaultColors;
    for (int i = 0; i < widget.numberOfParticles; i++) {
      final force = widget.minBlastForce +
          _rnd.nextDouble() * (widget.maxBlastForce - widget.minBlastForce);
      final angle = widget.blastDirectionality == BlastDirectionality.explosive
          ? _rnd.nextDouble() * 2 * pi
          : widget.blastDirection + (_rnd.nextDouble() - 0.5) * 0.8;
      final speed = force * 35;
      _ps.add(_Particle(
        x: 0,
        y: 0,
        vx: cos(angle) * speed,
        vy: sin(angle) * speed,
        w: widget.minimumSize.width +
            _rnd.nextDouble() *
                (widget.maximumSize.width - widget.minimumSize.width),
        h: widget.minimumSize.height +
            _rnd.nextDouble() *
                (widget.maximumSize.height - widget.minimumSize.height),
        rot: _rnd.nextDouble() * 2 * pi,
        rotSpeed: (_rnd.nextDouble() - 0.5) * 12,
        life: 3.5 + _rnd.nextDouble(),
        color: colors[_rnd.nextInt(colors.length)],
      ));
    }
  }

  void _onTick(Duration elapsed) {
    final double dt =
        ((elapsed - _last).inMicroseconds / 1e6).clamp(0.0, 0.05).toDouble();
    _last = elapsed;
    final frames = dt * 60;

    if (widget.confettiController.isPlaying &&
        _rnd.nextDouble() < widget.emissionFrequency * frames) {
      _emit();
    }

    final drag = pow(1 - widget.particleDrag, frames).toDouble();
    for (final p in _ps) {
      p.age += dt;
      p.vx *= drag;
      p.vy = p.vy * drag + widget.gravity * 3000 * dt;
      p.x += p.vx * dt;
      p.y += p.vy * dt;
    }
    _ps.removeWhere((p) => p.age > p.life);

    if (_ps.isEmpty && !widget.confettiController.isPlaying) {
      _ticker.stop();
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _ConfettiPainter(List<_Particle>.of(_ps)),
      child: widget.child,
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.ps);
  final List<_Particle> ps;

  @override
  void paint(Canvas canvas, Size size) {
    final origin = size.center(Offset.zero);
    final paint = Paint();
    for (final p in ps) {
      final a = (p.life - p.age).clamp(0.0, 1.0).toDouble();
      paint.color = p.color.withValues(alpha: a);
      canvas.save();
      canvas.translate(origin.dx + p.x, origin.dy + p.y);
      canvas.rotate(p.rot + p.rotSpeed * p.age);
      canvas.drawRect(
        Rect.fromCenter(center: Offset.zero, width: p.w, height: p.h),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter oldDelegate) => true;
}
