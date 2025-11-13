import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:math' as math;
import 'dart:async';
import 'dart:ui' as ui;

class BubbleGamePage extends StatefulWidget {
  const BubbleGamePage({super.key});

  @override
  State<BubbleGamePage> createState() => _BubbleGamePageState();
}

class _BubbleGamePageState extends State<BubbleGamePage>
    with TickerProviderStateMixin {
  int stressPoints = 100;
  List<Bubble> bubbles = [];
  bool _paused = false;
  bool _showMenu = true;
  bool _showPreGameTips = false;
  int _countdown = 5;
  Timer? _spawnTimer;
  Timer? _countdownTimer;
  final math.Random _rand = math.Random();
  int _maxBubbles = 5;
  Duration _spawnEvery = const Duration(milliseconds: 450);
  static const String _bgmFile = 'bubble_game_bgm.mp3';
  static const String _popFile = 'bubbles_pop_sfx.wav';
  static const String _winFile = 'bubble_winner_sfx.wav';

  bool _musicEnabled = true;
  bool _sfxEnabled = true;
  bool _winPlayed = false;
  bool _bgmPlaying = false;
  bool _audioPreloaded = false;
  AudioPool? _popPool;
  String? _winQuote;
  AudioPlayer? _bgmPlayer;

  static const List<String> _winQuotes = [
    'Your calm is stronger than any wave.',
    'Stillness isn\'t empty – it\'s full of quiet power.',
    'Every gentle breath rewired your stress.',
    'You turned pressure into peaceful focus.',
    'Soft focus. Steady heart. Clear mind.',
    'Peace grows in small present moments like this.',
    'You chose calm – that\'s real strength.',
    'The quiet you feel now is progress.',
    'You created this calm. You can return to it anytime.',
    'Relaxation achieved – confidence restored.',
  ];

  Future<void> _preloadAudio() async {
    if (_audioPreloaded) return;
    try {
      await FlameAudio.audioCache.loadAll([_popFile, _winFile]);
      try {
        _popPool = await FlameAudio.createPool(
          _popFile,
          minPlayers: 3,
          maxPlayers: 6,
        );
      } catch (_) {}
      _audioPreloaded = true;
    } catch (_) {}
  }

  void _playPopSfx() {
    if (!_sfxEnabled) return;
    try {
      if (_popPool != null) {
        _popPool!.start(volume: 0.8);
      } else {
        FlameAudio.play(_popFile, volume: 0.8);
      }
    } catch (_) {}
  }

  Future<void> _syncBgm({bool forceRestart = false}) async {
    _bgmPlayer ??= AudioPlayer()..setReleaseMode(ReleaseMode.loop);

    if (!_musicEnabled ||
        _paused ||
        _showMenu ||
        _showPreGameTips ||
        stressPoints == 0) {
      if (_bgmPlaying) {
        try {
          await _bgmPlayer?.pause();
        } catch (_) {}
        _bgmPlaying = false;
      }
      return;
    }

    if (forceRestart && _bgmPlaying) {
      try {
        await _bgmPlayer?.stop();
      } catch (_) {}
      _bgmPlaying = false;
    }

    if (!_bgmPlaying) {
      try {
        await _bgmPlayer?.setVolume(0.4);
        await _bgmPlayer?.play(AssetSource('audio/' + _bgmFile), volume: 0.4);
        _bgmPlaying = true;
      } catch (_) {}
    } else {
      try {
        await _bgmPlayer?.resume();
      } catch (_) {}
    }
  }

  Future<void> _playWinSfx() async {
    if (!_sfxEnabled) return;
    if (_winPlayed) return;
    _winPlayed = true;
    try {
      FlameAudio.play(_winFile, volume: 0.9);
    } catch (_) {}
  }

  Future<void> _fadeOutBgm({
    Duration duration = const Duration(milliseconds: 800),
  }) async {
    if (!_bgmPlaying) return;
    try {
      final steps = 8;
      final startVol = 0.4;
      for (int i = 0; i < steps; i++) {
        final newVol = (startVol * (1 - i / (steps - 1))).clamp(0.0, 1.0);
        try {
          await _bgmPlayer?.setVolume(newVol);
        } catch (_) {}
        await Future.delayed(duration ~/ steps);
      }
      try {
        await _bgmPlayer?.pause();
        await _bgmPlayer?.setVolume(0.4);
      } catch (_) {}
      _bgmPlaying = false;
    } catch (_) {}
  }

  Future<void> _setMusicEnabled(bool value) async {
    if (_musicEnabled == value) return;
    if (mounted) {
      setState(() => _musicEnabled = value);
    } else {
      _musicEnabled = value;
    }
    if (!value) {
      try {
        await _bgmPlayer?.pause();
      } catch (_) {}
      _bgmPlaying = false;
    } else {
      await _syncBgm(forceRestart: true);
    }
  }

  Future<void> _setSfxEnabled(bool value) async {
    if (_sfxEnabled == value) return;
    if (mounted) {
      setState(() => _sfxEnabled = value);
    } else {
      _sfxEnabled = value;
    }
  }

  void _stopAllAudio() {
    try {
      _bgmPlayer?.stop();
    } catch (_) {}
    _bgmPlaying = false;
  }

  String _moodKeyForStress(int value) {
    if (value <= 10) return 'happy';
    if (value <= 35) return 'smile';
    if (value <= 50) return 'neutral';
    if (value <= 75) return 'confused';
    return 'angry';
  }

  IconData _moodIconForKey(String key) {
    switch (key) {
      case 'angry':
        return HugeIcons.strokeRoundedAngry;
      case 'confused':
        return HugeIcons.strokeRoundedConfused;
      case 'neutral':
        return HugeIcons.strokeRoundedNeutral;
      case 'smile':
        return HugeIcons.strokeRoundedSmile;
      case 'happy':
      default:
        return HugeIcons.strokeRoundedHappy;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _preloadAudio();
      await _syncBgm(forceRestart: true);
      if (!_showMenu) {
        _startSpawner();
      }
    });
  }

  @override
  void dispose() {
    _spawnTimer?.cancel();
    _countdownTimer?.cancel();
    _stopAllAudio();
    for (var bubble in bubbles) {
      bubble.controller.dispose();
    }
    try {
      _bgmPlayer?.dispose();
    } catch (_) {}
    super.dispose();
  }

  void _resetGame() {
    _stopAllAudio();
    for (var b in bubbles) {
      try {
        b.controller.dispose();
      } catch (_) {}
    }
    setState(() {
      bubbles.clear();
      stressPoints = 100;
      _winPlayed = false;
      _paused = false;
      _winQuote = null;
    });
    _syncBgm(forceRestart: true);
    _startSpawner();
  }

  void _pauseGame() {
    if (_paused) return;
    setState(() {
      _paused = true;
    });
    _spawnTimer?.cancel();
    for (var b in bubbles) {
      try {
        b.controller.stop(canceled: false);
      } catch (_) {}
    }
    try {
      _bgmPlayer?.pause();
    } catch (_) {}
  }

  void _resumeGame() {
    if (!_paused) return;
    setState(() {
      _paused = false;
    });
    for (var b in bubbles) {
      try {
        if (!b.controller.isCompleted) {
          b.controller.forward();
        }
      } catch (_) {}
    }
    if (stressPoints > 0) {
      _startSpawner();
    }
    _syncBgm();
  }

  void _startFromMenu() {
    for (var b in bubbles) {
      try {
        b.controller.stop();
        b.controller.dispose();
      } catch (_) {}
    }
    setState(() {
      bubbles.clear();
      stressPoints = 100;
      _paused = false;
      _winPlayed = false;
      _winQuote = null;
      _showMenu = false;
      _showPreGameTips = true;
      _countdown = 5;
    });
    _syncBgm(forceRestart: true);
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
      _countdown = 5;
    });
    _startSpawner();
    _syncBgm();
  }

  void _startSpawner() {
    _spawnTimer?.cancel();
    _spawnTimer = Timer.periodic(_spawnEvery, (_) {
      if (!mounted) return;
      if (stressPoints == 0) return;
      if (bubbles.length >= _maxBubbles) return;
      _spawnBubbleRandom();
    });
  }

  void _spawnBubbleRandom() {
    final size = MediaQuery.of(context).size;
    final dx = 20 + _rand.nextDouble() * (size.width - 40);
    final dy = size.height - 120;
    _createBubble(Offset(dx, dy));
  }

  Bubble _createBubble(Offset position) {
    final bubble = Bubble(
      id: DateTime.now().millisecondsSinceEpoch,
      startPosition: position,
      onExpire: _expireBubble,
      onTapPop: _userPopBubble,
      vsync: this,
    );
    setState(() {
      bubbles.add(bubble);
    });
    return bubble;
  }

  void _expireBubble(int bubbleId) {
    final idx = bubbles.indexWhere((b) => b.id == bubbleId);
    if (idx != -1) {
      final bubble = bubbles.removeAt(idx);
      try {
        bubble.controller.stop();
        bubble.controller.dispose();
      } catch (_) {}
      setState(() {});
    }
  }

  void _userPopBubble(int bubbleId) {
    if (_paused) return;
    final idx = bubbles.indexWhere((b) => b.id == bubbleId);
    if (idx == -1) return;

    final bubble = bubbles.removeAt(idx);
    try {
      bubble.controller.stop();
      bubble.controller.dispose();
    } catch (_) {}
    final willBeZero = (stressPoints - 1) <= 0;
    _playPopSfx();
    setState(() {
      stressPoints = math.max(0, stressPoints - 1);
    });
    if (willBeZero) {
      _spawnTimer?.cancel();
      _handleWin();
    }
    _syncBgm();
  }

  Future<void> _handleWin() async {
    try {
      await Future<void>.delayed(const Duration(milliseconds: 80));
      await _playWinSfx();
      await _fadeOutBgm();
      if (mounted) {
        setState(() {
          _winQuote = _winQuotes[_rand.nextInt(_winQuotes.length)];
        });
      }
    } catch (_) {}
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
        leading:
            _showMenu
                ? null
                : IconButton(
                  icon: const Icon(
                    HugeIcons.strokeRoundedPauseCircle,
                    color: Colors.white,
                    size: 30,
                  ),
                  onPressed: _paused ? null : _pauseGame,
                ),
        title: null,
        centerTitle: false,
      ),
      body: Listener(
        behavior: HitTestBehavior.translucent,
        child: Stack(
          children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF87CEEB),
                    Color(0xFFB6E5D8),
                    Color(0xFFE6F3FF),
                  ],
                  stops: [0.0, 0.5, 1.0],
                ),
              ),
            ),
            ...List.generate(3, (index) => _FloatingParticle(index: index)),
            Container(
              width: double.infinity,
              height: double.infinity,
              child: Stack(
                children: [
                  Center(
                    child: RepaintBoundary(
                      child: Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.white.withOpacity(0.35),
                              Colors.white.withOpacity(0.18),
                              Colors.white.withOpacity(0.08),
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.6),
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.white.withOpacity(0.22),
                              blurRadius: 12,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.spa,
                          color: Colors.white,
                          size: 45,
                        ),
                      ),
                    ),
                  ),
                  ...bubbles.map(
                    (bubble) => BubbleWidget(bubble: bubble, paused: _paused),
                  ),
                ],
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).padding.top + 55,
              left: 20,
              right: 20,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.95),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      spreadRadius: 2,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 700),
                          transitionBuilder: (child, animation) {
                            final curved = CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            );
                            return FadeTransition(
                              opacity: curved,
                              child: ScaleTransition(
                                scale: Tween<double>(
                                  begin: 0.9,
                                  end: 1.0,
                                ).animate(curved),
                                child: child,
                              ),
                            );
                          },
                          child: Icon(
                            _moodIconForKey(_moodKeyForStress(stressPoints)),
                            key: ValueKey(_moodKeyForStress(stressPoints)),
                            color: const Color(0xFF87CEEB),
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Stress Level',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2E3A59),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(4),
                        color: Colors.grey[200],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: stressPoints / 100,
                          backgroundColor: Colors.transparent,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            stressPoints > 60
                                ? Colors.redAccent
                                : stressPoints > 30
                                ? Colors.orangeAccent
                                : Colors.greenAccent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Stress: $stressPoints/100',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF2E3A59),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 44,
              left: 20,
              right: 20,
              child: const SizedBox.shrink(),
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
                        color: Color(0xFF87CEEB),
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
                                  color: Color(0xFF87CEEB),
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
                                _musicEnabled
                                    ? HugeIcons.strokeRoundedMusicNoteSquare02
                                    : HugeIcons.strokeRoundedMusicNoteSquare02,
                                color: const Color(0xFF87CEEB),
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
                              onPressed: () async {
                                await _setMusicEnabled(!_musicEnabled);
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF2E3A59),
                                side: const BorderSide(
                                  color: Color(0xFF87CEEB),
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
                                _sfxEnabled
                                    ? HugeIcons.strokeRoundedMusicNoteSquare01
                                    : HugeIcons.strokeRoundedMusicNoteSquare01,
                                color: const Color(0xFF87CEEB),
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
                              onPressed: () async {
                                await _setSfxEnabled(!_sfxEnabled);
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
                                backgroundColor: const Color(0xFF87CEEB),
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
                                  color: Color(0xFF87CEEB),
                                  width: 1.5,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () => Navigator.of(context).pop(),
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
            if (_showMenu)
              Positioned.fill(
                child: _BubbleStartMenuOverlay(
                  onStart: _startFromMenu,
                  onExit: () => Navigator.of(context).pop(),
                ),
              ),
            if (_showPreGameTips)
              Positioned.fill(child: _QuickTipsOverlay(countdown: _countdown)),
            if (stressPoints == 0)
              Positioned.fill(
                child: Container(color: Colors.black.withOpacity(0.25)),
              ),
            if (stressPoints == 0)
              Center(
                child: Container(
                  padding: const EdgeInsets.all(30),
                  margin: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Colors.white, const Color(0xFFF0F8FF)],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 30,
                        spreadRadius: 5,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              const Color(0xFF87CEEB).withOpacity(0.3),
                              const Color(0xFF87CEEB).withOpacity(0.1),
                            ],
                          ),
                        ),
                        child: const Icon(
                          Icons.spa,
                          color: Color(0xFF87CEEB),
                          size: 60,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        'Perfect Tranquility!',
                        style: GoogleFonts.poppins(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF2E3A59),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'You\'ve achieved complete relaxation 🌸',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          color: const Color(0xFF87CEEB),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_winQuote != null)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            _winQuote!,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 14.5,
                              color: const Color(0xFF2E3A59),
                              height: 1.35,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      const SizedBox(height: 24),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF87CEEB),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 0,
                              ),
                              onPressed: _resetGame,
                              child: Text(
                                'Play Again',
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
                                  color: Color(0xFF87CEEB),
                                  width: 1.5,
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: () {
                                Navigator.of(context).pop();
                              },
                              child: Text(
                                'Exit',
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
        ),
      ),
    );
  }
}

class _BubbleStartMenuOverlay extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onExit;
  const _BubbleStartMenuOverlay({required this.onStart, required this.onExit});

  @override
  Widget build(BuildContext context) {
    const Color neonCyan = Color(0xFF00E5FF);
    const Color deepTeal = Color(0xFF00B0B9);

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
                    Colors.black.withOpacity(0.35),
                    Colors.black.withOpacity(0.20),
                  ],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'BUBBLE',
                    style: GoogleFonts.poppins(
                      letterSpacing: 8,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          color: neonCyan.withOpacity(0.6),
                          blurRadius: 12,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'BREATH',
                    style: GoogleFonts.poppins(
                      letterSpacing: 6,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: neonCyan,
                    ),
                  ),
                  const SizedBox(height: 28),
                  _NeonMenuButton(
                    label: 'START',
                    icon: HugeIcons.strokeRoundedPlay,
                    gradient: const LinearGradient(
                      colors: [neonCyan, deepTeal],
                    ),
                    onPressed: onStart,
                  ),
                  const SizedBox(height: 14),
                  _NeonMenuButton(
                    label: 'EXIT',
                    icon: HugeIcons.strokeRoundedLogoutSquare01,
                    gradient: const LinearGradient(
                      colors: [neonCyan, deepTeal],
                    ),
                    onPressed: onExit,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NeonMenuButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Gradient gradient;

  const _NeonMenuButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.gradient,
  });

  @override
  State<_NeonMenuButton> createState() => _NeonMenuButtonState();
}

class _NeonMenuButtonState extends State<_NeonMenuButton> {
  bool _pressed = false;

  Color get _accentColor {
    if (widget.gradient is LinearGradient) {
      final g = widget.gradient as LinearGradient;
      if (g.colors.isNotEmpty) return g.colors.first;
    }
    return const Color(0xFF87CEEB);
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(28);
    final accent = _accentColor;

    return SizedBox(
      width: 240,
      height: 60,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        scale: _pressed ? 0.97 : 1.0,
        child: Material(
          color: Colors.transparent,
          child: ClipRRect(
            borderRadius: borderRadius,
            child: Stack(
              fit: StackFit.expand,
              children: [
                BackdropFilter(
                  filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: const SizedBox.expand(),
                ),
                Container(
                  decoration: BoxDecoration(
                    borderRadius: borderRadius,
                    gradient: RadialGradient(
                      center: const Alignment(-0.35, -0.75),
                      radius: 1.2,
                      colors: [
                        Colors.white.withOpacity(0.75),
                        Colors.white.withOpacity(0.45),
                        accent.withOpacity(0.28),
                      ],
                      stops: const [0.0, 0.45, 1.0],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.85),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.25),
                        blurRadius: 18,
                        spreadRadius: 1,
                        offset: const Offset(0, 2),
                      ),
                      BoxShadow(
                        color: accent.withOpacity(0.35),
                        blurRadius: 24,
                        spreadRadius: 3,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 6,
                  left: 10,
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.white.withOpacity(0.85),
                          Colors.white.withOpacity(0.0),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8,
                  right: 14,
                  child: Container(
                    width: 16,
                    height: 16,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.30),
                    ),
                  ),
                ),
                InkWell(
                  onTap: widget.onPressed,
                  onHighlightChanged: (v) => setState(() => _pressed = v),
                  splashColor: Colors.white24,
                  highlightColor: Colors.white10,
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(widget.icon, color: Colors.white, size: 24),
                          const SizedBox(width: 10),
                          Text(
                            widget.label,
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2.0,
                              shadows: [
                                Shadow(
                                  color: Colors.white.withOpacity(0.4),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class Bubble {
  final int id;
  final Offset startPosition;
  final Function(int) onExpire;
  final Function(int) onTapPop;
  late final AnimationController controller;
  late final Animation<Offset> positionAnimation;
  late final Animation<double> scaleAnimation;

  Bubble({
    required this.id,
    required this.startPosition,
    required this.onExpire,
    required this.onTapPop,
    required TickerProvider vsync,
  }) {
    controller = AnimationController(
      duration: Duration(milliseconds: 6000 + math.Random().nextInt(2000)),
      vsync: vsync,
    );

    final endY = startPosition.dy - 700;
    positionAnimation = Tween<Offset>(
      begin: startPosition,
      end: Offset(
        startPosition.dx + (math.Random().nextDouble() - 0.5) * 120,
        endY,
      ),
    ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut));

    scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: controller,
        curve: const Interval(0.0, 0.35, curve: Curves.elasticOut),
      ),
    );

    controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        onExpire(id);
      }
    });
    controller.forward();
  }
}

class BubbleWidget extends StatelessWidget {
  final Bubble bubble;
  final bool paused;

  const BubbleWidget({super.key, required this.bubble, this.paused = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: bubble.controller,
      builder: (context, child) {
        return Positioned(
          left: bubble.positionAnimation.value.dx - 25,
          top: bubble.positionAnimation.value.dy - 25,
          child: GestureDetector(
            onTap: paused ? null : () => bubble.onTapPop(bubble.id),
            child: RepaintBoundary(
              child: Transform.scale(
                scale: bubble.scaleAnimation.value,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      center: const Alignment(-0.3, -0.3),
                      colors: [
                        Colors.white.withOpacity(0.9),
                        Colors.white.withOpacity(0.6),
                        const Color(0xFF87CEEB).withOpacity(0.4),
                        const Color(0xFFB6E5D8).withOpacity(0.3),
                      ],
                      stops: const [0.0, 0.3, 0.7, 1.0],
                    ),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.8),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.18),
                        blurRadius: 6,
                        spreadRadius: 0.5,
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 12,
                        left: 15,
                        child: Container(
                          width: 15,
                          height: 15,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.95),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 30,
                        left: 35,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white.withOpacity(0.7),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _FloatingParticle extends StatefulWidget {
  final int index;

  const _FloatingParticle({required this.index});

  @override
  State<_FloatingParticle> createState() => _FloatingParticleState();
}

class _FloatingParticleState extends State<_FloatingParticle>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late double _startX;
  late double _startY;
  late double _size;
  late Color _color;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(seconds: 6 + (widget.index % 3)),
      vsync: this,
    );

    _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _startX = math.Random().nextDouble() * 400;
    _startY = 600 + math.Random().nextDouble() * 200;
    _size = 3 + math.Random().nextDouble() * 4;

    final colors = [
      Colors.white.withOpacity(0.6),
      const Color(0xFF87CEEB).withOpacity(0.4),
      const Color(0xFFB6E5D8).withOpacity(0.5),
      const Color(0xFFE6F3FF).withOpacity(0.7),
    ];
    _color = colors[widget.index % colors.length];

    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final progress = _animation.value;
        final currentY = _startY - (progress * 800);
        final currentX = _startX + math.sin(progress * math.pi * 4) * 30;

        return Positioned(
          left: currentX,
          top: currentY,
          child: Container(
            width: _size,
            height: _size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _color,
              boxShadow: [
                BoxShadow(
                  color: _color,
                  blurRadius: _size * 1.4,
                  spreadRadius: 0.6,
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
  final int countdown;

  const _QuickTipsOverlay({required this.countdown});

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
                        color: Color(0xFF87CEEB),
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
                  _tipLine('Tap bubbles to pop and reduce stress.'),
                  const SizedBox(height: 6),
                  _tipLine('Aim for gentle, rhythmic taps—no rush.'),
                  const SizedBox(height: 6),
                  _tipLine('Watch the stress bar glide down to 0.'),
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
                          color: const Color(0xFF87CEEB).withOpacity(0.12),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.timer,
                              color: Color(0xFF87CEEB),
                              size: 18,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Starting in $countdown',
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
        const Icon(Icons.bubble_chart, color: Color(0xFF87CEEB), size: 18),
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
