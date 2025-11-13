import 'dart:math';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flame_audio/flame_audio.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:audioplayers/audioplayers.dart';

class ColorMatchMeditationPage extends StatefulWidget {
  const ColorMatchMeditationPage({super.key});

  @override
  State<ColorMatchMeditationPage> createState() =>
      _ColorMatchMeditationPageState();
}

class _ColorMatchMeditationPageState extends State<ColorMatchMeditationPage>
    with TickerProviderStateMixin {
  static const int _pairsCount = 10;
  static const int _gameSeconds = 90;
  bool _running = false;
  bool _showMenu = true;
  final Random _rand = Random();
  late int _timeLeft;
  Timer? _timer;
  bool _showPreGameTips = false;
  int _countdown = 5;
  Timer? _countdownTimer;

  static const List<_GameColor> _palette = [
    _GameColor('Red', Colors.red),
    _GameColor('Blue', Colors.blue),
    _GameColor('Green', Colors.green),
    _GameColor('Yellow', Colors.yellow),
    _GameColor('Orange', Colors.orange),
    _GameColor('Brown', Colors.brown),
    _GameColor('Purple', Colors.purple),
    _GameColor('Indigo', Colors.indigo),
    _GameColor('Pink', Colors.pink),
    _GameColor('Cyan', Colors.cyan),
  ];

  static const List<String> _stressQuotes = [
    'Breathe in calm, breathe out tension.',
    'You just proved you can focus. Let that confidence stay.',
    'Stillness grows each time you pause.',
    'Your mind just practiced quiet strength.',
    'Slow breaths reset a fast day.',
    'Peace is built in small mindful moments like this one.',
    'Soft mind. Steady heart. Relaxed energy.',
    'Let the colors you matched linger as calm inside you.',
  ];

  late List<_ColorTile> _tiles;
  _ColorTile? _first;
  _ColorTile? _second;
  bool _evaluating = false;

  int _matchesFound = 0;
  int _moves = 0;

  bool _matchFlash = false;
  bool _audioLoaded = false;
  static const String _tileSfx = 'color_tiles_sfx.wav';
  static const String _bgm = 'color_game_bgm.mp3';
  static const String _winSfx = 'color_winner_sfx.wav';
  static const String _loseSfx = 'color_lose_sfx.wav';
  bool _bgmStarted = false;
  bool _musicOn = true;
  bool _sfxOn = true;
  AudioPlayer? _bgmPlayer; 

  Future<void> _setMusicOn(bool value) async {
    if (_musicOn == value) return;
    setState(() => _musicOn = value);
    if (!value) {
      try {
        FlameAudio.bgm.pause();
      } catch (_) {}
      _bgmStarted = false;
    } else {
      if (_running && _matchesFound < _pairsCount) {
        _startBgm();
      }
    }
  }

  void _setSfxOn(bool value) {
    if (_sfxOn == value) return;
    setState(() => _sfxOn = value);
  }

  @override
  void initState() {
    super.initState();
    _timeLeft = _gameSeconds;
    _generateTiles();
    _preloadAudio();
    _bgmPlayer = AudioPlayer();
    _bgmPlayer!.setReleaseMode(ReleaseMode.loop);
  }

  Future<void> _preloadAudio() async {
    try {
      await FlameAudio.audioCache.load(_tileSfx);
      await FlameAudio.audioCache.load(_winSfx);
      await FlameAudio.audioCache.load(_loseSfx);
      _audioLoaded = true;
    } catch (_) {
      _audioLoaded = false;
    }
  }

  Future<void> _startBgm() async {
    if (!_musicOn) return;
    if (_bgmStarted) return;
    try {
      if (_bgmPlayer == null) {
        _bgmPlayer = AudioPlayer();
        _bgmPlayer!.setReleaseMode(ReleaseMode.loop);
      }
      await _bgmPlayer!.setVolume(0.35);
      await _bgmPlayer!.play(AssetSource('audio/' + _bgm), volume: 0.35);
      _bgmStarted = true;
    } catch (_) {
      _bgmStarted = false;
    }
  }

  void _generateTiles() {
    final pool = [..._palette]..shuffle(_rand);
    final chosen = pool.take(_pairsCount).toList();
    final temp = <_ColorTile>[];
    int id = 0;
    for (final c in chosen) {
      temp.add(_ColorTile(id: id++, data: c));
      temp.add(_ColorTile(id: id++, data: c));
    }
    temp.shuffle(_rand);
    _tiles = temp;
    _first = null;
    _second = null;
    _matchesFound = 0;
    _moves = 0;
    _matchFlash = false;
  }

  void _togglePause() {
    if (_showMenu) return;
    setState(() => _running = !_running);
    if (_bgmStarted) {
      if (_running) {
        if (_musicOn) {
          try {
            _bgmPlayer?.resume();
          } catch (_) {}
        }
      } else {
        try {
          _bgmPlayer?.pause();
        } catch (_) {}
      }
    }
  }

  void _startFromMenu() {
    setState(() {
      _running = false;
      _showMenu = false;
      _timeLeft = _gameSeconds;
      _matchesFound = 0;
      _moves = 0;
      _showPreGameTips = true;
      _countdown = 5;
    });
    _generateTiles();
    _startPreGameCountdown();
  }

  void _startPreGameCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_countdown <= 1) {
        t.cancel();
        _beginGameplayFromTips();
      } else {
        setState(() => _countdown -= 1);
      }
    });
  }

  void _beginGameplayFromTips() {
    setState(() {
      _showPreGameTips = false;
      _countdown = 5;
      _running = true;
    });
    _startTimer();
    _startBgm();
  }

  void _restart() {
    setState(() {
      _running = true;
      _timeLeft = _gameSeconds;
    });
    _generateTiles();
    _startTimer();
    if (_bgmStarted) {
      try {
        _bgmPlayer?.stop();
      } catch (_) {}
      _bgmStarted = false;
      _startBgm();
    }
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!_running) return;
      if (_timeLeft <= 1) {
        setState(() {
          _timeLeft = 0;
          _running = false;
        });
        if (_audioLoaded && _sfxOn) {
          try {
            FlameAudio.play(_loseSfx, volume: 0.65);
          } catch (_) {}
        }
        if (_bgmStarted) {
          try {
            _bgmPlayer?.stop();
          } catch (_) {}
          _bgmStarted = false;
        }
        _showEndDialog(timeUp: true);
        t.cancel();
      } else {
        setState(() => _timeLeft--);
      }
    });
  }

  Future<void> _showEndDialog({bool timeUp = false}) async {
    final completed = _matchesFound == _pairsCount;

    final accent =
        completed ? const Color(0xFF4D9BD4) : const Color(0xFFE57355);

    final String quote = _stressQuotes[_rand.nextInt(_stressQuotes.length)];

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 26,
            vertical: 24,
          ),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF18405A), Color(0xFF133445)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.35),
                  blurRadius: 30,
                  offset: const Offset(0, 16),
                ),
              ],
              border: Border.all(
                color: const Color(0xFF2E607A).withOpacity(0.35),
                width: 1.2,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(26, 30, 26, 24),
            child:
                completed
                    ? Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          HugeIcons.strokeRoundedSparkles,
                          size: 48,
                          color: accent,
                        ),
                        const SizedBox(height: 22),
                        Text(
                          'Congratulations!',
                          style: GoogleFonts.poppins(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFDBF1FF),
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 14),
                        Text(
                          quote,
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFCAE3F1),
                            letterSpacing: 0.3,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 30),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  _restart();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: accent,
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: Text(
                                  'Play Again',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).maybePop();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF46677B),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: Text(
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
                    )
                    : Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: LinearGradient(
                              colors: [
                                accent.withOpacity(0.18),
                                accent.withOpacity(0.55),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: accent.withOpacity(0.4),
                                blurRadius: 18,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Icon(
                            HugeIcons.strokeRoundedTime01,
                            size: 46,
                            color: accent,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          'Time Ended',
                          style: GoogleFonts.poppins(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFFBFDDEB),
                            letterSpacing: 0.4,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Time ran out – $_matchesFound of $_pairsCount pairs matched.',
                          style: GoogleFonts.poppins(
                            fontSize: 14.5,
                            color: const Color(0xFF8BB6C9),
                            fontWeight: FontWeight.w500,
                            height: 1.32,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 18),
                        Text(
                          quote,
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            height: 1.36,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFCAE3F1),
                            letterSpacing: 0.25,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 24),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  _restart();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4D9BD4),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: Text(
                                  'Play Again',
                                  style: GoogleFonts.poppins(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).maybePop();
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF46677B),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: Text(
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
        );
      },
    );
  }

  void _tapTile(_ColorTile tile) {
    if (!_running || _evaluating) return;
    if (tile.revealed || tile.matched) return;
    if (_audioLoaded) {
      if (_sfxOn) {
        try {
          FlameAudio.play(_tileSfx, volume: 0.55);
        } catch (_) {}
      }
    }
    setState(() => tile.revealed = true);
    if (_first == null) {
      _first = tile;
      return;
    }
    if (_second == null && tile != _first) {
      _second = tile;
      _evaluate();
    }
  }

  void _evaluate() {
    final a = _first;
    final b = _second;
    if (a == null || b == null) return;
    if (a.data.name == b.data.name) {
      setState(() {
        a.matched = true;
        b.matched = true;
        _matchesFound++;
        _matchFlash = true;
      });
      Future.delayed(const Duration(milliseconds: 400), () {
        if (!mounted) return;
        setState(() => _matchFlash = false);
      });
    } else {
      Future.delayed(const Duration(milliseconds: 550), () {
        if (!mounted) return;
        setState(() {
          a.revealed = false;
          b.revealed = false;
        });
      });
    }
    _resetSelection();
    _evaluating = false;
    if (_matchesFound == _pairsCount) {
      setState(() => _running = false);
      if (_audioLoaded && _sfxOn) {
        try {
          FlameAudio.play(_winSfx, volume: 0.7);
        } catch (_) {}
      }
      _showEndDialog();
      if (_bgmStarted) {
        try {
          _bgmPlayer?.stop();
        } catch (_) {}
        _bgmStarted = false;
      }
    }
  }

  void _resetSelection() {
    _first = null;
    _second = null;
    _moves++;
  }

  @override
  Widget build(BuildContext context) {
    final progress = _timeLeft / _gameSeconds;
    String two(int v) => v.toString().padLeft(2, '0');
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFFDAEFFB),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        automaticallyImplyLeading: false,
        title: null,
        actions:
            (_showMenu || _showPreGameTips)
                ? []
                : [
                  IconButton(
                    tooltip: _running ? 'Pause' : 'Resume',
                    onPressed: _togglePause,
                    icon: Icon(
                      _running
                          ? HugeIcons.strokeRoundedPause
                          : HugeIcons.strokeRoundedPlay,
                      color: const Color(0xFF1F2D38),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFDAEFFB),
                    Color(0xFFBEE3F8),
                    Color(0xFFA3D6F4),
                    Color(0xFF8CC9EE),
                  ],
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0.1, -0.3),
                    radius: 1.1,
                    colors: [Color(0x3354A9DC), Color(0x000F1E28)],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    'Match all $_pairsCount calming pairs.',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF304655),
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      color: const Color(0xFFE9F5FC),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.06),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: const Color(0xFFC9D7DF),
                        width: 1,
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: progress.clamp(0.0, 1.0),
                              backgroundColor: const Color(0xFFE2EBF1),
                              valueColor: AlwaysStoppedAnimation(
                                progress > 0.5
                                    ? const Color(0xFF4D9BD4)
                                    : progress > 0.25
                                    ? const Color(0xFF5FA3D7)
                                    : const Color(0xFFE57355),
                              ),
                              minHeight: 10,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${two(_timeLeft ~/ 60)}:${two(_timeLeft % 60)}',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF2F5B72),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _InfoChip(
                        icon: HugeIcons.strokeRoundedHappy,
                        label: 'Pairs: $_matchesFound/$_pairsCount',
                      ),
                      const SizedBox(width: 12),
                      _InfoChip(
                        icon: HugeIcons.strokeRoundedTarget02,
                        label: 'Moves: $_moves',
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Expanded(
                    child: Container(
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(28)),
                        color: Colors.transparent,
                      ),
                      padding: const EdgeInsets.all(18),
                      child: GridView.builder(
                        physics: const BouncingScrollPhysics(),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              mainAxisSpacing: 16,
                              crossAxisSpacing: 16,
                            ),
                        itemCount: _tiles.length,
                        itemBuilder: (context, index) {
                          final tile = _tiles[index];
                          return _MatchTile(
                            tile: tile,
                            onTap: () => _tapTile(tile),
                            matchFlash:
                                _matchFlash &&
                                (tile == _first ||
                                    tile == _second ||
                                    tile.matched),
                          );
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_showMenu)
            Positioned.fill(
              child: _ColorStartMenuOverlay(
                onStart: _startFromMenu,
                onExit: () => Navigator.of(context).maybePop(),
              ),
            ),
          if (_showPreGameTips)
            Positioned.fill(
              child: _ColorQuickTipsOverlay(countdown: _countdown),
            ),
          if (!_running &&
              !_showMenu &&
              !_showPreGameTips &&
              _matchesFound != _pairsCount)
            Positioned.fill(
              child: Container(
                color: Colors.black.withOpacity(0.22),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Material(
                      color: const Color(0xFFEAF4FB),
                      elevation: 12,
                      borderRadius: BorderRadius.circular(28),
                      clipBehavior: Clip.antiAlias,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 28,
                          vertical: 32,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFFE1F0FA),
                                    Color(0xFFCDE4F2),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                              ),
                              child: const Icon(
                                HugeIcons.strokeRoundedPause,
                                size: 38,
                                color: Color(0xFF24506E),
                              ),
                            ),
                            const SizedBox(height: 22),
                            Text(
                              'Paused',
                              style: GoogleFonts.poppins(
                                color: const Color(0xFF274257),
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 26),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF274257),
                                      side: const BorderSide(
                                        color: Color(0xFF4D9BD4),
                                        width: 1.2,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    icon: Icon(
                                      HugeIcons.strokeRoundedMusicNoteSquare02,
                                      color: const Color(0xFF4D9BD4),
                                      size: 20,
                                    ),
                                    label: Text(
                                      _musicOn ? 'Music On' : 'Music Off',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    onPressed: () async {
                                      await _setMusicOn(!_musicOn);
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    style: OutlinedButton.styleFrom(
                                      foregroundColor: const Color(0xFF274257),
                                      side: const BorderSide(
                                        color: Color(0xFF4D9BD4),
                                        width: 1.2,
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                    icon: Icon(
                                      HugeIcons.strokeRoundedMusicNoteSquare01,
                                      color: const Color(0xFF4D9BD4),
                                      size: 20,
                                    ),
                                    label: Text(
                                      _sfxOn ? 'SFX On' : 'SFX Off',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                    onPressed: () {
                                      _setSfxOn(!_sfxOn);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: _togglePause,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF4D9BD4),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                    ),
                                    child: Text(
                                      'Resume',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.of(context).maybePop();
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFE57355),
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 14,
                                      ),
                                    ),
                                    child: Text(
                                      'Quit',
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
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _countdownTimer?.cancel();
    if (_bgmStarted) {
      try {
        _bgmPlayer?.stop();
      } catch (_) {}
    }
    try {
      _bgmPlayer?.dispose();
    } catch (_) {}
    super.dispose();
  }
}

class _ColorStartMenuOverlay extends StatelessWidget {
  final VoidCallback onStart;
  final VoidCallback onExit;
  const _ColorStartMenuOverlay({required this.onStart, required this.onExit});

  @override
  Widget build(BuildContext context) {
    const Color green = Color(0xFF49D3A6);
    const Color red = Color(0xFFE57355);

    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF18405A), Color(0xFF133445)],
              ),
            ),
          ),
        ),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(),
                    Text(
                      'Calm Color Match',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFDBF1FF),
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Match pairs at your own pace. Breathe and enjoy the colors.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 15,
                        color: const Color(0xFFCAE3F1),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 30),
                    _RectMenuButton(
                      label: 'START',
                      icon: HugeIcons.strokeRoundedPlay,
                      gradient: const LinearGradient(colors: [green, green]),
                      onPressed: onStart,
                    ),
                    const SizedBox(height: 14),
                    _RectMenuButton(
                      label: 'EXIT',
                      icon: HugeIcons.strokeRoundedLogoutSquare01,
                      gradient: const LinearGradient(colors: [red, red]),
                      onPressed: onExit,
                    ),
                    const Spacer(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _RectMenuButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Gradient gradient;
  const _RectMenuButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    required this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final br = BorderRadius.circular(12);
    return SizedBox(
      width: double.infinity,
      height: 54,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient,
            borderRadius: br,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.12),
                blurRadius: 18,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: InkWell(
            onTap: onPressed,
            borderRadius: br,
            splashColor: Colors.white24,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white, size: 22),
                    const SizedBox(width: 10),
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GameColor {
  final String name;
  final Color color;
  const _GameColor(this.name, this.color);
}

class _ColorTile {
  final int id;
  final _GameColor data;
  bool revealed;
  bool matched;

  _ColorTile({required this.id, required this.data})
    : revealed = false,
      matched = false;
}

class _MatchTile extends StatefulWidget {
  final _ColorTile tile;
  final VoidCallback onTap;
  final bool matchFlash;
  const _MatchTile({
    required this.tile,
    required this.onTap,
    required this.matchFlash,
  });

  @override
  State<_MatchTile> createState() => _MatchTileState();
}

class _MatchTileState extends State<_MatchTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pulse = Tween(
      begin: 0.96,
      end: 1.04,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    final tile = widget.tile;
    final visible = tile.revealed || tile.matched;
    return AnimatedScale(
      duration: const Duration(milliseconds: 360),
      scale: widget.matchFlash ? 1.035 : 1.0,
      curve: Curves.easeOut,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              if (visible)
                BoxShadow(
                  color: tile.data.color.withOpacity(0.32),
                  blurRadius: 18,
                  spreadRadius: 0.2,
                  offset: const Offset(0, 6),
                ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AnimatedOpacity(
                opacity: visible ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 250),
                child: ScaleTransition(
                  scale:
                      widget.matchFlash
                          ? pulse
                          : const AlwaysStoppedAnimation(1.0),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: tile.data.color,
                    ),
                  ),
                ),
              ),
              AnimatedOpacity(
                opacity: visible ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 250),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: const Color(0xFFEAF1F5),
                    border: Border.all(
                      color: const Color(0xFFCCD7DE),
                      width: 1.6,
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      HugeIcons.strokeRoundedHelpSquare,
                      color: const Color(0xFF64727D),
                      size: 26,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  const _InfoChip({required this.icon, required this.label});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: const Color(0xFFE9F5FC),
        border: Border.all(color: const Color(0xFFC9D7DF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFF2F5B72), size: 19),
          const SizedBox(width: 6),
          Text(
            label,
            style: GoogleFonts.poppins(
              color: const Color(0xFF2F5B72),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _ColorQuickTipsOverlay extends StatelessWidget {
  final int countdown;
  const _ColorQuickTipsOverlay({required this.countdown});

  @override
  Widget build(BuildContext context) {
    const Color header = Color(0xFF4D9BD4);
    const Color card = Color(0xFFEAF4FB);
    const Color border = Color(0xFFC9D7DF);
    const Color text = Color(0xFF274257);
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned.fill(
          child: Container(color: Colors.black.withOpacity(0.25)),
        ),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 24),
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 22,
                      offset: const Offset(0, 10),
                    ),
                  ],
                  border: Border.all(color: border, width: 1.2),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          HugeIcons.strokeRoundedInformationCircle,
                          color: header,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Color Match Tips',
                          style: GoogleFonts.poppins(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _tip(
                      Icons.flip,
                      'Flip tiles to reveal colors; find matching pairs.',
                    ),
                    const SizedBox(height: 6),
                    _tip(
                      Icons.self_improvement,
                      'Take your time—steady attention beats rushing.',
                    ),
                    const SizedBox(height: 6),
                    _tip(
                      Icons.palette,
                      'Enjoy the colors and the calm between moves.',
                    ),
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDBEAF5),
                        borderRadius: BorderRadius.circular(40),
                        border: Border.all(color: const Color(0xFFC3D7E4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.timer, color: header, size: 18),
                          const SizedBox(width: 6),
                          Text(
                            'Starting in $countdown',
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF2F5B72),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Icon(icon, color: const Color(0xFF4D9BD4), size: 18),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 13.5,
              color: const Color(0xFF2F5B72),
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
