import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';

class SandFlowGamePage extends StatefulWidget {
  const SandFlowGamePage({super.key});

  @override
  State<SandFlowGamePage> createState() => _SandFlowGamePageState();
}

class _SandFlowGamePageState extends State<SandFlowGamePage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  final List<_SandStroke> _strokes = <_SandStroke>[];
  DateTime _lastTick = DateTime.now();
  final math.Random _rand = math.Random();
  final List<_Grain> _bgGrains = <_Grain>[]; 
  Size? _bgSize;
  final Map<int, _SandStroke> _activeStrokes =
      <int, _SandStroke>{}; 
  bool _paused = false;
  bool _musicEnabled = true; 
  bool _sfxEnabled = true;
  bool _drawSfxPlaying = false;
  AudioPlayer? _sfxPlayer; 
  late final AudioPlayer _bgmPlayer; 
  bool _bgmPlaying = false;


  static const _bgTop = Color(0xFFF3E8D7);
  static const _bgBottom = Color(0xFFE9D5B2);
  static const _sandBase = Color(0xFFBFA27A);

  @override
  void initState() {
    super.initState();
    _bgmPlayer = AudioPlayer();
    
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 1000),
          )
          ..addListener(_tick)
          ..repeat();
   
    if (_musicEnabled) {
      _startBgm();
    }
  }

  void _tick() {
    if (_paused) return; 
    final now = DateTime.now();
    final dt = now.difference(_lastTick).inMilliseconds / 1000.0; 
    _lastTick = now;

    bool changed = false;
    for (final s in _strokes) {
  
      final newGlow = (s.glow - dt * 2.0).clamp(2.0, 16.0);
      final newAlpha = (s.alpha - dt * 0.05).clamp(0.35, 1.0);
      if (newGlow != s.glow || newAlpha != s.alpha) {
        s.glow = newGlow;
        s.alpha = newAlpha;
        changed = true;
      }

     
      for (final g in s.grains) {
        if (g.remainingDrift > 0) {
          final stepY = (g.drift.dy * dt).clamp(0.0, g.remainingDrift);
          final stepX = g.drift.dx * dt;
          if (stepY > 0 || stepX.abs() > 0) {
            g.pos = Offset(g.pos.dx + stepX, g.pos.dy + stepY);
            g.remainingDrift -= stepY;
            changed = true;
          }
        }
      }
    }

    if (changed) setState(() {});
  }

  @override
  void dispose() {
    try {
      _sfxPlayer?.stop();
    } catch (_) {}
    _sfxPlayer?.dispose();
    try {
      _bgmPlayer.stop();
    } catch (_) {}
    _bgmPlayer.dispose();
    _controller.dispose();
    super.dispose();
  }

  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        elevation: 0,
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: const Icon(
            HugeIcons.strokeRoundedPauseCircle,
            color: Colors.white,
            size: 30,
          ),
          onPressed: _paused ? null : _pauseGame,
        ),
        title: null,
        centerTitle: false,
        actions: [
          IconButton(
            tooltip: 'Undo',
            icon: const Icon(
              HugeIcons.strokeRoundedUndo,
              color: Colors.white,
              size: 26,
            ),
            onPressed: _strokes.isEmpty ? null : _undoLastStroke,
          ),
        ],
      ),
      body: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _onPointerDown,
        onPointerMove: _onPointerMove,
        onPointerUp: _onPointerUp,
        onPointerCancel: _onPointerCancel,
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [_bgTop, _bgBottom],
            ),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final size = Size(constraints.maxWidth, constraints.maxHeight);
              _ensureBackgroundGrains(size);
              return Stack(
                fit: StackFit.expand,
                children: [
                  CustomPaint(
                    painter: _SandPainter(_strokes, _bgGrains),
                    child: const SizedBox.expand(),
                  ),
                  if (_paused)
                    Positioned.fill(
                      child: Container(color: Colors.black.withOpacity(0.35)),
                    ),
                  if (_paused)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(24),
                        margin: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              HugeIcons.strokeRoundedPauseCircle,
                              color: Color(0xFFED8F03),
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Paused',
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF2E3A59),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF2E3A59),
                                      side: const BorderSide(
                                        color: Color(0xFFED8F03),
                                        width: 1.2,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: Icon(
                                      HugeIcons.strokeRoundedMusicNoteSquare02,
                                      color: const Color(0xFFED8F03),
                                      size: 22,
                                    ),
                                    label: Text(
                                      _musicEnabled ? 'Music On' : 'Music Off',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: const Color(0xFF2E3A59),
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(
                                        () => _musicEnabled = !_musicEnabled,
                                      );
                                      if (_musicEnabled) {
                                        _startBgm();
                                      } else {
                                        _stopBgm();
                                      }
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF2E3A59),
                                      side: const BorderSide(
                                        color: Color(0xFFED8F03),
                                        width: 1.2,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    icon: Icon(
                                      HugeIcons.strokeRoundedMusicNoteSquare01,
                                      color: const Color(0xFFED8F03),
                                      size: 22,
                                    ),
                                    label: Text(
                                      _sfxEnabled ? 'SFX On' : 'SFX Off',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                        color: const Color(0xFF2E3A59),
                                      ),
                                    ),
                                    onPressed: () {
                                      setState(
                                        () => _sfxEnabled = !_sfxEnabled,
                                      );
                                   
                                      if (!_sfxEnabled) {
                                        _stopDrawSfx();
                                      } else if (!_paused &&
                                          _activeStrokes.isNotEmpty) {
                                        _startDrawSfx();
                                      }
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFED8F03),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      elevation: 0,
                                    ),
                                    onPressed: _resumeGame,
                                    child: Text(
                                      'Resume',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF2E3A59),
                                      side: const BorderSide(
                                        color: Color(0xFFED8F03),
                                        width: 1.5,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed:
                                        () => Navigator.of(context).pop(),
                                    child: Text(
                                      'Quit',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                        color: const Color(0xFF2E3A59),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _ensureBackgroundGrains(Size size) {
    if (_bgSize != null &&
        (_bgSize!.width - size.width).abs() < 0.5 &&
        (_bgSize!.height - size.height).abs() < 0.5) {
      return;
    }
    _bgSize = size;
    _bgGrains.clear();
    final area = size.width * size.height;
    int count = (area * 0.00015).round(); 
    if (count < 60) count = 60;
    if (count > 160) count = 160;

    final baseHsl = HSLColor.fromColor(_sandBase);
    for (int i = 0; i < count; i++) {
      final x = _rand.nextDouble() * size.width;
      final y = _rand.nextDouble() * size.height;
      final darker = _rand.nextBool();
      final lightness =
          darker
              ? (baseHsl.lightness * (0.80 + _rand.nextDouble() * 0.08))
              : (baseHsl.lightness * (0.95 + _rand.nextDouble() * 0.03));
      final color = baseHsl.withLightness(lightness.clamp(0.0, 1.0)).toColor();
      final radius = 0.5 + _rand.nextDouble() * 1.2;
      final alpha = 0.015 + _rand.nextDouble() * 0.03; 
      _bgGrains.add(
        _Grain(
          pos: Offset(x, y),
          radius: radius,
          alpha: alpha,
          color: color,
          drift: Offset.zero,
          remainingDrift: 0.0,
        ),
      );
    }
  }

  void _addGrainsForPoint(
    Offset p,
    _SandStroke stroke, {
    int baseCount = 2,
    Offset? prev,
  }) {
    for (int i = 0; i < baseCount; i++) {
      
      Offset pos;
      if (prev != null && (p - prev).distance > 0.01) {
        final dir = (p - prev);
        final len = dir.distance;
        final n =
            len == 0 ? const Offset(0, 1) : Offset(-dir.dy / len, dir.dx / len);
        final side = _rand.nextBool() ? 1.0 : -1.0;
        final normalDist = 1.5 + _rand.nextDouble() * 5.0; 
        final tangentJitter =
            (_rand.nextDouble() - 0.5) * 3.0; 
        final t =
            len == 0 ? const Offset(1, 0) : Offset(dir.dx / len, dir.dy / len);
        pos = p + n * (side * normalDist) + t * tangentJitter;
      } else {
        
        final angle = _rand.nextDouble() * math.pi * 2;
        final radius = 2.0 + _rand.nextDouble() * 6.0;
        pos = Offset(
          p.dx + math.cos(angle) * radius,
          p.dy + math.sin(angle) * radius,
        );
      }
      final r = 0.7 + _rand.nextDouble() * 1.3; 
      final a = 0.06 + _rand.nextDouble() * 0.08; 
      final hsl = HSLColor.fromColor(stroke.color);
      final grainColor =
          hsl.withLightness((hsl.lightness * 0.85).clamp(0.0, 1.0)).toColor();
      stroke.grains.add(
        _Grain(
          pos: pos,
          radius: r,
          alpha: a,
          color: grainColor,
          drift: Offset(
            (_rand.nextDouble() - 0.5) * 4.0,
            6.0 + _rand.nextDouble() * 10.0,
          ),
          remainingDrift: 1.5 + _rand.nextDouble() * 3.0,
        ),
      );
   
      if (_rand.nextDouble() < 0.25) {
        final highlightOffset =
            pos +
            Offset(
              (_rand.nextDouble() - 0.5) * 1.5,
              (_rand.nextDouble() - 0.5) * 1.5,
            );
        final lightHsl = HSLColor.fromColor(
          stroke.color,
        ).withLightness((hsl.lightness * 1.08).clamp(0.0, 1.0));
        stroke.grains.add(
          _Grain(
            pos: highlightOffset,
            radius: r * 0.5,
            alpha: a * 0.6,
            color: lightHsl.toColor(),
            drift: Offset(
              (_rand.nextDouble() - 0.5) * 2.0,
              4.0 + _rand.nextDouble() * 6.0,
            ),
            remainingDrift: 1.0 + _rand.nextDouble() * 2.0,
          ),
        );
      }
    }

    const maxGrains = 600;
    if (stroke.grains.length > maxGrains) {
      stroke.grains.removeRange(0, stroke.grains.length - maxGrains);
    }
  }


  void _onPointerDown(PointerDownEvent e) {
    if (_paused) return;
    final local = e.localPosition;
    final hueJitter = (_rand.nextDouble() * 0.06) - 0.03; 
    final base = HSLColor.fromColor(_sandBase);
    final varied =
        base.withHue((base.hue + hueJitter * 360).clamp(0, 360)).toColor();

    final stroke = _SandStroke(
      points: [local],
      width: 10.0,
      color: varied,
      glow: 12.0,
      alpha: 0.9,
      grains: <_Grain>[],
    );
    _addGrainsForPoint(local, stroke, baseCount: 4);
    _activeStrokes[e.pointer] = stroke;
    _strokes.add(stroke);
    if (_sfxEnabled && _activeStrokes.length == 1) {
    
      _startDrawSfx();
    }
    setState(() {});
  }

  void _onPointerMove(PointerMoveEvent e) {
    if (_paused) return;
    final stroke = _activeStrokes[e.pointer];
    if (stroke == null) return;
    final local = e.localPosition;
    final prev = stroke.points.isNotEmpty ? stroke.points.last : null;
    final dist = prev == null ? double.infinity : (prev - local).distance;
    if (stroke.points.isEmpty || dist > 1.5) {
      stroke.points.add(local);
      final speed = (e.delta.distance).clamp(0.0, 8.0);
      stroke.width = (12.0 - speed).clamp(6.0, 12.0);
      stroke.glow = stroke.glow.clamp(8.0, 16.0);
      stroke.alpha = stroke.alpha.clamp(0.6, 1.0);
      _addGrainsForPoint(
        local,
        stroke,
        baseCount: dist > 8 ? 3 : 2,
        prev: prev,
      );
      setState(() {});
    }
  }

  void _onPointerUp(PointerUpEvent e) {
    _activeStrokes.remove(e.pointer);
    if (_activeStrokes.isEmpty) {
      _stopDrawSfx();
    }
  }

  void _onPointerCancel(PointerCancelEvent e) {
    _activeStrokes.remove(e.pointer);
    if (_activeStrokes.isEmpty) {
      _stopDrawSfx();
    }
  }

  void _pauseGame() {
    if (_paused) return;
    setState(() => _paused = true);
    try {
      _controller.stop();
    } catch (_) {}
    _stopDrawSfx();
  }

  void _resumeGame() {
    if (!_paused) return;
    setState(() => _paused = false);
    try {
      _controller.repeat();
    } catch (_) {}
    if (_sfxEnabled && _activeStrokes.isNotEmpty) {
      _startDrawSfx();
    }
  }

  void _undoLastStroke() {
    if (_strokes.isEmpty) return;
    final removed = _strokes.removeLast();
   
    int? keyToRemove;
    _activeStrokes.forEach((key, value) {
      if (identical(value, removed)) keyToRemove = key;
    });
    if (keyToRemove != null) {
      _activeStrokes.remove(keyToRemove);
    }
    if (_activeStrokes.isEmpty) {
      _stopDrawSfx();
    }
    setState(() {});
  }


  Future<void> _startDrawSfx() async {
    if (_drawSfxPlaying || !_sfxEnabled || _paused) return;
    _drawSfxPlaying = true;
    try {
      _sfxPlayer ??= AudioPlayer();
      await _sfxPlayer!.setReleaseMode(ReleaseMode.loop);
      await _sfxPlayer!.setVolume(0.35);
      await _sfxPlayer!.play(AssetSource('audio/sand_flow_sfx.wav'));
    } catch (_) {
      _drawSfxPlaying = false;
    }
  }

  Future<void> _stopDrawSfx() async {
    if (!_drawSfxPlaying) return;
    _drawSfxPlaying = false;
    try {
      await _sfxPlayer?.stop();
    } catch (_) {}
  }

 
  Future<void> _startBgm() async {
    if (_bgmPlaying || !_musicEnabled) return;
    _bgmPlaying = true;
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.4);
      await _bgmPlayer.play(AssetSource('audio/sand_flow_bgm.mp3'));
    } catch (_) {
      _bgmPlaying = false;
    }
  }

  Future<void> _stopBgm() async {
    if (!_bgmPlaying) return;
    _bgmPlaying = false;
    try {
      await _bgmPlayer.stop();
    } catch (_) {}
  }
}

class SandFlowMenuPage extends StatefulWidget {
  const SandFlowMenuPage({super.key});

  @override
  State<SandFlowMenuPage> createState() => _SandFlowMenuPageState();
}

class _SandFlowMenuPageState extends State<SandFlowMenuPage> {
  static const _bgTop = Color(0xFFF3E8D7);
  static const _bgBottom = Color(0xFFE9D5B2);
  static const Color _accent = Color(0xFFED8F03);
  static const Color _baseText = Color(0xFF2E3A59);

  bool _preStart = false;
  int _preStartCount = 5;
  Timer? _preStartTimer;

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _preStartTimer?.cancel();
    super.dispose();
  }

  void _startPreStart() {
    _preStartTimer?.cancel();
    setState(() {
      _preStart = true;
      _preStartCount = 5;
    });
    _preStartTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _preStartCount -= 1;
        if (_preStartCount <= 0) {
          _preStart = false;
          t.cancel();
          _preStartTimer = null;
       
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (_) => const SandFlowGamePage()));
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      extendBodyBehindAppBar: true,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [_bgTop, _bgBottom],
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
              child: const SizedBox.shrink(),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 12.0),
              child: Image.asset(
                'lib/images/icons/sand.png',
                width: 180,
                fit: BoxFit.cover,
                color: Colors.white.withOpacity(0.22),
                colorBlendMode: BlendMode.srcATop,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    'Sand Flow',
                    style: GoogleFonts.poppins(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: _baseText,
                      letterSpacing: 1.0,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: Text(
                    'Draw gentle lines on a zen sand surface.',
                    style: GoogleFonts.poppins(
                      color: Colors.black54,
                      fontSize: 14,
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _menuOption('PLAY', 0, onTap: _startPreStart),
                      const SizedBox(height: 14),
                      _menuOption(
                        'EXIT',
                        1,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const Spacer(),
              ],
            ),
          ),
          if (_preStart) _SandFlowTipsOverlay(count: _preStartCount),
        ],
      ),
    );
  }

  Widget _menuOption(String label, int index, {required VoidCallback onTap}) {
    final bool highlighted =
        index == 0 && !_preStart; 
    final borderColor = highlighted ? _accent : _baseText.withOpacity(0.35);
    final textColor = highlighted ? _accent : _baseText.withOpacity(0.85);
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: borderColor, width: highlighted ? 2 : 1.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          padding: const EdgeInsets.symmetric(vertical: 14),
          foregroundColor: textColor,
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: textColor,
          ),
        ),
      ),
    );
  }
}

class _SandFlowTipsOverlay extends StatelessWidget {
  final int count;
  const _SandFlowTipsOverlay({required this.count});

  @override
  Widget build(BuildContext context) {
    const Color accent = _SandFlowMenuPageState._accent;
    final Color accentLight = const Color(0xFFFFD89B);
    const tips = <_SandTip>[
      _SandTip(icon: Icons.gesture, text: 'Drag to draw flowing sand lines.'),
      _SandTip(
        icon: Icons.pause_circle_outline,
        text: 'Use Pause to toggle music and SFX.',
      ),
      _SandTip(icon: Icons.undo, text: 'Tap Undo to remove the last stroke.'),
    ];
    return Stack(
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.25),
                    Colors.black.withOpacity(0.18),
                  ],
                ),
              ),
            ),
          ),
        ),
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Color(0xFFFFF7E8)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(color: accent, width: 0.6),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.hourglass_bottom, color: accent),
                    const SizedBox(width: 8),
                    Text(
                      'Sand Flow Tips',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _SandFlowMenuPageState._baseText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...tips.map(
                  (t) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(t.icon, color: accent, size: 18),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            t.text,
                            style: GoogleFonts.poppins(
                              color: _SandFlowMenuPageState._baseText,
                              fontSize: 13.5,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accentLight.withOpacity(0.9)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer, color: accent, size: 18),
                      const SizedBox(width: 8),
                      Text(
                        'Starting in $count',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w700,
                          color: accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SandTip {
  final IconData icon;
  final String text;
  const _SandTip({required this.icon, required this.text});
}

class _SandStroke {
  _SandStroke({
    required this.points,
    required this.width,
    required this.color,
    required this.glow,
    required this.alpha,
    required this.grains,
  });

  final List<Offset> points;
  double width;
  Color color;
  double glow; 
  double alpha; 
  final List<_Grain> grains;
}

class _Grain {
  _Grain({
    required this.pos,
    required this.radius,
    required this.alpha,
    required this.color,
    required this.drift,
    required this.remainingDrift,
  });
  Offset pos; 
  final double radius;
  final double alpha;
  final Color color;
  final Offset drift; 
  double remainingDrift; 
}

class _SandPainter extends CustomPainter {
  _SandPainter(this.strokes, this.bgGrains);

  final List<_SandStroke> strokes;
  final List<_Grain> bgGrains;

  @override
  void paint(Canvas canvas, Size size) {
  
    final light = Paint()..color = Colors.white.withOpacity(0.03);
    final dark = Paint()..color = Colors.black.withOpacity(0.02);
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), light);
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.5, size.width, size.height * 0.5),
      dark,
    );

    
    if (bgGrains.isNotEmpty) {
      final bgPaint = Paint()..style = PaintingStyle.fill;
      for (final g in bgGrains) {
        bgPaint.color = g.color.withOpacity(g.alpha);
        canvas.drawCircle(g.pos, g.radius, bgPaint);
      }
    }

    for (final s in strokes) {
   
      if (s.grains.isNotEmpty) {
        final grainPaint = Paint()..style = PaintingStyle.fill;
        for (final g in s.grains) {
          grainPaint.color = g.color.withOpacity(g.alpha);
          canvas.drawCircle(g.pos, g.radius, grainPaint);
        }
      }

      if (s.points.length < 2) {
        
        final p = s.points.first;
        final dotGlow =
            Paint()
              ..color = s.color.withOpacity(0.25 * s.alpha)
              ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.glow);
        final dot =
            Paint()
              ..color = s.color.withOpacity(0.9 * s.alpha)
              ..style = PaintingStyle.fill;
        canvas.drawCircle(p, s.width * 0.8, dotGlow);
        canvas.drawCircle(p, s.width * 0.45, dot);
        continue;
      }

      final path = Path()..moveTo(s.points.first.dx, s.points.first.dy);
     
      for (int i = 1; i < s.points.length - 1; i++) {
        final p0 = s.points[i];
        final p1 = s.points[i + 1];
        final mid = Offset((p0.dx + p1.dx) / 2, (p0.dy + p1.dy) / 2);
        path.quadraticBezierTo(p0.dx, p0.dy, mid.dx, mid.dy);
      }
      path.lineTo(s.points.last.dx, s.points.last.dy);

      final glowPaint =
          Paint()
            ..color = s.color.withOpacity(0.35 * s.alpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.width + 4
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, s.glow);

      final linePaint =
          Paint()
            ..color = s.color.withOpacity(0.95 * s.alpha)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.width
            ..strokeCap = StrokeCap.round
            ..strokeJoin = StrokeJoin.round;

    
      canvas.drawPath(path, glowPaint);
     
      canvas.drawPath(path, linePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SandPainter oldDelegate) {
   
    return true;
  }
}
