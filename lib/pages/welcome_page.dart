import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:lottie/lottie.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

  @override
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with SingleTickerProviderStateMixin {
  late AnimationController buttonController;
  late Animation<double> buttonAnimation;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    buttonController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    buttonAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: buttonController,
        curve: Curves.easeOut,
        reverseCurve: Curves.easeIn,
      ),
    );

    _checkFirstTime();
  }

  Future<void> _checkFirstTime() async {
    final prefs = await SharedPreferences.getInstance();
    final hasSeenWelcome = prefs.getBool('hasSeenWelcome') ?? false;

    if (hasSeenWelcome && mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  void dispose() {
    buttonController.dispose();
    super.dispose();
  }

  Future<bool> _verifyAppData() async {
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  void _handleGetStarted() async {
    setState(() => _isLoading = true);

    try {
      final bool isDataValid = await _verifyAppData();

      if (isDataValid) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('hasSeenWelcome', true);

        await buttonController.reverse();
        if (mounted) {
          Navigator.pushReplacementNamed(context, '/login');
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Unable to load app data. Please try again.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'An error occurred. Please try again.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Scaffold(
      backgroundColor: Color(0xFFF7F8FA),
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(height: responsive.getSpacing(150)),

              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.getPadding(25.0),
                ),
                child: Column(
                  children: [
                    // Title text
                    Text(
                      'Welcome to\nTranquil Mind',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Color(0xFF22215B),
                        fontSize: responsive.getFontSize(29),
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    SizedBox(height: responsive.getSpacing(5)),

                    // Subtitle
                    Text(
                      'A stress reliever app\ndesigned for students',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        color: Colors.grey,
                        fontSize: responsive.getFontSize(19),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: responsive.getSpacing(30)),

              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.getPadding(20),
                  ),
                  child: Lottie.network(
                    'https://lottie.host/d9ca518a-7da1-4917-be48-f4f617c08aa6/5iY5fyGkGR.json',
                    fit: BoxFit.contain,
                  ),
                ),
              ),

              // Button section
              Padding(
                padding: EdgeInsets.all(responsive.getPadding(25)),
                child: GestureDetector(
                  onTapDown:
                      _isLoading ? null : (_) => buttonController.forward(),
                  onTapUp: _isLoading ? null : (_) => _handleGetStarted(),
                  onTapCancel:
                      _isLoading ? null : () => buttonController.reverse(),
                  child: AnimatedBuilder(
                    animation: buttonAnimation,
                    builder:
                        (context, child) => Transform.scale(
                          scale: buttonAnimation.value,
                          child: Container(
                            padding: EdgeInsets.all(responsive.getPadding(20)),
                            decoration: BoxDecoration(
                              gradient:
                                  _isLoading
                                      ? null
                                      : const LinearGradient(
                                        colors: [
                                          Color(0xFF64B5F6),
                                          Color(0xFF1976D2),
                                        ],
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                              color: _isLoading ? Colors.grey : null,
                              borderRadius: BorderRadius.circular(
                                responsive.getBorderRadius(25),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (_isLoading
                                          ? Colors.grey
                                          : Color(0xFF1976D2))
                                      .withOpacity(0.3),
                                  blurRadius: responsive.getElevation(8),
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (_isLoading) ...[
                                  SizedBox(
                                    width: responsive.getIconSize(20),
                                    height: responsive.getIconSize(20),
                                    child: CircularProgressIndicator(
                                      color: Colors.white,
                                      strokeWidth: 3,
                                    ),
                                  ),

                                  SizedBox(width: responsive.getSpacing(12)),
                                ],
                                Text(
                                  _isLoading ? 'Loading...' : 'Get Started',
                                  style: GoogleFonts.poppins(
                                    color: Colors.white,
                                    fontSize: responsive.getFontSize(18),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (!_isLoading) ...[
                                  SizedBox(width: responsive.getSpacing(8)),
                                  Icon(
                                    Icons.arrow_forward_ios_rounded,
                                    color: Colors.white,
                                    size: responsive.getIconSize(20),
                                  ),
                                ],
                              ],
                            ),
                          ),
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
