import 'dart:math' as math;
import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flame_audio/flame_audio.dart';


class GlowPathGamePage extends StatefulWidget {
  const GlowPathGamePage({super.key});

  @override
  State<GlowPathGamePage> createState() => _GlowPathGamePageState();
}

class _GlowPathGamePageState extends State<GlowPathGamePage>
    with TickerProviderStateMixin {
  late final AnimationController _glowController;
  final _rand = math.Random();


  late final AudioPlayer _bgmPlayer;
  AudioPool? _sfxPool;
  bool _musicOn = true;
  bool _sfxOn = true;
  bool _bgmStarted = false;


  final List<_Star> _stars = [];

  final List<_BlinkEffect> _blinks = [];
  final List<_ConnectionEffect> _connections = [];
  final List<_FadeStarEffect> _fades = [];

  static const int _targetStarCount = 40;
  static const double _minStarDistance = 28.0;
  static const double _hitRadius =
      40.0; 
  static const double _starBaseRadius = 3.0; 
  static const double _starGlowAmplitude = 1.6;

  Size _screenSize = Size.zero;
  int _nextId = 1;

 
  final Set<int> _selectedIds = <int>{};
  final List<int> _selectedPath = <int>[]; 
  Offset? _dragPos; 
  bool _dragging = false;
  Timer? _tapFinalizeTimer; 
  bool _paused = false;
  bool _showMenu = true;
  bool _preStart = false;
  int _preStartCount = 5;
  Timer? _preStartTimer;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();

  
    _bgmPlayer = AudioPlayer()..setReleaseMode(ReleaseMode.loop);
   
    unawaited(_prepareAudio());
  }

  @override
  void dispose() {
    for (final b in _blinks) {
      b.dispose();
    }
    for (final f in _fades) {
      f.dispose();
    }
    _tapFinalizeTimer?.cancel();
    _preStartTimer?.cancel();
   
    unawaited(_bgmPlayer.stop());
    _bgmPlayer.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _beginPreStart() {
    _preStartTimer?.cancel();
    setState(() {
      _showMenu = false;
      _paused = false;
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
       
          _startBgm();
        }
      });
    });
  }

  Future<void> _prepareAudio() async {
    try {

      _sfxPool = await FlameAudio.createPool(
        'glow_path_sfx.wav',
        maxPlayers: 3,
      );
    } catch (_) {
   
    }
   
  }

  Future<void> _startBgm() async {
    if (!_musicOn) return;
    if (_bgmStarted) return;
    try {
      await _bgmPlayer.setVolume(0.35);
      await _bgmPlayer.play(
        AssetSource('audio/glow_path_bgm.mp3'),
        volume: 0.35,
      );
      _bgmStarted = true;
    } catch (_) {
      _bgmStarted = false;
    }
  }

  void _toggleMusic() {
    setState(() => _musicOn = !_musicOn);
    if (_musicOn) {
      if (!_preStart && !_paused && !_bgmStarted) {
        _startBgm();
      }
    } else {
      try {
        _bgmPlayer.pause();
      } catch (_) {}
    }
  }

  void _toggleSfx() {
    setState(() => _sfxOn = !_sfxOn);
  }

  void _ensureStars() {
    
    while (_stars.length < _targetStarCount) {
      final pos = Offset(
        _rand.nextDouble() * _screenSize.width,
        _rand.nextDouble() * _screenSize.height,
      );
 
      if (pos.dx < 8 || pos.dy < 8) continue;
      if (pos.dx > _screenSize.width - 8 || pos.dy > _screenSize.height - 8) {
        continue;
      }
      final tooClose = _stars.any(
        (s) => (s.pos - pos).distance < _minStarDistance,
      );
      if (!tooClose) {
        _stars.add(
          _Star(
            id: _nextId++,
            pos: pos,
        
            phase: _rand.nextDouble() * 2 * math.pi,
          ),
        );
      }
    }
  }

  void _onPanStart(DragStartDetails details) {
   
    _tapFinalizeTimer?.cancel();
    _selectedIds.clear();
    _selectedPath.clear();
    _dragging = true;
    _dragPos = details.localPosition;
    _trySelectAt(details.localPosition);
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final current = details.localPosition;
    final prev = _dragPos ?? current;
    _dragPos = current;
 
    _sampleSegment(prev, current);
    _trySelectAt(current);
  }

  void _onPanEnd(DragEndDetails details) {
 
    _dragging = false;
    _dragPos = null;
    _finalizeSelection();
  }

  void _onTapDown(TapDownDetails details) {
  
    _tapFinalizeTimer?.cancel();
    final beforeLen = _selectedPath.length;
    _trySelectAt(details.localPosition);
    if (_selectedPath.length != beforeLen) {

      _tapFinalizeTimer = Timer(const Duration(milliseconds: 600), () {
        _finalizeSelection();
      });
    }
  }

  void _sampleSegment(Offset a, Offset b) {
    final delta = b - a;
    final length = delta.distance;
    if (length <= 0) return;

    final step = (_hitRadius * 0.5).clamp(6.0, 20.0);
    final n = (length / step).floor();
    for (int i = 1; i <= n; i++) {
      final t = i / (n + 1);
      final p = Offset(a.dx + delta.dx * t, a.dy + delta.dy * t);
      _trySelectAt(p);
    }
  }

  void _finalizeSelection() {
    _tapFinalizeTimer?.cancel();
   
    if (_selectedPath.isNotEmpty) {
   
      final pathPositions = _currentPathPositions();
      for (var i = 1; i < pathPositions.length; i++) {
        final conn = _ConnectionEffect(
          a: pathPositions[i - 1],
          b: pathPositions[i],
          controller: AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 450),
          )..forward(),
        );
        conn.controller.addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            setState(() => _connections.remove(conn));
            conn.dispose();
          }
        });
        _connections.add(conn);
      }

  
      final idsToRemove = Set<int>.from(_selectedIds);
      for (final star
          in _stars.where((s) => idsToRemove.contains(s.id)).toList()) {
      
        if (_sfxOn) {
          if (_sfxPool != null) {
         
            unawaited(_sfxPool!.start(volume: 0.8));
          } else {
         
            unawaited(FlameAudio.play('glow_path_sfx.wav', volume: 0.8));
          }
        }

        final blink = _BlinkEffect(
          pos: star.pos,
          controller: AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 320),
          ),
        );
        blink.controller.addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            setState(() => _blinks.remove(blink));
            blink.dispose();
          }
        });
        blink.controller.forward();
        _blinks.add(blink);

       
        final fade = _FadeStarEffect(
          pos: star.pos,
          phase: star.phase,
          controller: AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 900),
          )..forward(),
        );
        fade.controller.addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            setState(() => _fades.remove(fade));
            fade.dispose();
          }
        });
        _fades.add(fade);
      }

      _stars.removeWhere((s) => idsToRemove.contains(s.id));
      _ensureStars();
    }

    setState(() {
      _selectedIds.clear();
      _selectedPath.clear();
    });
  }

  void _trySelectAt(Offset p) {
  
    int? hitIndex;
    double bestDist = _hitRadius;
    for (var i = 0; i < _stars.length; i++) {
      final star = _stars[i];
      if (_selectedIds.contains(star.id)) continue;
      final d = (star.pos - p).distance;
      if (d < bestDist) {
        bestDist = d;
        hitIndex = i;
      }
    }
    if (hitIndex == null) return;
    final star = _stars[hitIndex];

    _selectedIds.add(star.id);
    _selectedPath.add(star.id);
    setState(() {});
  }

  List<Offset> _currentPathPositions() {
    final positions = <Offset>[];
    for (final id in _selectedPath) {
      final star = _stars.firstWhere(
        (s) => s.id == id,
        orElse: () => _Star(id: -1, pos: Offset.zero, phase: 0),
      );
      if (star.id != -1) positions.add(star.pos);
    }
    return positions;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF141E30),
      body: LayoutBuilder(
        builder: (context, constraints) {
          _screenSize = Size(constraints.maxWidth, constraints.maxHeight);
          _ensureStars();
          return Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF141E30), Color(0xFF243B55)],
              ),
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
          
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown:
                        (_paused || _showMenu || _preStart) ? null : _onTapDown,
                    onPanStart:
                        (_paused || _showMenu || _preStart)
                            ? null
                            : _onPanStart,
                    onPanUpdate:
                        (_paused || _showMenu || _preStart)
                            ? null
                            : _onPanUpdate,
                    onPanEnd:
                        (_paused || _showMenu || _preStart) ? null : _onPanEnd,
                    onPanCancel:
                        (_paused || _showMenu || _preStart)
                            ? null
                            : () => _onPanEnd(DragEndDetails()),
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _glowController,
                        builder: (context, _) {
                          return SizedBox.expand(
                            child: CustomPaint(
                              painter: _GlowPainter(
                                stars: _stars,
                                blinks: _blinks,
                                connections: _connections,
                                fades: _fades,
                                t: _glowController.value,
                                baseRadius: _starBaseRadius,
                                glowAmplitude: _starGlowAmplitude,
                                selectedIds: _selectedIds,
                                activePath: _currentPathPositions(),
                                dragPos: _dragPos,
                                showDragSegment: _dragging,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),

                
                if (!_paused && !_showMenu && !_preStart)
                  SafeArea(
                    child: Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8, right: 12),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(24),
                            onTap: () async {
                              setState(() => _paused = true);
                        
                              try {
                                await _bgmPlayer.pause();
                              } catch (_) {}
                            },
                            child: Ink(
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.22),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: const Color(
                                    0xFF6dd5ed,
                                  ).withOpacity(0.5),
                                ),
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(10.0),
                                child: Icon(
                                  Icons.pause,
                                  color: Color(0xFFe0f7fa),
                                  size: 22,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                
                if (_showMenu)
                  _MainMenuOverlay(
                    onStart: _beginPreStart,
                    onExit: () async {
                      try {
                        await _bgmPlayer.stop();
                      } catch (_) {}
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                  ),

                if (_preStart) _GlowPreStartOverlay(count: _preStartCount),

                
                if (_paused)
                  _GlowPauseOverlay(
                    onResume: () async {
                      setState(() => _paused = false);
                      
                      try {
                        if (_musicOn) await _bgmPlayer.resume();
                      } catch (_) {}
                    },
                    onQuit: () async {
                      try {
                        await _bgmPlayer.stop();
                      } catch (_) {}
                      if (context.mounted) {
                        Navigator.of(context).pop();
                      }
                    },
                    onToggleMusic: _toggleMusic,
                    onToggleSfx: _toggleSfx,
                    musicOn: _musicOn,
                    sfxOn: _sfxOn,
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MainMenuOverlay extends StatefulWidget {
  final VoidCallback onStart;
  final VoidCallback onExit;
  const _MainMenuOverlay({required this.onStart, required this.onExit});

  @override
  State<_MainMenuOverlay> createState() => _MainMenuOverlayState();
}

class _MainMenuOverlayState extends State<_MainMenuOverlay> {
  int _selected = 0;

  void _tapOption(int index) {
    setState(() => _selected = index);
    switch (index) {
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
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
            child: const SizedBox.shrink(),
          ),
        ),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xF0141E30), Color(0xF0243B55)],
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
                  'Glow Path',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFFe0f7fa),
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Relax, breathe, and connect the stars.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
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
                    _menuOption('PLAY', 0, onTap: () => _tapOption(0)),
                    const SizedBox(height: 14),
                    _menuOption('EXIT', 1, onTap: () => _tapOption(1)),
                  ],
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _menuOption(String label, int index, {required VoidCallback onTap}) {
    final bool highlighted = _selected == index;
    const Color accent = Color(0xFF6dd5ed);
    const baseColor = Color(0xFFe0f7fa);
    final borderColor = highlighted ? accent : baseColor.withOpacity(0.35);
    final textColor = highlighted ? accent : baseColor.withOpacity(0.85);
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

class _GlowPauseOverlay extends StatelessWidget {
  final VoidCallback onResume;
  final VoidCallback onQuit;
  final VoidCallback onToggleMusic;
  final VoidCallback onToggleSfx;
  final bool musicOn;
  final bool sfxOn;
  const _GlowPauseOverlay({
    required this.onResume,
    required this.onQuit,
    required this.onToggleMusic,
    required this.onToggleSfx,
    required this.musicOn,
    required this.sfxOn,
  });

  @override
  Widget build(BuildContext context) {
    const Color accent = Color(0xFF6dd5ed);
    const Color textColor = Color(0xFFe0f7fa);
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
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF1a2640), Color(0xFF0f172a)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(color: accent.withOpacity(0.45), width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Paused',
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: 72,
                  height: 4,
                  decoration: BoxDecoration(
                    color: accent,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(color: accent.withOpacity(0.5), blurRadius: 10),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Breathe in, breathe out. The stars will wait.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 16),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton.icon(
                          onPressed: onToggleMusic,
                          icon: Icon(
                            musicOn ? Icons.music_note : Icons.music_off,
                            color: accent,
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: accent.withOpacity(0.85)),
                            foregroundColor: accent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 12,
                            ),
                          ),
                          label: Text(
                            musicOn ? 'Music: On' : 'Music: Off',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: onToggleSfx,
                          icon: Icon(
                            sfxOn ? Icons.volume_up : Icons.volume_off,
                            color: accent,
                          ),
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: accent.withOpacity(0.85)),
                            foregroundColor: accent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 10,
                              horizontal: 12,
                            ),
                          ),
                          label: Text(
                            sfxOn ? 'SFX: On' : 'SFX: Off',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ElevatedButton.icon(
                          onPressed: onResume,
                          icon: const Icon(Icons.play_arrow),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: accent,
                            foregroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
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
                        const SizedBox(width: 12),
                        OutlinedButton.icon(
                          onPressed: onQuit,
                          icon: const Icon(Icons.close, color: accent),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: accent),
                            foregroundColor: accent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(
                              vertical: 12,
                              horizontal: 16,
                            ),
                          ),
                          label: Text(
                            'Quit',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _GlowPreStartOverlay extends StatelessWidget {
  final int count;
  const _GlowPreStartOverlay({required this.count});

  @override
  Widget build(BuildContext context) {
    const Color accent = Color(0xFF6dd5ed);
    const Color textColor = Color(0xFFe0f7fa);
    const tips = <_Tip>[
      _Tip(
        icon: Icons.auto_graph,
        text: 'Drag smoothly to connect nearby stars.',
      ),
      _Tip(icon: Icons.touch_app, text: 'Short tap chains also link stars.'),
      _Tip(icon: Icons.timeline, text: 'Lines glow as your path grows.'),
      _Tip(icon: Icons.spa, text: 'Move calmly—there is no rush.'),
      _Tip(icon: Icons.all_inclusive, text: 'Stars respawn endlessly.'),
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
                    Colors.black.withOpacity(0.28),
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
                colors: [Color(0xFF1a2640), Color(0xFF0f172a)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.28),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(color: accent.withOpacity(0.45), width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_awesome, color: accent),
                    const SizedBox(width: 8),
                    Text(
                      'Quick Tips',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: textColor,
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
                              color: Colors.white.withOpacity(0.85),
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
                    color: accent.withOpacity(0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: accent.withOpacity(0.5)),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(0.25),
                        blurRadius: 10,
                      ),
                    ],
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
                          color: textColor,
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

class _Star {
  final int id;
  final Offset pos;
  final double phase; 
  const _Star({required this.id, required this.pos, required this.phase});
}

class _BlinkEffect {
  final Offset pos;
  final AnimationController controller;
  _BlinkEffect({required this.pos, required this.controller});
  void dispose() => controller.dispose();
}

class _FadeStarEffect {
  final Offset pos;
  final double phase;
  final AnimationController controller;
  _FadeStarEffect({
    required this.pos,
    required this.phase,
    required this.controller,
  });
  void dispose() => controller.dispose();
}

class _ConnectionEffect {
  final Offset a;
  final Offset b;
  final AnimationController controller;
  _ConnectionEffect({
    required this.a,
    required this.b,
    required this.controller,
  });
  void dispose() => controller.dispose();
}

class _GlowPainter extends CustomPainter {
  final List<_Star> stars;
  final List<_BlinkEffect> blinks;
  final List<_ConnectionEffect> connections;
  final List<_FadeStarEffect> fades;
  final double t; 
  final double baseRadius;
  final double glowAmplitude;
  final Set<int> selectedIds;
  final List<Offset> activePath;
  final Offset? dragPos;
  final bool showDragSegment;

  _GlowPainter({
    required this.stars,
    required this.blinks,
    required this.connections,
    required this.fades,
    required this.t,
    required this.baseRadius,
    required this.glowAmplitude,
    required this.selectedIds,
    required this.activePath,
    required this.dragPos,
    required this.showDragSegment,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final starPaint = Paint()..style = PaintingStyle.fill;
    final glowPaint =
        Paint()
          ..style = PaintingStyle.fill
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

   
    for (final c in connections) {
      final alpha = (1.0 - c.controller.value).clamp(0.0, 1.0);
      final p =
          Paint()
            ..color = Colors.cyanAccent.withOpacity(0.6 * alpha)
            ..strokeWidth = 2.0
            ..style = PaintingStyle.stroke;
      final glow =
          Paint()
            ..color = Colors.cyanAccent.withOpacity(0.25 * alpha)
            ..strokeWidth = 6.0
            ..style = PaintingStyle.stroke
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawLine(c.a, c.b, glow);
      canvas.drawLine(c.a, c.b, p);
    }


    if (activePath.length >= 2) {
      final p =
          Paint()
            ..color = Colors.cyanAccent.withOpacity(0.85)
            ..strokeWidth = 3.0
            ..style = PaintingStyle.stroke;
      final glow =
          Paint()
            ..color = Colors.cyanAccent.withOpacity(0.35)
            ..strokeWidth = 10.0
            ..style = PaintingStyle.stroke
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      for (var i = 1; i < activePath.length; i++) {
        canvas.drawLine(activePath[i - 1], activePath[i], glow);
        canvas.drawLine(activePath[i - 1], activePath[i], p);
      }
    }

    if (showDragSegment && dragPos != null && activePath.isNotEmpty) {
      final from = activePath.last;
      final to = dragPos!;
      final p =
          Paint()
            ..color = Colors.cyanAccent.withOpacity(0.6)
            ..strokeWidth = 2.5
            ..style = PaintingStyle.stroke;
      final glow =
          Paint()
            ..color = Colors.cyanAccent.withOpacity(0.25)
            ..strokeWidth = 8.0
            ..style = PaintingStyle.stroke
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawLine(from, to, glow);
      canvas.drawLine(from, to, p);
    }

   
    for (final s in stars) {
      final phase = (t * 2 * math.pi) + s.phase;
      final glow = (math.sin(phase) * 0.5 + 0.5); 
      final r = baseRadius + glow * glowAmplitude;
      final color = Color.lerp(
        const Color(0xFFB3E5FC),
        const Color(0xFF81D4FA),
        glow,
      )!.withOpacity(0.9);
      glowPaint.color = color.withOpacity(0.35);
      final isSelected = selectedIds.contains(s.id);
      starPaint.color =
          isSelected ? Colors.white : Colors.white.withOpacity(0.95);
     
      canvas.drawCircle(s.pos, r * 2.8, glowPaint);
     
      canvas.drawCircle(s.pos, r, starPaint);
      if (isSelected) {
        
        final ring =
            Paint()
              ..color = Colors.cyanAccent.withOpacity(0.9)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5;
        canvas.drawCircle(s.pos, r + 2, ring);
      }
    }

  
    for (final f in fades) {
      final v = f.controller.value;
      final fadeAlpha = (1.0 - v).clamp(0.0, 1.0);
      final phase = (t * 2 * math.pi) + f.phase;
      final glow = (math.sin(phase) * 0.5 + 0.5);
      final r = baseRadius + glow * glowAmplitude;
      final color = Color.lerp(
        const Color(0xFFB3E5FC),
        const Color(0xFF81D4FA),
        glow,
      )!.withOpacity(0.9 * fadeAlpha);
      final fadeGlowPaint =
          Paint()
            ..style = PaintingStyle.fill
            ..color = color.withOpacity(0.35 * fadeAlpha)
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
      final fadeCorePaint =
          Paint()
            ..style = PaintingStyle.fill
            ..color = Colors.white.withOpacity(0.95 * fadeAlpha);
     
      final scale = 1.0 - 0.15 * v;
      canvas.drawCircle(f.pos, r * 2.8 * scale, fadeGlowPaint);
      canvas.drawCircle(f.pos, r * scale, fadeCorePaint);
    }

 
    for (final b in blinks) {
      final v = b.controller.value; 
     
      final blink = (math.sin(v * math.pi * 4).abs()); 
      final radius = baseRadius + glowAmplitude * (0.5 + 0.5 * blink) + 2;
      final color = Colors.white.withOpacity(0.4 + 0.5 * blink);
      final paint =
          Paint()
            ..color = color
            ..style = PaintingStyle.fill
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
      canvas.drawCircle(b.pos, radius * 3, paint);
      canvas.drawCircle(
        b.pos,
        radius,
        Paint()..color = Colors.white.withOpacity(0.9),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GlowPainter oldDelegate) {
    return oldDelegate.t != t ||
        oldDelegate.stars != stars ||
        oldDelegate.blinks != blinks ||
        oldDelegate.connections != connections ||
        oldDelegate.fades != fades ||
        oldDelegate.selectedIds != selectedIds ||
        oldDelegate.activePath != activePath;
  }
}
