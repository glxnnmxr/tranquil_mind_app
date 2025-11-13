import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter/scheduler.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:audioplayers/audioplayers.dart';

class CalmingCatchGamePage extends StatefulWidget {
  const CalmingCatchGamePage({super.key});

  @override
  State<CalmingCatchGamePage> createState() => _CalmingCatchGamePageState();
}

class _CalmingCatchGamePageState extends State<CalmingCatchGamePage>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final Random _rand = Random();

  static const int _initialTime = 60;
  static const double _catcherHeight = 90;
  static const double _catcherWidth = 90;
  static const double _catcherPadding = 15;
  static const double _basketEdgeVisualPad = 0;

  int _timeLeft = _initialTime;
  int _score = 0;
  bool _gameOver = false;
  bool _paused = false;
  bool _showMenu = true;
  bool _musicOn = true;
  bool _sfxOn = true;

  AudioPlayer? _bgmPlayer;

  double _catcherX = 0;

  final List<_FallingItem> _items = [];

  Timer? _spawnTimer;
  Timer? _countdownTimer;
  bool _preStart = false;
  int _preStartCount = 3;
  Timer? _preStartTimer;

  double _screenW = 0;
  double _screenH = 0;

  Duration _lastTick = Duration.zero;
  List<_AmbientBubble> _bubbles = [];
  void _initBubblesIfNeeded() {
    if (_screenW <= 0 || _screenH <= 0) return;
    final desired = ((_screenW * _screenH) / 45000).clamp(12, 28).toInt();
    if (_bubbles.length == desired && _bubbles.isNotEmpty) return;
    _bubbles = List.generate(desired, (i) {
      final r = 6 + _rand.nextDouble() * 12;
      return _AmbientBubble(
        x: _rand.nextDouble() * _screenW,
        y: _rand.nextDouble() * _screenH,
        r: r,
        vy: -(8 + _rand.nextDouble() * 14),
        alpha: 0.5 + _rand.nextDouble() * 0.5,
      );
    });
  }

  @override
  void initState() {
    super.initState();
    _ticker = createTicker(_onTick)..start();
    _bgmPlayer = AudioPlayer();
    _bgmPlayer!.setReleaseMode(ReleaseMode.loop);
    _preloadAudioAssets();
  }

  void _preloadAudioAssets() {
    FlameAudio.audioCache.load('catch_feather_sfx.wav');
    FlameAudio.audioCache.load('catch_leaf_sfx.wav');
    FlameAudio.audioCache.load('catch_winner_sfx.wav');
  }

  @override
  void dispose() {
    _ticker.dispose();
    _spawnTimer?.cancel();
    _countdownTimer?.cancel();
    _preStartTimer?.cancel();
    try {
      _bgmPlayer?.stop();
      _bgmPlayer?.dispose();
    } catch (_) {}
    super.dispose();
  }

  void _beginPreStart() {
    _spawnTimer?.cancel();
    _countdownTimer?.cancel();
    _preStartTimer?.cancel();
    setState(() {
      _showMenu = false;
      _paused = false;
      _gameOver = false;
      _preStart = true;
      _preStartCount = 3;
      _items.clear();
      _lastTick = Duration.zero;
    });
    _preStartTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        _preStartCount -= 1;
        if (_preStartCount <= 0) {
          _preStart = false;
          t.cancel();
          _preStartTimer = null;
          _startGame();
        }
      });
    });
  }

  void _startGame() {
    setState(() {
      _score = 0;
      _timeLeft = _initialTime;
      _gameOver = false;
      _paused = false;
      _showMenu = false;
      _preStart = false;
      _preStartTimer?.cancel();
      _items.clear();
      _lastTick = Duration.zero;
    });

    _playBgm();

    _spawnTimer?.cancel();
    _countdownTimer?.cancel();

    _spawnTimer = Timer.periodic(const Duration(milliseconds: 1100), (_) {
      if (_gameOver || _paused) return;
      _spawnItem();
    });

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_gameOver || _paused) return;
      setState(() {
        _timeLeft -= 1;
        if (_timeLeft <= 0) {
          _timeLeft = 0;
          _endGame();
        }
      });
    });
  }

  void _endGame() {
    _gameOver = true;
    _spawnTimer?.cancel();
    if (_sfxOn) {
      try {
        FlameAudio.play('catch_winner_sfx.wav', volume: 0.7);
      } catch (_) {}
    }
  }

  Future<void> _playBgm() async {
    try {
      if (_musicOn) {
        if (_bgmPlayer == null) {
          _bgmPlayer = AudioPlayer();
          _bgmPlayer!.setReleaseMode(ReleaseMode.loop);
        }
        await _bgmPlayer!.setVolume(0.35);
        await _bgmPlayer!.play(
          AssetSource('audio/catch_game_bgm.mp3'),
          volume: 0.35,
        );
      }
    } catch (e) {
      print('BGM play error: $e');
    }
  }

  void _togglePause() {
    if (_gameOver || _showMenu || _preStart) return;
    final newPaused = !_paused;
    setState(() {
      _paused = newPaused;
    });
    if (newPaused) {
      try {
        _bgmPlayer?.pause();
      } catch (_) {}
    } else {
      if (_musicOn) {
        try {
          _bgmPlayer?.resume();
        } catch (_) {}
      }
    }
  }

  void _toggleMusic() {
    setState(() => _musicOn = !_musicOn);
    if (_musicOn) {
      if (_paused) return;
      _playBgm();
    } else {
      try {
        _bgmPlayer?.pause();
      } catch (_) {}
    }
  }

  void _toggleSfx() {
    setState(() => _sfxOn = !_sfxOn);
  }

  void _spawnItem() {
    if (_screenW <= 0 || _screenH <= 0) return;
    final isFeather = _rand.nextDouble() < 0.7;
    final size = _rand.nextDouble() * 20 + 28;
    final half = size / 2;

    final double edgeSafe = _catcherWidth / 2;
    final double minX = edgeSafe + half;
    final double maxX = _screenW - edgeSafe - half;
    if (maxX <= minX) return;
    final double x = _rand.nextDouble() * (maxX - minX) + minX;

    final vy = 75 + _rand.nextDouble() * 65;

    final double leftInner = edgeSafe + half;
    final double rightInner = _screenW - edgeSafe - half;
    final double allowLeft = x - leftInner;
    final double allowRight = rightInner - x;
    final double allowedAmp = max(0.0, min(16.0, min(allowLeft, allowRight)));
    final double minDesiredAmp = 3.0;
    final double low = min(minDesiredAmp, allowedAmp);
    final double swayAmp =
        allowedAmp <= 0 ? 0 : low + _rand.nextDouble() * (allowedAmp - low);
    final swaySpeed = 0.4 + _rand.nextDouble() * 0.5;
    _items.add(
      _FallingItem(
        isFeather: isFeather,
        x: x,
        baseX: x,
        y: -size,
        size: size,
        vy: vy,
        rotation: _rand.nextDouble() * pi,
        vr: (_rand.nextBool() ? 1 : -1) * (_rand.nextDouble() * 0.6 + 0.1),
        swayAmp: swayAmp,
        swaySpeed: swaySpeed,
        swayPhase: _rand.nextDouble() * pi * 2,
        age: 0,
      ),
    );
  }

  void _onTick(Duration elapsed) {
    if (_gameOver || _paused) return;
    if (_lastTick == Duration.zero) {
      _lastTick = elapsed;
      return;
    }
    final dt = (elapsed - _lastTick).inMicroseconds / 1e6;
    _lastTick = elapsed;

    if (!mounted) return;
    if (_screenH <= 0) return;

    bool changed = false;

    for (final it in _items) {
      it.y += it.vy * dt;
      it.rotation += it.vr * dt;
      it.age += dt;
      it.swayPhase += it.swaySpeed * dt;
      it.x = it.baseX + sin(it.swayPhase) * it.swayAmp;
    }

    if (_bubbles.isNotEmpty) {
      for (final b in _bubbles) {
        b.y += b.vy * dt;
        final m = sin((elapsed.inMilliseconds / 1000.0) + b.r) * 6.0;
        b.x = (b.x + m * dt).clamp(0.0, _screenW);
        if (b.y + b.r < 0) {
          b.y = _screenH + b.r + _rand.nextDouble() * 40;
          b.x = _rand.nextDouble() * _screenW;
          b.r = 6 + _rand.nextDouble() * 12;
          b.vy = -(8 + _rand.nextDouble() * 14);
          b.alpha = 0.5 + _rand.nextDouble() * 0.5;
        }
      }
    }

    _items.removeWhere((it) => it.y - it.size > _screenH + 20);

    final double basketTopY = _screenH - _catcherPadding - _catcherHeight;
    final double baseCatchDepth = max(18.0, _catcherHeight * 0.36);
    final double catchLineYBase = basketTopY + baseCatchDepth;
    final double halfMouth = max(9.0, _catcherWidth * 0.40);
    final double catchLeft = _catcherX - halfMouth;
    final double catchRight = _catcherX + halfMouth;

    for (final it in _items) {
      if (it.caught) continue;
      final half = it.size / 2;
      final bottomY = it.y + half;
      final centerX = it.x;
      final withinX = centerX >= catchLeft && centerX <= catchRight;
      final neededBottomY = catchLineYBase + max(6.0, half * 0.20);
      if (withinX && bottomY >= neededBottomY) {
        it.caught = true;
        final delta = it.isFeather ? 1 : 0;
        _score = max(0, _score + delta);
        if (_sfxOn) {
          if (it.isFeather) {
            FlameAudio.play('catch_feather_sfx.wav', volume: 0.6);
          } else {
            FlameAudio.play('catch_leaf_sfx.wav', volume: 0.6);
          }
        }
        changed = true;
      }
    }

    if (changed) {
      _items.removeWhere((it) => it.caught);
    }

    setState(() {});
  }

  void _onHorizontalDrag(DragUpdateDetails d) {
    if (_screenW <= 0 || _paused || _gameOver) return;
    setState(() {
      _catcherX = (_catcherX + d.delta.dx).clamp(
        _catcherWidth / 2,
        _screenW - _catcherWidth / 2,
      );
    });
  }

  void _moveCatcherTo(double x) {
    if (_screenW <= 0 || _paused || _gameOver) return;
    setState(() {
      _catcherX = x.clamp(_catcherWidth / 2, _screenW - _catcherWidth / 2);
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _screenW = constraints.maxWidth;
        _screenH = constraints.maxHeight;
        if (_catcherX == 0 && _screenW > 0) {
          _catcherX = _screenW / 2;
        }
        _initBubblesIfNeeded();
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: const Color(0xFFF7F8FA),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            centerTitle: true,
            actions: [
              if (!_showMenu && !_preStart)
                IconButton(
                  tooltip: _paused ? 'Resume' : 'Pause',
                  icon: Icon(
                    _paused
                        ? HugeIcons.strokeRoundedPlay
                        : HugeIcons.strokeRoundedPause,
                    color: const Color(0xFF1F2D38),
                  ),
                  onPressed: _togglePause,
                ),
            ],
          ),
          body: GestureDetector(
            onHorizontalDragUpdate:
                (!_paused && !_gameOver && !_showMenu && !_preStart)
                    ? _onHorizontalDrag
                    : null,
            onPanDown:
                (!_paused && !_gameOver && !_showMenu && !_preStart)
                    ? (d) => _moveCatcherTo(d.localPosition.dx)
                    : null,
            onPanUpdate:
                (!_paused && !_gameOver && !_showMenu && !_preStart)
                    ? (d) => _moveCatcherTo(d.localPosition.dx)
                    : null,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFFE8F5E9), Color(0xFFF7F8FA)],
                    ),
                  ),
                ),

                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(painter: _BubblesPainter(_bubbles)),
                  ),
                ),

                ..._items.map((it) => _FallingItemWidget(item: it)).toList(),

                Positioned(
                  top: MediaQuery.of(context).padding.top + kToolbarHeight + 6,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _HudPill(
                        icon: Icons.timer,
                        label: 'Time',
                        value: _timeLeft.toString(),
                        color: const Color(0xFF1976D2),
                      ),
                      _HudPill(
                        icon: Icons.stars,
                        label: 'Score',
                        value: _score.toString(),
                        color: const Color(0xFF11998E),
                      ),
                    ],
                  ),
                ),

                Positioned(
                  left: (_catcherX - _catcherWidth / 2).clamp(
                    -_basketEdgeVisualPad,
                    max(0, _screenW - _catcherWidth) + _basketEdgeVisualPad,
                  ),
                  bottom: _catcherPadding,
                  child: SizedBox(
                    width: _catcherWidth,
                    height: _catcherHeight,
                    child: Image.asset(
                      'lib/images/game_images/basket.png',
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.medium,
                      semanticLabel: 'Basket catcher',
                    ),
                  ),
                ),

                if (_showMenu)
                  _MainMenuOverlay(
                    onStart: _beginPreStart,
                    onExit: () => Navigator.of(context).pop(),
                  ),
                if (_preStart) _PreStartOverlay(count: _preStartCount),
                if (_gameOver)
                  _GameOverOverlay(score: _score, onRestart: _startGame),
                if (_paused && !_gameOver)
                  _PauseOverlay(
                    onResume: _togglePause,
                    onRestart: _startGame,
                    onExit: () => Navigator.of(context).pop(),
                    timeLeft: _timeLeft,
                    score: _score,
                    musicOn: _musicOn,
                    sfxOn: _sfxOn,
                    onToggleMusic: _toggleMusic,
                    onToggleSfx: _toggleSfx,
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HudPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _HudPill({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(
            '$label: ',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF22215B),
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _GameOverOverlay extends StatelessWidget {
  final int score;
  final VoidCallback onRestart;
  const _GameOverOverlay({required this.score, required this.onRestart});

  @override
  Widget build(BuildContext context) {
    String _quoteForScore(int s) {
      if (s >= 25) {
        return 'You were in the flow—calm and focused. Keep shining!';
      } else if (s >= 15) {
        return 'Steady rhythm, steady mind. You did great!';
      } else if (s >= 8) {
        return 'Nice work! Small, calm steps lead to big wins.';
      } else if (s >= 3) {
        return 'Good start—every feather counts. You’ve got this!';
      }
      return 'Showing up is a win. Breathe and try again. 💚';
    }

    final Color accent = const Color(0xFF80CBC4);
    return Container(
      color: Colors.black.withOpacity(0.28),
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 24),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Column(
                children: [
                  Text(
                    'Great job! 🎉',
                    style: GoogleFonts.poppins(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF22215B),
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
                        BoxShadow(
                          color: accent.withOpacity(0.45),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Your score',
                style: GoogleFonts.poppins(color: Colors.black54),
              ),
              Text(
                '$score',
                style: GoogleFonts.poppins(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: accent,
                ),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  _quoteForScore(score),
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: const Color(0xFF1F2D38),
                    fontSize: 13.5,
                    height: 1.35,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onRestart,
                      icon: const Icon(Icons.replay),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      label: Text(
                        'Play again',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(HugeIcons.strokeRoundedLogoutSquare01),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: accent),
                        foregroundColor: accent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      label: Text(
                        'Exit',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          color: accent,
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
    );
  }
}

class _PreStartOverlay extends StatelessWidget {
  final int count;
  const _PreStartOverlay({required this.count});

  @override
  Widget build(BuildContext context) {
    const tips = <_Tip>[
      _Tip(icon: Icons.swipe, text: 'Drag left or right to move the basket.'),
      _Tip(
        icon: Icons.emoji_nature,
        text: 'Catch feathers to score. Leaves don\'t add points.',
      ),
      _Tip(
        icon: Icons.air,
        text: 'Breathe slowly and enjoy the gentle motion.',
      ),
    ];
    const Color accent = Color(0xFF11998E);
    const Color accentLight = Color(0xFF80CBC4);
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
                colors: [Colors.white, Color(0xFFF0F8FF)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
              border: Border.all(color: accentLight.withOpacity(0.6), width: 1),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_basket, color: accent),
                    const SizedBox(width: 8),
                    Text(
                      'Calming Catch Tips',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF22215B),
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
                              color: const Color(0xFF2E3A59),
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

class _FallingItemWidget extends StatelessWidget {
  final _FallingItem item;
  const _FallingItemWidget({required this.item});

  @override
  Widget build(BuildContext context) {
    final half = item.size / 2;
    final double fadeIn =
        item.caught
            ? 0.2
            : (item.age < 0.4 ? (item.age / 0.4).clamp(0.0, 1.0) : 1.0);
    return Positioned(
      left: item.x - half,
      top: item.y - half,
      width: item.size,
      height: item.size,
      child: Transform.rotate(
        angle: item.rotation,
        child: Opacity(opacity: fadeIn, child: _itemShape(item)),
      ),
    );
  }

  Widget _itemShape(_FallingItem it) {
    if (it.isFeather) {
      return Image.asset(
        'lib/images/game_images/feather.png',
        fit: BoxFit.contain,
        filterQuality: FilterQuality.high,
        semanticLabel: 'Feather',
      );
    }
    return Image.asset(
      'lib/images/game_images/leaf.png',
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
      semanticLabel: 'Leaf',
    );
  }
}

class _FallingItem {
  final bool isFeather;
  double x;
  double baseX;
  double y;
  final double size;
  final double vy;
  double rotation;
  final double vr;
  bool caught = false;
  double swayAmp;
  double swaySpeed;
  double swayPhase;
  double age;

  _FallingItem({
    required this.isFeather,
    required this.x,
    required this.baseX,
    required this.y,
    required this.size,
    required this.vy,
    required this.rotation,
    required this.vr,
    required this.swayAmp,
    required this.swaySpeed,
    required this.swayPhase,
    required this.age,
  });
}

class _AmbientBubble {
  double x;
  double y;
  double r;
  double vy;
  double alpha;
  _AmbientBubble({
    required this.x,
    required this.y,
    required this.r,
    required this.vy,
    required this.alpha,
  });
}

class _BubblesPainter extends CustomPainter {
  final List<_AmbientBubble> bubbles;
  _BubblesPainter(this.bubbles);

  @override
  void paint(Canvas canvas, Size size) {
    for (final b in bubbles) {
      final paint =
          Paint()
            ..color = Colors.white.withOpacity(
              (b.alpha * 0.25).clamp(0.05, 0.25),
            )
            ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(b.x, b.y), b.r, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BubblesPainter oldDelegate) => true;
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
              colors: [Color(0xF0E3F2FD), Color(0xF0EDE7F6)],
            ),
          ),
        ),
        const Positioned.fill(child: _MenuShowcase()),
        SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Calming Catch',
                  style: GoogleFonts.poppins(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF22215B),
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Relax, breathe, and catch the feathers.',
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
    final Color accent = const Color(0xFF80CBC4);
    final baseColor = const Color(0xFF22215B);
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

class _MenuShowcase extends StatefulWidget {
  const _MenuShowcase();

  @override
  State<_MenuShowcase> createState() => _MenuShowcaseState();
}

class _MenuShowcaseState extends State<_MenuShowcase>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final List<_DemoItem> _demo;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
    final r = Random(42);
    _demo = List.generate(5, (i) {
      final isFeather = r.nextDouble() < 0.7;
      final size = 28 + r.nextDouble() * 18;
      final vy = 24 + r.nextDouble() * 26;
      final vr = (r.nextBool() ? 1 : -1) * (r.nextDouble() * 0.5 + 0.1);
      final swayAmp = 12 + r.nextDouble() * 18;
      final swaySpeed = 0.3 + r.nextDouble() * 0.4;
      return _DemoItem(
        isFeather: isFeather,
        baseXFactor: r.nextDouble(),
        size: size,
        vy: vy,
        vr: vr,
        swayAmp: swayAmp,
        swaySpeed: swaySpeed,
        phase: r.nextDouble() * pi * 2,
        startOffset: r.nextDouble() * 4.0,
        rotationBase: r.nextDouble() * pi,
      );
    });
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, _) {
        final t = (_ctrl.lastElapsedDuration?.inMilliseconds ?? 0) / 1000.0;
        return LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight;
            return Stack(
              children:
                  _demo.map((d) {
                    final time = t + d.startOffset;
                    final y = (time * d.vy) % (h + d.size) - d.size;
                    final baseX = d.baseXFactor * w;
                    final x =
                        baseX + sin(time * d.swaySpeed + d.phase) * d.swayAmp;
                    final rot = d.rotationBase + d.vr * time;
                    return Positioned(
                      left: (x - d.size / 2).clamp(0.0, w - d.size),
                      top: y,
                      width: d.size,
                      height: d.size,
                      child: Transform.rotate(
                        angle: rot,
                        child: Opacity(
                          opacity: 0.9,
                          child: Image.asset(
                            d.isFeather
                                ? 'lib/images/game_images/feather.png'
                                : 'lib/images/game_images/leaf.png',
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                            semanticLabel: d.isFeather ? 'Feather' : 'Leaf',
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            );
          },
        );
      },
    );
  }
}

class _DemoItem {
  final bool isFeather;
  final double baseXFactor;
  final double size;
  final double vy;
  final double vr;
  final double swayAmp;
  final double swaySpeed;
  final double phase;
  final double startOffset;
  final double rotationBase;

  _DemoItem({
    required this.isFeather,
    required this.baseXFactor,
    required this.size,
    required this.vy,
    required this.vr,
    required this.swayAmp,
    required this.swaySpeed,
    required this.phase,
    required this.startOffset,
    required this.rotationBase,
  });
}

class _PauseOverlay extends StatefulWidget {
  final VoidCallback onResume;
  final VoidCallback onRestart;
  final VoidCallback onExit;
  final int timeLeft;
  final int score;
  final bool musicOn;
  final bool sfxOn;
  final VoidCallback onToggleMusic;
  final VoidCallback onToggleSfx;
  const _PauseOverlay({
    required this.onResume,
    required this.onRestart,
    required this.onExit,
    required this.timeLeft,
    required this.score,
    required this.musicOn,
    required this.sfxOn,
    required this.onToggleMusic,
    required this.onToggleSfx,
  });

  @override
  State<_PauseOverlay> createState() => _PauseOverlayState();
}

class _PauseOverlayState extends State<_PauseOverlay> {
  @override
  Widget build(BuildContext context) {
    final double screenW = MediaQuery.of(context).size.width;
    final double maxButtonWidth = min(screenW - 80, 360.0);
    final double minButtonWidth = min(280.0, maxButtonWidth);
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
            padding: const EdgeInsets.all(0),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.90),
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
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFE8F5E9), Color(0xFFF7F8FA)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 4),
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
                        'Take a slow breath. When you\'re ready, continue.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _StatChip(
                            icon: Icons.timer,
                            label: 'Time',
                            value: '${widget.timeLeft}s',
                            color: const Color(0xFF1976D2),
                          ),
                          _StatChip(
                            icon: Icons.stars,
                            label: 'Score',
                            value: '${widget.score}',
                            color: const Color(0xFF11998E),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _AudioToggleButton(
                            icon: Icons.music_note,
                            label: 'Music',
                            isOn: widget.musicOn,
                            onPressed: widget.onToggleMusic,
                          ),
                          _AudioToggleButton(
                            icon: Icons.volume_up,
                            label: 'SFX',
                            isOn: widget.sfxOn,
                            onPressed: widget.onToggleSfx,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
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
                              onPressed: widget.onResume,
                              icon: const Icon(HugeIcons.strokeRoundedPlay),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF11998E),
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
                              onPressed: widget.onRestart,
                              icon: const Icon(Icons.replay),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                side: const BorderSide(
                                  color: Color(0xFF11998E),
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              label: Text(
                                'Restart',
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
                              onPressed: widget.onExit,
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

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: color.withOpacity(0.18)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF22215B),
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioToggleButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isOn;
  final VoidCallback onPressed;
  const _AudioToggleButton({
    required this.icon,
    required this.label,
    required this.isOn,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Color onColor = const Color(0xFF11998E);
    final Color offColor = Colors.grey.shade500;
    final Color border = (isOn ? onColor : offColor).withOpacity(0.35);
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: isOn ? onColor : offColor),
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      ),
      label: Text(
        isOn ? '$label On' : '$label Off',
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w600,
          color: isOn ? onColor : offColor,
          fontSize: 13,
        ),
      ),
    );
  }
}
