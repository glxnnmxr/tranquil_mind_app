import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../games/bubble_game.dart';
import '../games/color_game.dart';
import '../games/calming_catch_game.dart';
import '../games/reflection_river_game.dart';
import '../games/soothing_waves_game.dart';
import '../games/calm_colors_game.dart';
import '../games/sand_flow_game.dart';
import '../games/glow_path_game.dart';
import 'package:tranquil/utils/responsive_utils.dart';

class GamesPage extends StatelessWidget {
  const GamesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(
            HugeIcons.strokeRoundedArrowLeft02,
            color: Color(0xFF1976D2),
            size: responsive.getIconSize(30),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Mini-games',
          style: GoogleFonts.poppins(
            color: const Color(0xFF22215B),
            fontWeight: FontWeight.bold,
            fontSize: responsive.getFontSize(18),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.only(
          top: responsive.getSpacing(50.0),
          left: responsive.getPadding(20.0),
          right: responsive.getPadding(20.0),
          bottom: responsive.getPadding(20.0),
        ),
        child: _GamesList(),
      ),
    );
  }
}

class _GamesList extends StatelessWidget {
  _GamesList();

  final List<_GameEntry> _games = [
    _GameEntry(
      label: 'Breathing Bubble\nGame',
      color: const Color(0xFF00C6FF),
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF00C6FF), Color(0xFF0072FF)],
      ),
      icon: Icons.bubble_chart,
      builder: BubbleGamePage.new,
    ),
    _GameEntry(
      label: 'Color Match\nMeditation',
      color: const Color(0xFF7F00FF),
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF7F00FF), Color(0xFFE100FF)],
      ),
      icon: Icons.color_lens,
      builder: ColorMatchMeditationPage.new,
    ),
    _GameEntry(
      label: 'Calm Colors',
      color: const Color(0xFF6C63FF),
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF6C63FF), Color(0xFFB388FF)],
      ),
      icon: Icons.palette,
      builder: CalmColorsGamePage.new,
    ),
    _GameEntry(
      label: 'Calming\nCatch',
      color: const Color(0xFF11998E),
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF11998E), Color(0xFF38EF7D)],
      ),
      icon: Icons.toys,
      builder: CalmingCatchGamePage.new,
    ),
    _GameEntry(
      label: 'Reflection\nRiver',
      color: const Color(0xFFFFA751),
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFFFFA751), Color(0xFFFF5F6D)],
      ),
      icon: Icons.water_drop,
      builder: ReflectionRiverGamePage.new,
    ),
    _GameEntry(
      label: 'Soothing\nWaves',
      color: const Color(0xFF2193b0),
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF2193b0), Color(0xFF6dd5ed)],
      ),
      icon: Icons.waves,
      builder: SoothingWavesGamePage.new,
    ),
    _GameEntry(
      label: 'Sand\nFlow',
      color: const Color(0xFFE6B980),
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFFE6B980), Color(0xFFED8F03)],
      ),
      icon: Icons.hourglass_bottom,
      builder: SandFlowMenuPage.new,
    ),
    _GameEntry(
      label: 'Glow\nPath',
      color: const Color(0xFF243B55),
      gradient: const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xFF141E30), Color(0xFF243B55)],
      ),
      icon: Icons.star,
      builder: GlowPathGamePage.new,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return ListView.separated(
      itemCount: _games.length,
      separatorBuilder: (_, __) => SizedBox(height: responsive.getSpacing(20)),
      itemBuilder: (context, index) {
        final game = _games[index];
        return _GameTile(entry: game);
      },
    );
  }
}

class _GameEntry {
  final String label;
  final Color color;
  final Gradient? gradient;
  final IconData icon;
  final Widget Function() builder;

  const _GameEntry({
    required this.label,
    required this.color,
    this.gradient,
    required this.icon,
    required this.builder,
  });
}

class _GameTile extends StatelessWidget {
  final _GameEntry entry;
  const _GameTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final isBreathing = entry.label.startsWith('Breathing Bubble');
    final isColorMatch = entry.label.startsWith('Color Match');
    final isCalmColors = entry.label.startsWith('Calm Colors');
    final isCalmingCatch = entry.label.startsWith('Calming');
    final isReflectionRiver = entry.label.startsWith('Reflection');
    final isSoothingWaves = entry.label.startsWith('Soothing');
    final isSandFlow = entry.label.startsWith('Sand');
    final isGlowPath = entry.label.startsWith('Glow');
    return GestureDetector(
      onTap: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (context) => entry.builder()));
      },
      child: Container(
        height: responsive.getButtonHeight(88),
        decoration: BoxDecoration(
          color: entry.gradient == null ? entry.color : null,
          gradient: entry.gradient,
          borderRadius: BorderRadius.circular(responsive.getBorderRadius(16)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: responsive.getElevation(10),
              offset: Offset(0, responsive.getSpacing(3)),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(responsive.getBorderRadius(16)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (isBreathing)
                Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset(
                    'lib/images/icons/bubbles.png',
                    width: 90,
                    fit: BoxFit.cover,
                    color: Colors.white.withOpacity(0.35),
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),
              if (isColorMatch)
                Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset(
                    'lib/images/icons/colors.png',
                    width: 85,
                    fit: BoxFit.cover,
                    color: Colors.white.withOpacity(0.35),
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),
              if (isCalmColors)
                Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset(
                    'lib/images/icons/rgb.png',
                    width: 90,
                    fit: BoxFit.cover,
                    color: Colors.white.withOpacity(0.35),
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),
              if (isCalmingCatch)
                Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset(
                    'lib/images/icons/leaves.png',
                    width: 90,
                    fit: BoxFit.cover,
                    color: Colors.white.withOpacity(0.35),
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),
              if (isReflectionRiver)
                Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset(
                    'lib/images/icons/boat.png',
                    width: 95,
                    fit: BoxFit.cover,
                    color: Colors.white.withOpacity(0.35),
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),
              if (isSoothingWaves)
                Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset(
                    'lib/images/icons/wave.png',
                    width: 95,
                    fit: BoxFit.cover,
                    color: Colors.white.withOpacity(0.35),
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),
              if (isSandFlow)
                Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset(
                    'lib/images/icons/sand.png',
                    width: 95,
                    fit: BoxFit.cover,
                    color: Colors.white.withOpacity(0.35),
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),
              if (isGlowPath)
                Align(
                  alignment: Alignment.centerRight,
                  child: Image.asset(
                    'lib/images/icons/stars.png',
                    width: 95,
                    fit: BoxFit.cover,
                    color: Colors.white.withOpacity(0.35),
                    colorBlendMode: BlendMode.srcATop,
                  ),
                ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.getPadding(16.0),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        entry.label,
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: responsive.getFontSize(16),
                        ),
                      ),
                    ),
                    if (!isBreathing &&
                        !isColorMatch &&
                        !isCalmColors &&
                        !isCalmingCatch &&
                        !isReflectionRiver &&
                        !isSoothingWaves &&
                        !isSandFlow &&
                        !isGlowPath) ...[
                      SizedBox(width: responsive.getSpacing(12)),
                      Container(
                        height: responsive.scaleHeight(44),
                        width: responsive.scaleWidth(44),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: _RightIcon(entry: entry),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RightIcon extends StatelessWidget {
  final _GameEntry entry;
  const _RightIcon({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Icon(entry.icon, color: Colors.white);
  }
}

class BreathingBubbleGamePage extends StatelessWidget {
  const BreathingBubbleGamePage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PlaceholderGameScaffold(
      title: 'Breathing Bubble Game',
      description:
          'Focus on your breath. Inhale and exhale following the bubble\'s rhythm.',
    );
  }
}

class CalmingCatchPage extends StatelessWidget {
  const CalmingCatchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PlaceholderGameScaffold(
      title: 'Calming Catch',
      description:
          'Move calmly and catch soothing shapes while maintaining steady breathing.',
    );
  }
}

class ReflectionRiverPage extends StatelessWidget {
  const ReflectionRiverPage({super.key});

  @override
  Widget build(BuildContext context) {
    return _PlaceholderGameScaffold(
      title: 'Reflection River',
      description:
          'Write a short reflection and let it drift down the river to release it.',
    );
  }
}

class _PlaceholderGameScaffold extends StatelessWidget {
  final String title;
  final String description;

  const _PlaceholderGameScaffold({
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFFF7F8FA),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1976D2)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            color: const Color(0xFF22215B),
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: const SizedBox.shrink(),
    );
  }
}
