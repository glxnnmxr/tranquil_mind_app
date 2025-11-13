import 'dart:async';
import 'dart:ui' as ui;
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flame_audio/flame_audio.dart';

class SoothingWavesGamePage extends StatefulWidget {
  const SoothingWavesGamePage({super.key});

  @override
  State<SoothingWavesGamePage> createState() => _SoothingWavesGamePageState();
}

class _SoothingWavesGamePageState extends State<SoothingWavesGamePage> {
  final math.Random _rand = math.Random();

  double _screenW = 0;
  double _screenH = 0;
  bool _paused = false;
  bool _showMenu = true;
  bool _showTips = false;
  int _tipsRemaining = 5; 
  bool _musicOn = true; 
  bool _sfxOn = true; 
  final List<_Ripple> _ripples = [];
  final List<_Lotus> _lotuses = [];
  Timer? _loopTimer;
  Timer? _tipsTimer;
  AudioPlayer? _bgm;
  bool _bgmStarted = false;

  @override
  void initState() {
    super.initState();
    FlameAudio.audioCache.load('waves_water_sfx.wav');
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    _tipsTimer?.cancel();
    _stopBgm();
    _bgm?.dispose();
    super.dispose();
  }

  void _ensureLotuses() {
    if (_screenW <= 0 || _screenH <= 0) return;
    if (_lotuses.isNotEmpty) return;
    final int count = 12; 
    for (int i = 0; i < count; i++) {
      final bool pickPink = _rand.nextBool();
      final String asset =
          pickPink
              ? 'lib/images/game_images/pink_lotus.png'
              : 'lib/images/game_images/voilet_lotus.png';
      final double size = 44 + _rand.nextDouble() * 24;
      final double x = 24 + _rand.nextDouble() * (_screenW - 48);
      final double y = 120 + _rand.nextDouble() * (_screenH - 240);
      final double basePhase = _rand.nextDouble() * math.pi * 2;
      final double driftX = (_rand.nextDouble() - 0.5) * 8; 
      final double driftY = (_rand.nextDouble() - 0.5) * 4; 
      _lotuses.add(
        _Lotus(
          asset: asset,
          size: size,
          x: x,
          y: y,
          vx: driftX,
          vy: driftY,
          phase: basePhase,
        ),
      );
    }
  }

  void _startLoop() {
    _loopTimer?.cancel();
    _loopTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      _tick(1 / 60);
    });
  }

  void _startTipsCountdown() {
    _tipsTimer?.cancel();
    setState(() {
      _showTips = true;
      _tipsRemaining = 5;
    });
    _tipsTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_tipsRemaining <= 1) {
        t.cancel();
        setState(() {
          _showTips = false;
        });
        _startBgmLoop();
      } else {
        setState(() {
          _tipsRemaining -= 1;
        });
      }
    });
  }

  Future<void> _ensureBgm() async {
    _bgm ??= AudioPlayer();
    await _bgm!.setReleaseMode(ReleaseMode.loop);
    await _bgm!.setVolume(0.6);
  }

  Future<void> _startBgmLoop() async {
    if (!_musicOn) return;
    await _ensureBgm();
    if (!_bgmStarted) {
      await _bgm!.play(AssetSource('audio/waves_game_bgm.mp3'));
      _bgmStarted = true;
    } else {
      await _bgm!.resume();
    }
  }

  Future<void> _pauseBgm() async {
    if (_bgmStarted) {
      await _bgm?.pause();
    }
  }

  Future<void> _resumeBgm() async {
    if (!_musicOn) return;
    if (_bgmStarted) {
      await _bgm?.resume();
    } else {
      await _startBgmLoop();
    }
  }

  Future<void> _stopBgm() async {
    await _bgm?.stop();
    _bgmStarted = false;
  }

  void _onTogglePause() {
    setState(() => _paused = !_paused);
    if (_paused) {
      _pauseBgm();
    } else if (!_showMenu && !_showTips) {
      _resumeBgm();
    }
  }

  void _onResume() {
    setState(() => _paused = false);
    if (!_showMenu && !_showTips) {
      _resumeBgm();
    }
  }

  void _onToggleMusic() {
    setState(() => _musicOn = !_musicOn);
    if (!_musicOn) {
      _pauseBgm();
    } else if (!_paused && !_showMenu && !_showTips) {
      _resumeBgm();
    }
  }

  void _onExit() {
    _stopBgm();
    Navigator.of(context).pop();
  }

  void _tick(double dt) {
    if (_paused) {
      if (mounted) setState(() {});
      return;
    }
    for (final r in _ripples) {
      r.age += dt;
    }
    _ripples.removeWhere((r) => r.opacity <= 0);

    for (final l in _lotuses) {
      l.phase += dt * 0.8;
      final double bob = math.sin(l.phase) * 0.25; 

      l.x += l.vx * dt;
      l.y += l.vy * dt + bob;

      final double left = l.size / 2 + 8;
      final double right = _screenW - l.size / 2 - 8;
      final double top = l.size / 2 + 88; 
      final double bottom = _screenH - l.size / 2 - 18;
      if (l.x < left) {
        l.x = left;
        l.vx = l.vx.abs() * 0.6;
      } else if (l.x > right) {
        l.x = right;
        l.vx = -l.vx.abs() * 0.6;
      }
      if (l.y < top) {
        l.y = top;
        l.vy = l.vy.abs() * 0.6;
      } else if (l.y > bottom) {
        l.y = bottom;
        l.vy = -l.vy.abs() * 0.6;
      }
    }

    for (final r in _ripples) {
      final double ring = r.radius;
      const double thickness = 18.0;
      for (final l in _lotuses) {
        final double dx = l.x - r.cx;
        final double dy = l.y - r.cy;
        final double d = math.sqrt(dx * dx + dy * dy);
        if (d > 2) {
          if ((d - ring).abs() < thickness) {
            final double strength = 12.0 * r.opacity;
            final double ux = dx / d;
            final double uy = dy / d;
            l.vx += ux * strength * 0.25; 
            l.vy += uy * strength * 0.2;
          }
        } else {
          l.vx += (_rand.nextDouble() - 0.5) * 0.5;
          l.vy += (_rand.nextDouble() - 0.5) * 0.5;
        }
      }
    }

    if (mounted) setState(() {});
  }

  void _onTapDown(TapDownDetails d) {
    _addRipple(d.localPosition);
  }

  void _onPanDown(DragDownDetails d) {
    _addRipple(d.localPosition);
  }

  void _addRipple(Offset p) {
    if (_showMenu || _showTips || _paused || _screenW <= 0 || _screenH <= 0)
      return;
    final double maxR = math.sqrt(_screenW * _screenW + _screenH * _screenH);
    _ripples.add(_Ripple(cx: p.dx, cy: p.dy, maxRadius: maxR));
    if (_sfxOn) {
      FlameAudio.play('waves_water_sfx.wav', volume: 0.8);
    }
    if (_ripples.length > 24) {
      _ripples.removeRange(0, _ripples.length - 24);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        _screenW = c.maxWidth;
        _screenH = c.maxHeight;
        _ensureLotuses();
        if (_loopTimer == null) _startLoop();
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: const Color(0xFFF7F8FA),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            leading:
                (!(_showMenu || _showTips))
                    ? IconButton(
                      tooltip: _paused ? 'Resume' : 'Pause',
                      icon: Icon(
                        _paused
                            ? HugeIcons.strokeRoundedPlay
                            : HugeIcons.strokeRoundedPause,
                        color: Colors.blue,
                        size: 30,
                      ),
                      onPressed: _onTogglePause,
                    )
                    : null,
            actions: const [],
            centerTitle: true,
            title: null,
          ),
          body: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _onTapDown,
            onPanDown: _onPanDown,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const _OceanBackground(),
                RepaintBoundary(
                  child: CustomPaint(painter: _RipplesPainter(_ripples)),
                ),
                ..._lotuses.map((l) => _LotusWidget(l: l)).toList(),
                if (_showMenu)
                  _MainMenu(
                    onStart: () {
                      setState(() {
                        _showMenu = false;
                        _paused = false;
                      });
                      _startTipsCountdown();
                    },
                    onExit: _onExit,
                  ),
                if (_showTips) _QuickTipsOverlay(remaining: _tipsRemaining),
                if (_paused)
                  _PauseOverlay(
                    onResume: _onResume,
                    musicOn: _musicOn,
                    sfxOn: _sfxOn,
                    onToggleMusic: _onToggleMusic,
                    onToggleSfx: () => setState(() => _sfxOn = !_sfxOn),
                    onExit: _onExit,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuickTipsOverlay extends StatelessWidget {
  final int remaining;
  const _QuickTipsOverlay({required this.remaining});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.25),
                    Colors.black.withOpacity(0.15),
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(24),
              constraints: const BoxConstraints(maxWidth: 460),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.96),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.tips_and_updates,
                        color: Color(0xFF40C4FF),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Quick Tips',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2E3A59),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _tipLine('Tap anywhere to create soft ripples.'),
                  const SizedBox(height: 6),
                  _tipLine('Ripples gently nudge nearby lotus flowers.'),
                  const SizedBox(height: 6),
                  _tipLine('Pause anytime using the top-left button.'),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF40C4FF).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.timer,
                              color: Color(0xFF40C4FF),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Starting in $remaining',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF2E3A59),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tipLine(String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(Icons.waves, color: Color(0xFF40C4FF), size: 18),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: const Color(0xFF2E3A59),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}


class _PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final bool musicOn;
  final bool sfxOn;
  final VoidCallback onToggleMusic;
  final VoidCallback onToggleSfx;
  final VoidCallback onExit;
  const _PauseOverlay({
    required this.onResume,
    required this.musicOn,
    required this.sfxOn,
    required this.onToggleMusic,
    required this.onToggleSfx,
    required this.onExit,
  });
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xAAb2fefa), Color(0xAA0ed2f7)],
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(color: const Color(0xFF81D4FA), width: 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        HugeIcons.strokeRoundedPause,
                        color: Color(0xFF0277BD),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Paused',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF01579B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onResume,
                      icon: const Icon(HugeIcons.strokeRoundedPlay),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0288D1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      label: Text(
                        'Resume',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onToggleMusic,
                      icon: Icon(musicOn ? Icons.music_note : Icons.music_off),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF0288D1)),
                        foregroundColor: const Color(0xFF0288D1),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      label: Text(
                        'Music: ${musicOn ? 'On' : 'Off'}',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onToggleSfx,
                      icon: Icon(sfxOn ? Icons.graphic_eq : Icons.volume_off),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF0288D1)),
                        foregroundColor: const Color(0xFF0288D1),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      label: Text(
                        'SFX: ${sfxOn ? 'On' : 'Off'}',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onExit,
                      icon: const Icon(Icons.exit_to_app),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Color(0xFF0288D1)),
                        foregroundColor: const Color(0xFF0288D1),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      label: Text(
                        'Quit',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MainMenu extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onExit;
  const _MainMenu({required this.onStart, required this.onExit});
  @override
  Widget build(BuildContext context) {
    return Positioned.fill(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xAAb2fefa), Color(0xAA0ed2f7)],
                ),
              ),
            ),
          ),
          const Positioned.fill(child: _MenuWaveLines()),
          Positioned(
            top: MediaQuery.of(context).padding.top + 32,
            right: -6,
            child: Opacity(
              opacity: 0.18,
              child: Image.asset(
                'lib/images/icons/wave.png',
                width: 120,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          Positioned(
            bottom: 36,
            left: -8,
            child: Opacity(
              opacity: 0.18,
              child: Image.asset(
                'lib/images/icons/wave.png',
                width: 110,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          Positioned(
            bottom: 96,
            right: 24,
            child: Opacity(
              opacity: 0.14,
              child: Image.asset(
                'lib/images/game_images/pink_lotus.png',
                width: 42,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          Positioned(
            top: 120,
            left: 22,
            child: Opacity(
              opacity: 0.14,
              child: Image.asset(
                'lib/images/game_images/voilet_lotus.png',
                width: 46,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Opacity(
                            opacity: 0.9,
                            child: Image.asset(
                              'lib/images/icons/wave.png',
                              width: 60,
                              height: 60,
                              fit: BoxFit.contain,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Soothing Waves',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 26,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF01579B),
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap to send gentle ripples across a calm ocean.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF1D3557),
                              fontSize: 13.5,
                              height: 1.35,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 22),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: onStart,
                              icon: const Icon(HugeIcons.strokeRoundedPlay),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0288D1),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              label: Text(
                                'Start',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: onExit,
                              icon: const Icon(Icons.exit_to_app),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(
                                  color: Color(0xFF0288D1),
                                ),
                                foregroundColor: const Color(0xFF0288D1),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              label: Text(
                                'Exit',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuWaveLines extends StatelessWidget {
  const _MenuWaveLines();
  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: CustomPaint(painter: _MenuWaveLinesPainter()));
  }
}

class _MenuWaveLinesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Colors.white.withOpacity(0.32);
    for (double y = 24; y < size.height; y += 34) {
      final path = Path();
      for (double x = 0; x <= size.width; x += 16) {
        final dy = math.sin((x + y) * 0.02) * 2.0;
        if (x == 0) {
          path.moveTo(x, y + dy);
        } else {
          path.lineTo(x, y + dy);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _OceanBackground extends StatelessWidget {
  const _OceanBackground();
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFb2fefa), Color(0xFF0ed2f7)],
        ),
      ),
    );
  }
}

class _Ripple {
  final double cx;
  final double cy;
  final double maxRadius;
  double age = 0; 
  _Ripple({required this.cx, required this.cy, required this.maxRadius});

  double get radius => age * 160; 
  double get opacity {
    final double life = radius / (maxRadius * 0.9);
    final double o = 1.0 - life.clamp(0.0, 1.0);
    return o * 0.55; 
  }
}

class _RipplesPainter extends CustomPainter {
  final List<_Ripple> ripples;
  _RipplesPainter(this.ripples);
  @override
  void paint(Canvas canvas, Size size) {
    final Paint stroke =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = Colors.white.withOpacity(0.9);
    final Paint stroke2 =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = Colors.white.withOpacity(0.6);

    for (final r in ripples) {
      final double a = r.opacity;
      if (a <= 0) continue;
      stroke.color = Colors.white.withOpacity(a);
      stroke2.color = Colors.white.withOpacity(a * 0.8);
      canvas.drawCircle(Offset(r.cx, r.cy), r.radius, stroke);
      canvas.drawCircle(
        Offset(r.cx, r.cy),
        math.max(0, r.radius - 10),
        stroke2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RipplesPainter oldDelegate) => true;
}

class _Lotus {
  final String asset;
  final double size;
  double x;
  double y;
  double vx;
  double vy;
  double phase;
  _Lotus({
    required this.asset,
    required this.size,
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.phase,
  });
}

class _LotusWidget extends StatelessWidget {
  final _Lotus l;
  const _LotusWidget({required this.l});
  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: l.x - l.size / 2,
      top: l.y - l.size / 2,
      width: l.size,
      height: l.size,
      child: IgnorePointer(
        child: Opacity(
          opacity: 0.95,
          child: Image.asset(
            l.asset,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
