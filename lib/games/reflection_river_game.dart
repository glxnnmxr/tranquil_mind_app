import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:audioplayers/audioplayers.dart';

class ReflectionRiverGamePage extends StatefulWidget {
  const ReflectionRiverGamePage({super.key});

  @override
  State<ReflectionRiverGamePage> createState() =>
      _ReflectionRiverGamePageState();
}

class _ReflectionRiverGamePageState extends State<ReflectionRiverGamePage> {
  static const int _gameSeconds = 60;
  static const double _boatWidth = 100;
  static const double _boatHeight = 100;
  static const double _boatBottomPad = 22;

  final math.Random _rand = math.Random();

  bool _showMenu = true;
  bool _showPreGameTips = false;
  int _countdown = 5;
  bool _running = false;
  bool _paused = false;
  int _timeLeft = _gameSeconds;
  int _score = 0;
  bool _musicOn = true;
  bool _sfxOn = true;
  AudioPlayer? _bgmPlayer;

  double _screenW = 0;
  double _screenH = 0;
  double _boatX = 0;

  final List<_Thought> _thoughts = [];
  Timer? _spawnTimer;
  Timer? _timer;
  Timer? _countdownTimer;
  Timer? _loopTimer;
  static const String _boatTouchSfx = 'river_water.sfx.wav';
  static const String _winnerSfx = 'river_winner_sfx.wav';
  AudioPool? _boatTouchPool;
  bool _audioPreloaded = false;
  static const String _bgmTrack = 'reflection_river_game_bgm.mp3';
  static const List<String> _winQuotes = [
    'You navigated calm with steady focus.',
    'Your breath is your compass. Trust it.',
    'Calm waters follow a calm mind.',
    'You turned waves into rhythm.',
    'Stillness is your strength today.',
    'Confidence grows in quiet moments.',
    'You steered through gently and wisely.',
    'Peace is a choice you made well.',
    'You are capable, calm, and clear.',
    'Every collected thought strengthened you.',
  ];
  String? _winQuote;

  @override
  void dispose() {
    _spawnTimer?.cancel();
    _timer?.cancel();
    _countdownTimer?.cancel();
    _loopTimer?.cancel();
    _stopBgm();
    try {
      _bgmPlayer?.dispose();
    } catch (_) {}
    super.dispose();
  }

  void _startFromMenu() {
    setState(() {
      _showMenu = false;
      _showPreGameTips = true;
      _countdown = 5;
      _running = false;
      _paused = false;
      _timeLeft = _gameSeconds;
      _score = 0;
      _thoughts.clear();
      _winQuote = null;
    });
    _startPreGameCountdown();
  }

  void _startPreGameCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_countdown <= 1) {
        t.cancel();
        _beginGameplay();
      } else {
        setState(() => _countdown -= 1);
      }
    });
  }

  void _beginGameplay() {
    setState(() {
      _showPreGameTips = false;
      _running = true;
      _paused = false;
      _timeLeft = _gameSeconds;
      _score = 0;
      _thoughts.clear();
      _winQuote = null;
    });
    _preloadAudio();
    _startBgmIfOn();
    _startTimer();
    _startSpawns();
    _startLoop();
  }

  Future<void> _preloadAudio() async {
    if (_audioPreloaded) return;
    try {
      await FlameAudio.audioCache.loadAll([_boatTouchSfx, _winnerSfx]);
      try {
        _boatTouchPool = await FlameAudio.createPool(
          _boatTouchSfx,
          minPlayers: 2,
          maxPlayers: 4,
        );
      } catch (_) {}
      _audioPreloaded = true;
    } catch (_) {}
  }

  Future<void> _startBgmIfOn() async {
    if (!_musicOn) return;
    _bgmPlayer ??= AudioPlayer();
    await _bgmPlayer!.setReleaseMode(ReleaseMode.loop);
    try {
      await _bgmPlayer!.stop();
    } catch (_) {}
    try {
      await _bgmPlayer!.setVolume(0.5);
      await _bgmPlayer!.play(AssetSource('audio/' + _bgmTrack), volume: 0.5);
    } catch (_) {}
  }

  Future<void> _pauseBgm() async {
    try {
      await _bgmPlayer?.pause();
    } catch (_) {}
  }

  Future<void> _resumeBgmIfOn() async {
    if (!_musicOn) return;
    try {
      await _bgmPlayer?.resume();
    } catch (_) {
      try {
        await _bgmPlayer?.play(AssetSource('audio/' + _bgmTrack), volume: 0.5);
      } catch (_) {}
    }
  }

  Future<void> _stopBgm() async {
    try {
      await _bgmPlayer?.stop();
    } catch (_) {}
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!_running || _paused) return;
      if (_timeLeft <= 1) {
        setState(() {
          _timeLeft = 0;
          _running = false;
          _winQuote = _winQuotes[_rand.nextInt(_winQuotes.length)];
        });
        t.cancel();
        _spawnTimer?.cancel();
        _loopTimer?.cancel();
        _stopBgm();
        _playWinnerSfx();
      } else {
        setState(() => _timeLeft -= 1);
      }
    });
  }

  void _startSpawns() {
    _spawnTimer?.cancel();
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 1100), (_) {
      if (!_running || _paused || _screenW <= 0) return;
      _spawnThought();
    });
  }

  void _startLoop() {
    _loopTimer?.cancel();
    _loopTimer = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!_running || _paused) return;
      _tickThoughts(1 / 60);
    });
  }

  void _spawnThought() {
    final double size = 56 + _rand.nextDouble() * 30;
    double x;
    if (_screenW > size + 24) {
      x = (size / 2 + 12) + _rand.nextDouble() * (_screenW - size - 24);
    } else {
      x = _screenW / 2;
    }
    final double vy = 60 + _rand.nextDouble() * 50;
    final texts = [
      'Calm',
      'Breathe',
      'Trust',
      'Ease',
      'Still',
      'Kind',
      'Soft',
      'Here',
      'Flow',
      'Grow',
      'Peace',
      'Relax',
      'Smile',
      'Focus',
      'Rest',
      'Pause',
      'Quiet',
      'Joy',
      'Hope',
      'Light',
      'Renew',
      'Reset',
      'Open',
      'Hush',
      'Safe',
      'Clear',
      'Inhale',
      'Exhale',
      'Serene',
      'Soothe',
      'Gentle',
      'Brave',
      'Steady',
      'Center',
      'Ground',
      'Unwind',
      'Release',
      'Let Go',
      'Present',
    ];
    final text = texts[_rand.nextInt(texts.length)];
    _thoughts.add(_Thought(x: x, y: -size, vy: vy, size: size, text: text));
    setState(() {});
  }

  void _tickThoughts(double dt) {
    if (!_running || _paused) return;
    final boatTop = _screenH - _boatBottomPad - _boatHeight;
    final boatLeft = _boatX - _boatWidth / 2;
    final boatRight = _boatX + _boatWidth / 2;
    final List<_Thought> toRemove = [];
    for (final th in _thoughts) {
      th.y += th.vy * dt;
      if (th.y - th.size > _screenH + 40) {
        toRemove.add(th);
        continue;
      }
      final cx = th.x;
      final cy = th.y;
      final withinX = cx >= boatLeft && cx <= boatRight;
      final withinY =
          cy + th.size / 2 >= boatTop &&
          cy - th.size / 2 <= boatTop + _boatHeight;
      if (withinX && withinY) {
        toRemove.add(th);
        _score += 1;
        _playBoatTouchSfx();
      }
    }
    if (toRemove.isNotEmpty) {
      _thoughts.removeWhere((t) => toRemove.contains(t));
      setState(() {});
    } else {
      setState(() {});
    }
  }

  void _togglePause() {
    if (_showMenu || _showPreGameTips || !_running) return;
    final bool goingToPause = !_paused;
    setState(() => _paused = goingToPause);
    if (goingToPause) {
      _pauseBgm();
    } else {
      _resumeBgmIfOn();
    }
  }

  void _restart() {
    setState(() {
      _timeLeft = _gameSeconds;
      _score = 0;
      _thoughts.clear();
      _winQuote = null;
    });
    _running = true;
    _paused = false;
    _startBgmIfOn();
    _startTimer();
    _startSpawns();
    _startLoop();
  }

  void _onDrag(DragUpdateDetails d) {
    if (!_running || _paused) return;
    setState(() {
      _boatX = (_boatX + d.delta.dx).clamp(
        _boatWidth / 2,
        _screenW - _boatWidth / 2,
      );
    });
  }

  void _onPanDown(DragDownDetails d) {
    if (!_running || _paused) return;
    setState(() {
      _boatX = d.localPosition.dx.clamp(
        _boatWidth / 2,
        _screenW - _boatWidth / 2,
      );
    });
  }

  Future<void> _playBoatTouchSfx() async {
    if (!_sfxOn) return;
    try {
      if (_boatTouchPool != null) {
        _boatTouchPool!.start(volume: 0.7);
      } else {
        FlameAudio.play(_boatTouchSfx, volume: 0.7);
      }
    } catch (_) {}
  }

  Future<void> _playWinnerSfx() async {
    if (!_sfxOn) return;
    try {
      await FlameAudio.play(_winnerSfx, volume: 0.8);
    } catch (_) {}
  }

  void _toggleMusic() async {
    setState(() => _musicOn = !_musicOn);
    if (!_musicOn) {
      await _stopBgm();
    } else {
      if (_running && !_paused) {
        await _startBgmIfOn();
      }
    }
  }

  void _toggleSfx() {
    setState(() => _sfxOn = !_sfxOn);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        _screenW = c.maxWidth;
        _screenH = c.maxHeight;
        if (_boatX == 0 && _screenW > 0) _boatX = _screenW / 2;
        return Scaffold(
          extendBodyBehindAppBar: true,
          backgroundColor: const Color(0xFFF7F8FA),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Colors.transparent,
            surfaceTintColor: Colors.transparent,
            automaticallyImplyLeading: false,
            centerTitle: true,
            title: null,
            actions:
                (_showMenu || _showPreGameTips)
                    ? []
                    : [
                      IconButton(
                        tooltip: _paused ? 'Resume' : 'Pause',
                        onPressed: _togglePause,
                        icon: Icon(
                          _paused
                              ? Icons.play_arrow_rounded
                              : Icons.pause_rounded,
                          color: const Color(0xFF1F2D38),
                        ),
                      ),
                      const SizedBox(width: 6),
                    ],
            leading: null,
          ),
          body: GestureDetector(
            onPanDown: _onPanDown,
            onPanUpdate:
                (d) => _onDrag(
                  DragUpdateDetails(
                    globalPosition: d.globalPosition,
                    delta: d.delta,
                  ),
                ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _RiverBackground(),
                ..._thoughts.map((t) => _ThoughtWidget(thought: t)).toList(),
                Positioned(
                  left: _boatX - _boatWidth / 2,
                  bottom: _boatBottomPad,
                  width: _boatWidth,
                  height: _boatHeight,
                  child: Image.asset(
                    'lib/images/icons/boat.png',
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                  ),
                ),
                Positioned(
                  top: MediaQuery.of(context).padding.top + 54,
                  left: 16,
                  right: 16,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _HudChip(
                        icon: Icons.timer,
                        label: 'Time',
                        value: '$_timeLeft',
                      ),
                      _HudChip(
                        icon: Icons.bubble_chart,
                        label: 'Thoughts',
                        value: '$_score',
                      ),
                    ],
                  ),
                ),

                if (_showMenu)
                  _StartMenu(
                    onStart: _startFromMenu,
                    onExit: () => Navigator.of(context).pop(),
                  ),
                if (_showPreGameTips) _QuickTips(countdown: _countdown),
                if (_paused && _running)
                  _PauseOverlay(
                    onResume: _togglePause,
                    musicOn: _musicOn,
                    sfxOn: _sfxOn,
                    onToggleMusic: _toggleMusic,
                    onToggleSfx: _toggleSfx,
                    onExit: () {
                      _stopBgm();
                      Navigator.of(context).pop();
                    },
                  ),
                if (!_running &&
                    !_showMenu &&
                    !_showPreGameTips &&
                    _timeLeft == 0)
                  _EndOverlay(
                    score: _score,
                    quote: _winQuote,
                    onPlayAgain: _restart,
                    onExit: () {
                      _stopBgm();
                      Navigator.of(context).pop();
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RiverBackground extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB3E5FC), Color(0xFFE1F5FE)],
        ),
      ),
      child: CustomPaint(painter: _RipplesPainter()),
    );
  }
}

class _RipplesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..color = Colors.white.withOpacity(0.35);
    for (double y = 20; y < size.height; y += 28) {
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

class _Thought {
  double x;
  double y;
  double vy;
  double size;
  String text;
  _Thought({
    required this.x,
    required this.y,
    required this.vy,
    required this.size,
    required this.text,
  });
}

class _ThoughtWidget extends StatelessWidget {
  final _Thought thought;
  const _ThoughtWidget({required this.thought});
  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: thought.x - thought.size / 2,
      top: thought.y - thought.size / 2,
      width: thought.size,
      height: thought.size,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(color: Colors.white.withOpacity(0.5), blurRadius: 8),
          ],
          border: Border.all(color: Colors.white, width: 1.2),
        ),
        alignment: Alignment.center,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: math.max(8, thought.size * 0.16),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              thought.text,
              maxLines: 1,
              softWrap: false,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1565C0),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HudChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _HudChip({
    required this.icon,
    required this.label,
    required this.value,
  });
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF1565C0), size: 18),
          const SizedBox(width: 6),
          Text(
            '$label: ',
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF1D3557),
              fontSize: 12,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1565C0),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _StartMenu extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onExit;
  const _StartMenu({required this.onStart, required this.onExit});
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
                  colors: [Color(0xFFB3E5FC), Color(0xFFE1F5FE)],
                ),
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
                  Column(
                    children: [
                      Icon(
                        Icons.directions_boat_filled,
                        size: 72,
                        color: const Color(0xFF1565C0),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Reflection River',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF1D3557),
                          height: 1.1,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Guide the boat through a peaceful river and collect calming thoughts.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF3A506B),
                          fontSize: 14,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  ElevatedButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.play_arrow_rounded),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1565C0),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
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
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: onExit,
                    icon: const Icon(Icons.exit_to_app),
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Color(0xFF1565C0)),
                      foregroundColor: const Color(0xFF1565C0),
                      padding: const EdgeInsets.symmetric(vertical: 16),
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
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTips extends StatelessWidget {
  final int countdown;
  const _QuickTips({required this.countdown});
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
                  colors: [Color(0xAA90CAF9), Color(0xAAE3F2FD)],
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFFFFF), Color(0xFFF0F8FF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 16,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(color: const Color(0xFFBBDEFB), width: 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.directions_boat_filled,
                        color: Color(0xFF1565C0),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'River Tips',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1D3557),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _tip(Icons.swipe, 'Drag left or right to steer the boat.'),
                  const SizedBox(height: 8),
                  _tip(
                    Icons.bubble_chart,
                    'Sail into bubbles to collect calming thoughts.',
                  ),
                  const SizedBox(height: 8),
                  _tip(Icons.air, 'Breathe slowly with the flow of the river.'),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFBBDEFB),
                      borderRadius: BorderRadius.circular(999),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF90CAF9).withOpacity(0.5),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.timer,
                          color: Color(0xFF0D47A1),
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Starting in $countdown',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF0D47A1),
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
      ),
    );
  }

  Widget _tip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: const Color(0xFF1565C0), size: 18),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: const Color(0xFF3A506B),
              fontSize: 13.5,
              height: 1.3,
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
            child: Container(color: Colors.black.withOpacity(0.25)),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Paused',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1D3557),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: onResume,
                      icon: const Icon(Icons.play_arrow_rounded),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1565C0),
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
                        side: const BorderSide(color: Color(0xFF1565C0)),
                        foregroundColor: const Color(0xFF1565C0),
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
                        side: const BorderSide(color: Color(0xFF1565C0)),
                        foregroundColor: const Color(0xFF1565C0),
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
                        side: const BorderSide(color: Color(0xFF1565C0)),
                        foregroundColor: const Color(0xFF1565C0),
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

class _EndOverlay extends StatelessWidget {
  final int score;
  final String? quote;
  final VoidCallback onPlayAgain;
  final VoidCallback onExit;
  const _EndOverlay({
    required this.score,
    required this.onPlayAgain,
    required this.onExit,
    this.quote,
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
                  colors: [Color(0xAA90CAF9), Color(0xAAE3F2FD)],
                ),
              ),
            ),
          ),
          Center(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFFFFFFFF), Color(0xFFF0F8FF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
                border: Border.all(color: const Color(0xFFBBDEFB), width: 1),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.directions_boat_filled,
                        color: Color(0xFF1565C0),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Peaceful Journey',
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1D3557),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Thoughts collected',
                    style: GoogleFonts.poppins(color: const Color(0xFF3A506B)),
                  ),
                  Text(
                    '$score',
                    style: GoogleFonts.poppins(
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF1565C0),
                    ),
                  ),
                  if (quote != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFBBDEFB)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.format_quote_rounded,
                            color: Color(0xFF1565C0),
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              quote!,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF1D3557),
                                fontSize: 13.5,
                                height: 1.35,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: onPlayAgain,
                          icon: const Icon(Icons.replay_rounded),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1565C0),
                            foregroundColor: Colors.white,
                          ),
                          label: Text(
                            'Play Again',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: onExit,
                          icon: const Icon(Icons.exit_to_app),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF1565C0)),
                            foregroundColor: const Color(0xFF1565C0),
                          ),
                          label: Text(
                            'Exit',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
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
      ),
    );
  }
}
