import 'dart:math' as math;
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:audioplayers/audioplayers.dart';

enum MixMode { solid, gradient, light }

const Color kAccent = Color(0xFF5C6BC0);

class CalmColorsGamePage extends StatefulWidget {
  const CalmColorsGamePage({super.key});

  @override
  State<CalmColorsGamePage> createState() => _CalmColorsGamePageState();
}

class _CalmColorsGamePageState extends State<CalmColorsGamePage> {
  final List<Color> _palette = [
    const Color(0xFFEF9A9A),
    const Color(0xFFF48FB1),
    const Color(0xFFCE93D8),
    const Color(0xFFB39DDB),
    const Color(0xFF9FA8DA),
    const Color(0xFF90CAF9),
    const Color(0xFF81D4FA),
    const Color(0xFF80DEEA),
    const Color(0xFFA5D6A7),
    const Color(0xFFC5E1A5),
    const Color(0xFFE6EE9C),
    const Color(0xFFFFF59D),
    const Color(0xFFFFE082),
    const Color(0xFFFFCC80),
    const Color(0xFFBCAAA4),
    const Color(0xFFCFD8DC),
  ];

  final Map<int, String> _colorNames = const {
    0xFFEF9A9A: 'Red',
    0xFFF48FB1: 'Pink',
    0xFFCE93D8: 'Purple',
    0xFFB39DDB: 'Deep Purple',
    0xFF9FA8DA: 'Indigo',
    0xFF90CAF9: 'Blue',
    0xFF81D4FA: 'Light Blue',
    0xFF80DEEA: 'Cyan',
    0xFFA5D6A7: 'Green',
    0xFFC5E1A5: 'Light Green',
    0xFFE6EE9C: 'Lime',
    0xFFFFF59D: 'Yellow',
    0xFFFFE082: 'Amber',
    0xFFFFCC80: 'Orange',
    0xFFBCAAA4: 'Brown',
    0xFFCFD8DC: 'Blue Grey',
  };

  final List<Color> _selected = [];

  MixMode _mode = MixMode.gradient;

  bool _paused = false;
  bool _showMenu = true;
  bool _preStart = false;
  int _preStartCount = 5;
  Timer? _preStartTimer;


  AudioPool? _pickPool;
  bool _bgmStarted = false;
  final AudioPlayer _bgmPlayer = AudioPlayer();
  bool _musicOn = true;
  bool _sfxOn = true;

  @override
  void initState() {
    super.initState();
    _initAudio();
  }

  Future<void> _initAudio() async {
    try {
      
      _pickPool = await FlameAudio.createPool(
        'calm_colors_sfx.wav',
        maxPlayers: 3,
      );
    } catch (_) {
     
      try {
        await FlameAudio.audioCache.load('calm_colors_sfx.wav');
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    _preStartTimer?.cancel();
    _pickPool?.dispose();
  
    try {
      _bgmPlayer.stop();
    } catch (_) {}
    _bgmPlayer.dispose();
    super.dispose();
  }

  void _playPickSfx() {
    if (!_sfxOn) return;
    if (_pickPool != null) {
      _pickPool!.start(volume: 0.85);
    } else {
      FlameAudio.play('calm_colors_sfx.wav', volume: 0.85);
    }
  }

  String _nameFor(Color c) => _colorNames[c.value] ?? 'Custom';

  String _nearestNameFor(Color c) {
    Color nearest = _palette.first;
    int best = 1 << 30;
    for (final p in _palette) {
      final dr = c.red - p.red;
      final dg = c.green - p.green;
      final db = c.blue - p.blue;
      final d2 = dr * dr + dg * dg + db * db;
      if (d2 < best) {
        best = d2;
        nearest = p;
      }
    }
    return _nameFor(nearest);
  }

  String get _labelText {
    if (_selected.isEmpty) {
      return 'Tap or drag colors to mix relaxing hues';
    }

    final names = _selected.map(_nearestNameFor).toList(growable: false);
    final preview = names.take(3).join(' + ');
    return names.length > 3 ? 'Mixed: $preview…' : 'Mixed: $preview';
  }

  void _reset() {
    setState(() {
      _selected.clear();
    });
  }

  void _undo() {
    if (_selected.isEmpty) return;
    setState(() {
      _selected.removeLast();
    });
  }

  void _shufflePalette() {
    setState(() {
      _palette.shuffle(math.Random());
    });
  }

  void _togglePause() {
    if (_showMenu || _preStart) return;
    setState(() {
      _paused = !_paused;
    });
  
    try {
      if (_bgmStarted) {
        if (_paused) {
          _bgmPlayer.pause();
        } else {
          _bgmPlayer.resume();
        }
      } else if (!_paused && _musicOn) {
       
        _startBgm();
      }
    } catch (_) {}
  }

  void _beginPreStart() {
    _preStartTimer?.cancel();
    setState(() {
      _showMenu = false;
      _paused = false;
      _preStart = true;
      _preStartCount = 5;
    });

    try {
      _bgmPlayer.stop();
    } catch (_) {}
    _bgmStarted = false;
    _preStartTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _preStartCount -= 1;
        if (_preStartCount <= 0) {
          _preStart = false;
          t.cancel();
          _preStartTimer = null;
          _startBgm();
        }
      });
    });
  }

  Future<void> _startBgm() async {
    if (_bgmStarted) return;
    if (!_musicOn) {
      _bgmStarted = false;
      return;
    }
    try {
      await _bgmPlayer.setReleaseMode(ReleaseMode.loop);
      await _bgmPlayer.setVolume(0.5);
      await _bgmPlayer.play(AssetSource('audio/calm_colors_bgm.mp3'));
      _bgmStarted = true;
    } catch (_) {
      
      _bgmStarted = false;
    }
  }

  void _toggleMusic() {
    setState(() {
      _musicOn = !_musicOn;
    });
    if (!_musicOn) {
      try {
        _bgmPlayer.stop();
      } catch (_) {}
      _bgmStarted = false;
    } else {
      if (!_showMenu && !_preStart && !_paused && !_bgmStarted) {
        _startBgm();
      }
    }
  }

  void _toggleSfx() {
    setState(() {
      _sfxOn = !_sfxOn;
    });
  }

  @override
  Widget build(BuildContext context) {
    final BoxDecoration bg = _buildBackground();

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
        leading:
            (!_showMenu && !_preStart)
                ? IconButton(
                  tooltip: _paused ? 'Resume' : 'Pause',
                  icon: Icon(
                    _paused
                        ? HugeIcons.strokeRoundedPlay
                        : HugeIcons.strokeRoundedPause,
                    color: kAccent,
                  ),
                  onPressed: _togglePause,
                )
                : null,
        actions: [
          if (!_showMenu && !_preStart)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _ActionsCapsule(
                onUndo: _undo,
                onShuffle: _shufflePalette,
                onReset: _reset,
              ),
            ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeInOut,
              decoration: bg,
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                  child: _ModeSelector(
                    mode: _mode,
                    onChanged: (m) => setState(() => _mode = m),
                  ),
                ),
                const SizedBox(height: 8),

                if (_selected.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _SelectedColorsBar(colors: _selected),
                  ),
                if (_selected.isNotEmpty) const SizedBox(height: 8),

                Expanded(
                  child: AbsorbPointer(
                    absorbing: _paused,
                    child: DragTarget<Color>(
                      onWillAccept: (_) => true,
                      onAccept: (c) {
                        setState(() {
                          _selected.add(c);

                          if (_selected.length > 6) {
                            _selected.removeAt(0);
                          }
                        });
                        _playPickSfx();
                      },
                      builder: (context, candidate, rejected) {
                        final bool isDragging = candidate.isNotEmpty;
                        return Align(
                          alignment: const Alignment(0, 0.15),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: BackdropFilter(
                              filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                  horizontal: 16,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.65),
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.06),
                                      blurRadius: 10,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: Text(
                                  _paused
                                      ? 'Paused'
                                      : (isDragging
                                          ? 'Release to add color'
                                          : _labelText),
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF1F2A44),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                Opacity(
                  opacity: _paused ? 0.5 : 1,
                  child: IgnorePointer(
                    ignoring: _paused,
                    child: _PaletteBar(
                      colors: _palette,
                      onTapColor: (c) {
                        setState(() {
                          _selected.add(c);
                          if (_selected.length > 6) {
                            _selected.removeAt(0);
                          }
                        });
                        _playPickSfx();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          if (_showMenu)
            _MainMenuOverlay(
              onStart: _beginPreStart,
              onExit: () => Navigator.of(context).pop(),
            ),
          if (_preStart) _PreStartOverlay(count: _preStartCount),
          if (_paused)
            _PauseOverlay(
              onResume: _togglePause,
              onToggleMusic: _toggleMusic,
              onToggleSfx: _toggleSfx,
              musicOn: _musicOn,
              sfxOn: _sfxOn,
              onExit: () => Navigator.of(context).pop(),
            ),
        ],
      ),
    );
  }

  BoxDecoration _buildBackground() {
  
    if (_selected.isEmpty) {
      return const BoxDecoration(color: Colors.white);
    }

  
    switch (_mode) {
      case MixMode.solid:
        final avg = _average(_selected);
        return BoxDecoration(color: _tint(avg, 0.08));
      case MixMode.gradient:
        final colors =
            _selected.length == 1
                ? [_tint(_selected.first, 0.05), _tint(_selected.first, 0.2)]
                : _selected.map((c) => _tint(c, 0.08)).toList(growable: false);
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: colors,
          ),
        );
      case MixMode.light:
        final avg = _average(_selected);
        return BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [_tint(avg, 0.25), _tint(avg, 0.4)],
          ),
        );
    }
  }

  Color _average(List<Color> list) {
    if (list.isEmpty) return Colors.transparent;
    int r = 0, g = 0, b = 0;
    for (final c in list) {
      r += c.red;
      g += c.green;
      b += c.blue;
    }
    final n = list.length;
    return Color.fromARGB(
      255,
      (r / n).round(),
      (g / n).round(),
      (b / n).round(),
    );
  }

  Color _tint(Color c, double amount) =>
      Color.lerp(c, Colors.white, amount) ?? c;
}

class _MainMenuOverlay extends StatefulWidget {
  final VoidCallback onStart;
  final VoidCallback onExit;
  const _MainMenuOverlay({required this.onStart, required this.onExit});

  @override
  State<_MainMenuOverlay> createState() => _MainMenuOverlayState();
}

class _MainMenuOverlayState extends State<_MainMenuOverlay> {
  void _tap(int idx) {
    switch (idx) {
      case 0:
        widget.onStart();
        break;
      case 1:
        widget.onExit();
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = kAccent;
    final baseColor = const Color(0xFF22215B);
    return Stack(
      fit: StackFit.expand,
      children: [
      
        Positioned.fill(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: const SizedBox.shrink(),
          ),
        ),
        
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(0xF0FCE7F3), 
                Color(0xF0E3F2FD), 
                Color(0xF0E0F7FA), 
              ],
            ),
          ),
        ),
       
        const Positioned.fill(child: _SoftBubbles()),
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 18),
              // Title
              Center(
                child: Text(
                  'Calm Colors',
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: baseColor,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Find your mood by mixing soothing hues',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF5B6477),
                    fontSize: 14,
                    height: 1.3,
                  ),
                ),
              ),
              const SizedBox(height: 18),
            
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: _ColorMixHero(),
              ),
              const Spacer(),
              // Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => _tap(0),
                        icon: const Icon(HugeIcons.strokeRoundedPlay),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            vertical: 16,
                            horizontal: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 2,
                        ),
                        label: Text(
                          'Start mixing',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton.icon(
                        onPressed: () => _tap(1),
                        icon: const Icon(HugeIcons.strokeRoundedLogoutSquare01),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF1F2A44),
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                            horizontal: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        label: Text(
                          'Exit',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorMixHero extends StatelessWidget {
  const _ColorMixHero();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Color(0xFFF6F8FF)],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.6), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: Stack(
          children: [
           
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      kAccent.withOpacity(0.04),
                      const Color(0xFF80DEEA).withOpacity(0.05),
                    ],
                  ),
                ),
              ),
            ),
            Align(
              alignment: const Alignment(-0.35, 0.1),
              child: _HeroBubble(
                color: const Color(0xFFF48FB1).withOpacity(0.85),
                size: 110,
              ),
            ),
            Align(
              alignment: const Alignment(0.2, -0.1),
              child: _HeroBubble(
                color: const Color(0xFF81D4FA).withOpacity(0.85),
                size: 120,
              ),
            ),
            Align(
              alignment: const Alignment(0.55, 0.35),
              child: _HeroBubble(
                color: const Color(0xFFFFE082).withOpacity(0.85),
                size: 90,
              ),
            ),
          
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.6),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.8),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      'Mix to create your ambience',
                      style: GoogleFonts.poppins(
                        color: const Color(0xFF1F2A44),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBubble extends StatelessWidget {
  final Color color;
  final double size;
  const _HeroBubble({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.35),
            blurRadius: 24,
            spreadRadius: 6,
          ),
        ],
        border: Border.all(color: Colors.white, width: 3),
      ),
    );
  }
}

class _SoftBubbles extends StatelessWidget {
  const _SoftBubbles();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(child: CustomPaint(painter: _SoftBubblesPainter()));
  }
}

class _SoftBubblesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paints = <Paint>[
      Paint()..color = const Color(0xFFF48FB1).withOpacity(0.18),
      Paint()..color = const Color(0xFF81D4FA).withOpacity(0.16),
      Paint()..color = const Color(0xFFFFE082).withOpacity(0.16),
      Paint()..color = const Color(0xFFA5D6A7).withOpacity(0.14),
    ];

    void circle(Offset o, double r, Paint p) {
      canvas.drawCircle(o, r, p);
    }

    final w = size.width;
    final h = size.height;
    circle(Offset(w * 0.15, h * 0.25), 70, paints[0]);
    circle(Offset(w * 0.85, h * 0.22), 90, paints[1]);
    circle(Offset(w * 0.75, h * 0.75), 80, paints[2]);
    circle(Offset(w * 0.25, h * 0.8), 65, paints[3]);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PreStartOverlay extends StatelessWidget {
  final int count;
  const _PreStartOverlay({required this.count});

  @override
  Widget build(BuildContext context) {
    const Color accent = kAccent;
    const Color accentLight = Color(0xFFD1D9FF);
    const tips = <_Tip>[
      _Tip(
        icon: Icons.touch_app,
        text: 'Tap a palette circle to add its color.',
      ),
      _Tip(
        icon: Icons.drag_indicator,
        text: 'Drag a color onto the hint box to mix.',
      ),
      _Tip(
        icon: Icons.layers,
        text: 'Use Solid/Gradient/Light to change the mood.',
      ),
      _Tip(
        icon: Icons.undo,
        text: 'Undo, Shuffle, or Reset from the top-right.',
      ),
      _Tip(
        icon: Icons.self_improvement,
        text: 'Breathe slowly, enjoy the colors.',
      ),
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
                    Colors.black.withOpacity(0.22),
                    Colors.black.withOpacity(0.16),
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
                colors: [Colors.white, Color(0xFFF6F8FF)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(color: accentLight.withOpacity(0.8), width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.palette, color: accent),
                    const SizedBox(width: 8),
                    Text(
                      'Quick Tips',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF22215B),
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
                              color: Color(0xFF2E3A59),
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
                    color: accent.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accent.withOpacity(0.35)),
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

class _Tip {
  final IconData icon;
  final String text;
  const _Tip({required this.icon, required this.text});
}

class _PauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onToggleMusic;
  final VoidCallback onToggleSfx;
  final bool musicOn;
  final bool sfxOn;
  final VoidCallback onExit;
  const _PauseOverlay({
    required this.onResume,
    required this.onToggleMusic,
    required this.onToggleSfx,
    required this.musicOn,
    required this.sfxOn,
    required this.onExit,
  });

  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final double maxButtonWidth = math.min(screenW - 80, 360.0);
    final double minButtonWidth = math.min(280.0, maxButtonWidth);

    return Stack(
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
            child: Container(color: Colors.black.withOpacity(0.25)),
          ),
        ),
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.95),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [kAccent.withOpacity(0.08), Colors.white],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Paused',
                        style: GoogleFonts.poppins(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF22215B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Mix mindfully. When you\'re ready, continue.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Align(
                        alignment: Alignment.center,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: minButtonWidth,
                            maxWidth: maxButtonWidth,
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: onResume,
                              icon: const Icon(HugeIcons.strokeRoundedPlay),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: kAccent,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: Text(
                                'Resume',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.center,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: minButtonWidth,
                            maxWidth: maxButtonWidth,
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: onToggleMusic,
                              icon: Icon(
                                musicOn ? Icons.music_note : Icons.music_off,
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                side: BorderSide(color: kAccent),
                                foregroundColor: kAccent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: Text(
                                musicOn ? 'Music: On' : 'Music: Off',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.center,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: minButtonWidth,
                            maxWidth: maxButtonWidth,
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: onToggleSfx,
                              icon: Icon(
                                sfxOn ? Icons.volume_up : Icons.volume_off,
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                side: BorderSide(
                                  color: kAccent.withOpacity(0.7),
                                ),
                                foregroundColor: kAccent.withOpacity(0.9),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: Text(
                                sfxOn ? 'SFX: On' : 'SFX: Off',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.center,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            minWidth: minButtonWidth,
                            maxWidth: maxButtonWidth,
                          ),
                          child: SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: onExit,
                              icon: const Icon(
                                HugeIcons.strokeRoundedLogoutSquare01,
                                color: Color(0xFF1976D2),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                foregroundColor: const Color(0xFF1976D2),
                                side: const BorderSide(
                                  color: Color(0xFF1976D2),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: Text(
                                'Quit',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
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


class _PaletteBar extends StatelessWidget {
  final List<Color> colors;
  final ValueChanged<Color> onTapColor;
  const _PaletteBar({required this.colors, required this.onTapColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Text(
              'Tap or drag colors to mix',
              style: GoogleFonts.poppins(
                color: const Color(0xFF6B7280),
                fontSize: 12,
              ),
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 72,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: colors.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final c = colors[index];
                return GestureDetector(
                  onTap: () => onTapColor(c),
                  child: Draggable<Color>(
                    data: c,
                    feedback: _DragDotFeedback(color: c),
                    childWhenDragging: Opacity(
                      opacity: 0.4,
                      child: _PaletteDot(color: c),
                    ),
                    child: _PaletteDot(color: c),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _PaletteDot extends StatelessWidget {
  final Color color;
  const _PaletteDot({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
    );
  }
}

class _DragDotFeedback extends StatelessWidget {
  final Color color;
  const _DragDotFeedback({required this.color});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 64,
        height: 64,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModeSelector extends StatelessWidget {
  final MixMode mode;
  final ValueChanged<MixMode> onChanged;
  const _ModeSelector({required this.mode, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final isSelected = [
      mode == MixMode.solid,
      mode == MixMode.gradient,
      mode == MixMode.light,
    ];
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.45),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: ToggleButtons(
          borderRadius: BorderRadius.circular(22),
          renderBorder: false,
          constraints: const BoxConstraints(minHeight: 40, minWidth: 88),
          isSelected: isSelected,
        
          splashColor: kAccent.withOpacity(0.10),
          highlightColor: kAccent.withOpacity(0.08),
          hoverColor: kAccent.withOpacity(0.06),
          fillColor: Colors.transparent,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          onPressed: (i) {
            switch (i) {
              case 0:
                onChanged(MixMode.solid);
                break;
              case 1:
                onChanged(MixMode.gradient);
                break;
              case 2:
                onChanged(MixMode.light);
                break;
            }
          },
          children: [
            _ModePill(
              icon: Icons.circle,
              label: 'Solid',
              selected: isSelected[0],
            ),
            _ModePill(
              icon: Icons.gradient_rounded,
              label: 'Gradient',
              selected: isSelected[1],
            ),
            _ModePill(
              icon: Icons.wb_sunny_rounded,
              label: 'Light',
              selected: isSelected[2],
            ),
          ],
        ),
      ),
    );
  }
}

class _ModePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  const _ModePill({
    required this.icon,
    required this.label,
    required this.selected,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeInOut,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color:
            selected
                ? kAccent.withOpacity(0.18)
                : Colors.white.withOpacity(0.45),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color:
              selected
                  ? kAccent.withOpacity(0.5)
                  : Colors.white.withOpacity(0.7),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(selected ? 0.06 : 0.04),
            blurRadius: selected ? 10 : 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 18,
            color: selected ? kAccent : const Color(0xFF334155),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: selected ? kAccent : const Color(0xFF334155),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionsCapsule extends StatelessWidget {
  final VoidCallback onUndo;
  final VoidCallback onShuffle;
  final VoidCallback onReset;
  const _ActionsCapsule({
    required this.onUndo,
    required this.onShuffle,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.35),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.5)),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _CapsuleIconButton(
                icon: HugeIcons.strokeRoundedUndo02,
                tooltip: 'Undo last',
                onTap: onUndo,
              ),
              _CapsuleIconButton(
                icon: HugeIcons.strokeRoundedShuffle,
                tooltip: 'Shuffle palette',
                onTap: onShuffle,
              ),
              _CapsuleIconButton(
                icon: HugeIcons.strokeRoundedUndo,
                tooltip: 'Reset',
                onTap: onReset,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CapsuleIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  const _CapsuleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(icon, size: 20, color: const Color(0xFF334155)),
        ),
      ),
    );
  }
}

class _SelectedColorsBar extends StatelessWidget {
  final List<Color> colors;
  const _SelectedColorsBar({required this.colors});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: colors.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final c = colors[i];
          return Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: c,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
