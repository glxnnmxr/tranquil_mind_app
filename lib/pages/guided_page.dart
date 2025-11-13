import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'dart:ui';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/scheduler.dart';
import 'package:lottie/lottie.dart';
import 'books_page.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class _SelfLoveCategoryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SelfLoveCategoryButton({
    required this.icon,
    required this.label,
    required this.onTap,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          vertical: responsive.getSpacing(18),
          horizontal: responsive.getPadding(18),
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(responsive.getBorderRadius(18)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: responsive.getElevation(8),
              offset: Offset(0, responsive.getSpacing(2)),
            ),
          ],
          border: Border.all(
            color: Color(0xFF1976D2).withOpacity(0.13),
            width: 1.2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: responsive.scaleWidth(44),
              height: responsive.scaleHeight(44),
              decoration: BoxDecoration(
                color: Color(0xFF1976D2).withOpacity(0.13),
                borderRadius: BorderRadius.circular(
                  responsive.getBorderRadius(12),
                ),
              ),
              child: Icon(
                icon,
                color: Color(0xFF1976D2),
                size: responsive.getIconSize(28),
              ),
            ),
            SizedBox(width: responsive.getSpacing(18)),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(17),
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF22215B),
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: Colors.grey[400],
              size: responsive.getIconSize(18),
            ),
          ],
        ),
      ),
    );
  }
}

class GuidedPage extends StatefulWidget {
  const GuidedPage({Key? key}) : super(key: key);

  @override
  _GuidedPageState createState() => _GuidedPageState();
}

class _GuidedPageState extends State<GuidedPage> {
  bool _hasInternet = true;
  late Connectivity _connectivity;
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();
    _checkInternet();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateInternetStatus,
    );
  }

  Future<void> _checkInternet() async {
    final result = await _connectivity.checkConnectivity();
    _updateInternetStatus(result);
  }

  void _updateInternetStatus(List<ConnectivityResult> result) {
    setState(() {
      _hasInternet = !result.contains(ConnectivityResult.none);
    });
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<_GuidedBoxData> guidedBoxes = [
      _GuidedBoxData(
        title: 'Relaxation',
        subtitle: 'Calm your mind and body',
        icon: Icons.spa_rounded,
        iconBg: const Color(0xFF64B5F6),
      ),
      _GuidedBoxData(
        title: 'Focus Boost',
        subtitle: 'Sharpen your concentration',
        icon: HugeIcons.strokeRoundedIdea01,
        iconBg: const Color(0xFF1976D2),
      ),
      _GuidedBoxData(
        title: 'Self-Love',
        subtitle: 'Improving healthy body',
        icon: Icons.favorite_rounded,
        iconBg: const Color(0xFF1976D2),
      ),
      _GuidedBoxData(
        title: 'Books',
        subtitle: 'Mindful reads and guides',
        icon: Icons.menu_book_rounded,
        iconBg: const Color(0xFF1976D2),
      ),
    ];

    void _showRelaxationModal(BuildContext context) {
      Navigator.of(context).push(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder:
              (context, animation, secondaryAnimation) =>
                  RelaxationFullScreenPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final scale = Tween<double>(begin: 0.85, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            );
            return ScaleTransition(scale: scale, child: child);
          },
        ),
      );
    }

    void _showPomodoroModal(BuildContext context) {
      Navigator.of(context).push(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 400),
          pageBuilder:
              (context, animation, secondaryAnimation) =>
                  FocusBoostFullScreenPage(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            final scale = Tween<double>(begin: 0.85, end: 1.0).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutBack),
            );
            return ScaleTransition(scale: scale, child: child);
          },
        ),
      );
    }

    void _showSelfLoveModal(BuildContext context) {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder:
            (context) => DraggableScrollableSheet(
              initialChildSize: 0.5,
              minChildSize: 0.3,
              maxChildSize: 0.8,
              expand: false,
              builder:
                  (context, scrollController) => Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF8E1), Color(0xFFE1F5FE)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(24),
                        topRight: Radius.circular(24),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 16,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: Container(
                              width: 60,
                              height: 6,
                              margin: const EdgeInsets.only(bottom: 18),
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          Center(
                            child: Text(
                              'Self-Love Activities',
                              style: GoogleFonts.poppins(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF22215B),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          _SelfLoveCategoryButton(
                            icon: Icons.accessibility_new,
                            label: 'Stretching',
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder:
                                    (context) => DraggableScrollableSheet(
                                      initialChildSize: 0.7,
                                      minChildSize: 0.5,
                                      maxChildSize: 0.95,
                                      expand: false,
                                      builder:
                                          (
                                            context,
                                            scrollController,
                                          ) => Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  const BorderRadius.only(
                                                    topLeft: Radius.circular(
                                                      24,
                                                    ),
                                                    topRight: Radius.circular(
                                                      24,
                                                    ),
                                                  ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.08),
                                                  blurRadius: 16,
                                                  offset: const Offset(0, -4),
                                                ),
                                              ],
                                            ),
                                            child: SingleChildScrollView(
                                              controller: scrollController,
                                              padding: const EdgeInsets.all(24),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    'Shoulder Stretch',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/335523ae-ea10-40fc-9e9f-a0e62acb84b8/YK2hZ28Q6G.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Stand or sit upright.',
                                                        ),
                                                        _StretchStep(
                                                          'Extend your right arm across your chest, keeping it straight.',
                                                        ),
                                                        _StretchStep(
                                                          'Use your left hand to gently press your right arm closer to your chest, just above the elbow.',
                                                        ),
                                                        _StretchStep(
                                                          'Keep your shoulders relaxed and down (don\'t shrug).',
                                                        ),
                                                        _StretchStep(
                                                          'Hold the stretch for 15–30 seconds while breathing slowly and deeply.',
                                                        ),
                                                        _StretchStep(
                                                          'Switch sides and repeat with the left arm.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 32),
                                                  // Cobra Pose
                                                  Text(
                                                    'Cobra Pose',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/e56b5b7a-869a-4761-aa9e-861ad51897a1/5whXTuJWsu.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Start lying face down on your mat, legs extended, the tops of your feet resting flat on the ground.',
                                                        ),
                                                        _StretchStep(
                                                          'Place your hands under your shoulders, elbows close to your sides.',
                                                        ),
                                                        _StretchStep(
                                                          'As you inhale, gently press through your palms and lift your chest off the floor.',
                                                        ),
                                                        _StretchStep(
                                                          '→ Keep your elbows slightly bent and shoulders away from your ears.',
                                                        ),
                                                        _StretchStep(
                                                          'Lift only as high as comfortable—your hips and lower ribs may stay on the floor.',
                                                        ),
                                                        _StretchStep(
                                                          'Keep your neck neutral, gazing slightly forward or down.',
                                                        ),
                                                        _StretchStep(
                                                          'Hold the pose for 15–30 seconds, breathing smoothly.',
                                                        ),
                                                        _StretchStep(
                                                          'Exhale and slowly lower your chest back down.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 32),
                                                  // Leg Up
                                                  Text(
                                                    'Leg Up',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/bee47e51-81a3-44e0-8e9d-2de10064674f/yyOXlvxRAm.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Lie flat on your back on a mat with your legs extended and arms resting at your sides or under your lower back for support.',
                                                        ),
                                                        _StretchStep(
                                                          'Keep your legs straight and together.',
                                                        ),
                                                        _StretchStep(
                                                          'Slowly lift both legs upward toward the ceiling until they form about a 90-degree angle with your torso (or as high as comfortable).',
                                                        ),
                                                        _StretchStep(
                                                          'Slowly lower your legs back down to just above the ground—don\'t let them rest fully—to keep your core engaged.',
                                                        ),
                                                        _StretchStep(
                                                          'Repeat 8–12 times, moving slowly and with control.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                    ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          _SelfLoveCategoryButton(
                            icon: Icons.self_improvement,
                            label: 'Yoga',
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder:
                                    (context) => DraggableScrollableSheet(
                                      initialChildSize: 0.7,
                                      minChildSize: 0.5,
                                      maxChildSize: 0.95,
                                      expand: false,
                                      builder:
                                          (
                                            context,
                                            scrollController,
                                          ) => Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  const BorderRadius.only(
                                                    topLeft: Radius.circular(
                                                      24,
                                                    ),
                                                    topRight: Radius.circular(
                                                      24,
                                                    ),
                                                  ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.08),
                                                  blurRadius: 16,
                                                  offset: const Offset(0, -4),
                                                ),
                                              ],
                                            ),
                                            child: SingleChildScrollView(
                                              controller: scrollController,
                                              padding: const EdgeInsets.all(24),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    'Pigeon Pose',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/21b13d41-4cc2-4c96-b860-033e2896d1f3/n1C7zjNziM.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Start in a tabletop position (on hands and knees).',
                                                        ),
                                                        _StretchStep(
                                                          'Bring your right knee forward, placing it behind your right wrist.',
                                                        ),
                                                        _StretchStep(
                                                          'Slide your right ankle toward your left wrist, adjusting how far it goes depending on your flexibility.',
                                                        ),
                                                        _StretchStep(
                                                          'The right shin can be angled back toward the body if you\'re a beginner.',
                                                        ),
                                                        _StretchStep(
                                                          'Extend your left leg straight behind you, with the top of your foot resting on the mat.',
                                                        ),
                                                        _StretchStep(
                                                          'Square your hips to the front as much as possible. Use a yoga block or folded blanket under your right hip if it doesn\'t reach the floor.',
                                                        ),
                                                        _StretchStep(
                                                          'Place your hands on the floor beside your hips or walk your hands forward to rest your forehead on the mat for a deeper stretch.',
                                                        ),
                                                        _StretchStep(
                                                          'Hold the pose for 30 seconds to 1 minute, breathing deeply.',
                                                        ),
                                                        _StretchStep(
                                                          'Slowly come out by pressing into your hands and moving back into tabletop or Downward Dog.',
                                                        ),
                                                        _StretchStep(
                                                          'Repeat on the other side.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 32),
                                                  // Lunge with Torso Twist
                                                  Text(
                                                    'Lunge with Torso Twist',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/2b2be3bf-3bd4-49e5-98b1-8843c2760c02/mIHgzk6SP0.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Stand upright, feet hip-width apart.',
                                                        ),
                                                        _StretchStep(
                                                          'Step forward with your right foot into a lunge position:',
                                                        ),
                                                        _StretchStep(
                                                          '  • Front knee bent at 90 degrees,',
                                                        ),
                                                        _StretchStep(
                                                          '  • Back leg extended straight behind you.',
                                                        ),
                                                        _StretchStep(
                                                          'As you lower into the lunge, twist your torso toward your front leg (right side).',
                                                        ),
                                                        _StretchStep(
                                                          'Keep your arms crossed in front of your chest or extended outward for balance.',
                                                        ),
                                                        _StretchStep(
                                                          'Hold the twist briefly (1–2 seconds), feeling the stretch in your spine and hips.',
                                                        ),
                                                        _StretchStep(
                                                          'Return your torso to the center, then push back to standing.',
                                                        ),
                                                        _StretchStep(
                                                          'Repeat on the left side.',
                                                        ),
                                                        _StretchStep(
                                                          'Perform 6–10 reps per side.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  // tree pose
                                                  const SizedBox(height: 32),
                                                  Text(
                                                    'Tree Pose',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/484b817a-4199-4bcb-aa34-f908592edd02/x88iU19myi.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Start standing tall in Mountain Pose (Tadasana), feet together, arms at your sides.',
                                                        ),
                                                        _StretchStep(
                                                          'Shift your weight onto your left foot, grounding it firmly into the floor.',
                                                        ),
                                                        _StretchStep(
                                                          'Bend your right knee and place the sole of your right foot against your left leg:',
                                                        ),
                                                        _StretchStep(
                                                          '  • Beginners: Place it below the knee (on the calf).',
                                                        ),
                                                        _StretchStep(
                                                          '  • Advanced: Place it above the knee (on the inner thigh).',
                                                        ),
                                                        _StretchStep(
                                                          '  • Avoid placing your foot on the knee joint.',
                                                        ),
                                                        _StretchStep(
                                                          'Bring your hands together at your chest in a prayer position (Anjali Mudra), or extend your arms overhead like tree branches.',
                                                        ),
                                                        _StretchStep(
                                                          'Focus your gaze on a point in front of you to help with balance.',
                                                        ),
                                                        _StretchStep(
                                                          'Breathe deeply and hold the pose for 20–30 seconds (or longer if steady).',
                                                        ),
                                                        _StretchStep(
                                                          'Slowly lower your right foot and return to standing.',
                                                        ),
                                                        _StretchStep(
                                                          'Repeat on the other side.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                    ),
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          _SelfLoveCategoryButton(
                            icon: Icons.directions_run,
                            label: 'Simple Exercise',
                            onTap: () {
                              showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: Colors.transparent,
                                builder:
                                    (context) => DraggableScrollableSheet(
                                      initialChildSize: 0.7,
                                      minChildSize: 0.5,
                                      maxChildSize: 0.95,
                                      expand: false,
                                      builder:
                                          (
                                            context,
                                            scrollController,
                                          ) => Container(
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  const BorderRadius.only(
                                                    topLeft: Radius.circular(
                                                      24,
                                                    ),
                                                    topRight: Radius.circular(
                                                      24,
                                                    ),
                                                  ),
                                              boxShadow: [
                                                BoxShadow(
                                                  color: Colors.black
                                                      .withOpacity(0.08),
                                                  blurRadius: 16,
                                                  offset: const Offset(0, -4),
                                                ),
                                              ],
                                            ),
                                            child: SingleChildScrollView(
                                              controller: scrollController,
                                              padding: const EdgeInsets.all(24),
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    'Dead Bug Pose',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/b4ec368c-a6fa-46d4-8936-4db6c25b193d/fSfxjDlwnh.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Lie on your back on a mat with your arms extended straight up toward the ceiling and your knees bent at 90 degrees (tabletop position).',
                                                        ),
                                                        _StretchStep(
                                                          'Engage your core by pulling your belly button down toward the mat. Your lower back should gently press against the floor.',
                                                        ),
                                                        _StretchStep(
                                                          'Slowly extend your right arm back toward the floor while straightening your left leg forward, lowering both just above the ground.',
                                                        ),
                                                        _StretchStep(
                                                          'Pause briefly, keeping your core tight and your back flat against the floor.',
                                                        ),
                                                        _StretchStep(
                                                          'Return your arm and leg to the starting position.',
                                                        ),
                                                        _StretchStep(
                                                          'Repeat on the other side (left arm + right leg).',
                                                        ),
                                                        _StretchStep(
                                                          'Perform 8–12 repetitions per side, moving slowly and with control.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  // Squat Reach Pose
                                                  const SizedBox(height: 32),
                                                  Text(
                                                    'Squat Reach',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/ac622ca3-487a-48c3-b9b4-b588992d8925/cg1oC5DEj6.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Stand tall, feet shoulder-width apart, arms at your sides.',
                                                        ),
                                                        _StretchStep(
                                                          'Lower into a squat by bending your knees and pushing your hips back, keeping your back flat and chest lifted.',
                                                        ),
                                                        _StretchStep(
                                                          'As you stand up from the squat, reach your right arm straight overhead while keeping your left arm by your side.',
                                                        ),
                                                        _StretchStep(
                                                          'Lower your arm as you squat back down again.',
                                                        ),
                                                        _StretchStep(
                                                          'On the next rise, reach your left arm overhead.',
                                                        ),
                                                        _StretchStep(
                                                          'Continue alternating arms with each squat repetition.',
                                                        ),
                                                        _StretchStep(
                                                          'Perform 10–15 reps, counting each squat.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  // Jumping Squats
                                                  const SizedBox(height: 32),
                                                  Text(
                                                    'Jumping Squats',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/77ba179b-362b-4d38-8ea5-9b5e635add64/VNAzvFltEb.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Stand tall, feet shoulder-width apart, arms relaxed at your sides.',
                                                        ),
                                                        _StretchStep(
                                                          'Lower into a squat position:',
                                                        ),
                                                        _StretchStep(
                                                          'Push your hips back.',
                                                        ),
                                                        _StretchStep(
                                                          'Keep your chest lifted and back straight.',
                                                        ),
                                                        _StretchStep(
                                                          'Bend your knees until your thighs are parallel to the ground (or as low as comfortable).',
                                                        ),
                                                        _StretchStep(
                                                          'From the bottom of the squat, explode upward, jumping as high as you can.',
                                                        ),
                                                        _StretchStep(
                                                          'Swing your arms upward to help with lift.',
                                                        ),
                                                        _StretchStep(
                                                          'Land softly, bending your knees as you return to a squat position to absorb the impact.',
                                                        ),
                                                        _StretchStep(
                                                          'Go directly into the next jump without locking your knees at the top.',
                                                        ),
                                                        _StretchStep(
                                                          'Perform 8–12 repetitions, resting briefly between sets.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  // Jumping Jacks
                                                  const SizedBox(height: 32),
                                                  Text(
                                                    'Jumping Jacks',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 18),
                                                  SizedBox(
                                                    height: 220,
                                                    child: Lottie.network(
                                                      'https://lottie.host/91484e6c-74d5-43ae-b972-81c101cb0b17/QBVAKrSl3h.json',
                                                      repeat: true,
                                                      fit: BoxFit.contain,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 24),
                                                  Align(
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: Text(
                                                      'How to do it:',
                                                      style:
                                                          GoogleFonts.poppins(
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 17,
                                                            color: Color(
                                                              0xFF22215B,
                                                            ),
                                                          ),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 10),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: Color(0xFFF7F8FA),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            16,
                                                          ),
                                                    ),
                                                    child: Column(
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .start,
                                                      children: [
                                                        _StretchStep(
                                                          'Start standing tall, feet together, arms relaxed by your sides.',
                                                        ),
                                                        _StretchStep(
                                                          'Jump your feet out to the sides while raising your arms overhead, forming a wide "X" shape with your body.',
                                                        ),
                                                        _StretchStep(
                                                          'Quickly jump your feet back together while lowering your arms to your sides.',
                                                        ),
                                                        _StretchStep(
                                                          'Continue repeating this movement at a steady pace.',
                                                        ),
                                                        _StretchStep(
                                                          'Perform for 30 seconds to 1 minute, or 20–30 repetitions, depending on your fitness level.',
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                    ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
            ),
      );
    }

    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                HugeIcons.strokeRoundedArrowLeft02,
                color: Color(0xFF1976D2),
                size: 30,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Guided Meditation',
              style: GoogleFonts.poppins(
                color: const Color(0xFF22215B),
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF7F8FA), Color(0xFFE3E8F0)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 0),
              child: Column(
                children: [
                  const SizedBox(height: 50),
                  Expanded(
                    child: ListView.separated(
                      itemCount: guidedBoxes.length,
                      separatorBuilder:
                          (context, i) => const SizedBox(height: 30),
                      itemBuilder: (context, i) {
                        final box = guidedBoxes[i];
                        if (i == 0) {
                          // Relaxation box
                          return _GuidedBox(
                            box: box,
                            onTap: () => _showRelaxationModal(context),
                          );
                        }
                        if (i == 1) {
                          // Focus Boost box
                          return _GuidedBox(
                            box: box,
                            onTap: () => _showPomodoroModal(context),
                          );
                        }
                        if (i == 2) {
                          // Self-Love box
                          return _GuidedBox(
                            box: box,
                            onTap: () => _showSelfLoveModal(context),
                          );
                        }
                        if (i == 3) {
                          // Books box
                          return _GuidedBox(
                            box: box,
                            onTap: () {
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  transitionDuration: const Duration(
                                    milliseconds: 350,
                                  ),
                                  pageBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) => const BooksPage(),
                                  transitionsBuilder: (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    final scaleTween = Tween<double>(
                                      begin: 0.95,
                                      end: 1.0,
                                    ).chain(
                                      CurveTween(curve: Curves.easeOutBack),
                                    );
                                    final fadeTween = Tween<double>(
                                      begin: 0,
                                      end: 1,
                                    ).chain(CurveTween(curve: Curves.easeOut));
                                    return FadeTransition(
                                      opacity: animation.drive(fadeTween),
                                      child: ScaleTransition(
                                        scale: animation.drive(scaleTween),
                                        child: child,
                                      ),
                                    );
                                  },
                                ),
                              );
                            },
                          );
                        }
                        return _GuidedBox(box: box);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }
}

class _GuidedBoxData {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  const _GuidedBoxData({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
  });
}

class _GuidedBox extends StatefulWidget {
  final _GuidedBoxData box;
  final VoidCallback? onTap;
  const _GuidedBox({required this.box, this.onTap, Key? key}) : super(key: key);

  @override
  State<_GuidedBox> createState() => _GuidedBoxState();
}

class _GuidedBoxState extends State<_GuidedBox> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final box = widget.box;
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.55),
                borderRadius: BorderRadius.circular(28),
                border: Border.all(
                  color: box.iconBg.withOpacity(0.18),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 40,
                    spreadRadius: 0,
                    offset: const Offset(0, 24),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    spreadRadius: 0,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(18.0),
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: box.iconBg.withOpacity(0.13),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: box.iconBg.withOpacity(0.10),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Icon(box.icon, color: box.iconBg, size: 36),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 24.0,
                        horizontal: 0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            box.title,
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF22215B),
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            box.subtitle,
                            style: GoogleFonts.poppins(
                              color: Colors.grey[700],
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 24.0, left: 8.0),
                    child: Icon(
                      HugeIcons.strokeRoundedArrowRight01,
                      color: Colors.grey.withOpacity(0.35),
                      size: 30,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Calming Audio Player
enum _AudioMode { breath, music }

class _TrackInfo {
  final String title;
  final String asset;
  const _TrackInfo({required this.title, required this.asset});
}

class CalmingAudioPlayer extends StatefulWidget {
  @override
  State<CalmingAudioPlayer> createState() => _CalmingAudioPlayerState();
}

class _CalmingAudioPlayerState extends State<CalmingAudioPlayer> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  bool _isPlaying = false;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  _AudioMode _mode = _AudioMode.breath;

  // Breath tracks list
  final List<_TrackInfo> _breathTracks = const <_TrackInfo>[
    _TrackInfo(title: 'Meditation 1', asset: 'audio/meditation_1.mp3'),
    _TrackInfo(title: 'Meditation 2', asset: 'audio/meditation_2.mp3'),
    _TrackInfo(title: 'Meditation 3', asset: 'audio/meditation_3.mp3'),
    _TrackInfo(title: 'Meditation 4', asset: 'audio/meditation_4.mp3'),
    _TrackInfo(title: 'Meditation 5', asset: 'audio/meditation_5.mp3'),
    _TrackInfo(title: 'Meditation 6', asset: 'audio/meditation_6.mp3'),
    _TrackInfo(title: 'Meditation 7', asset: 'audio/meditation_7.mp3'),
    _TrackInfo(title: 'Meditation 8', asset: 'audio/meditation_8.mp3'),
    _TrackInfo(title: 'Meditation 9', asset: 'audio/meditation_9.mp3'),
    _TrackInfo(title: 'Meditation 10', asset: 'audio/meditation_10.mp3'),
  ];

  // Music tracks list
  final List<_TrackInfo> _musicTracks = const <_TrackInfo>[
    _TrackInfo(title: 'Dreamland', asset: 'musics/dreamland.mp3'),
    _TrackInfo(title: 'Warming Light', asset: 'musics/warming_light.mp3'),
    _TrackInfo(title: 'Home', asset: 'musics/home.mp3'),
    _TrackInfo(title: 'Helen', asset: 'musics/helen.mp3'),
    _TrackInfo(title: 'Undertow', asset: 'musics/undertow.mp3'),
    _TrackInfo(title: 'Dreamcatcher', asset: 'musics/dreamcatcher.mp3'),
    _TrackInfo(title: 'Embrace', asset: 'musics/embrace.mp3'),
    _TrackInfo(title: 'Way Home', asset: 'musics/way_home.mp3'),
    _TrackInfo(title: 'Dawn', asset: 'musics/dawn.mp3'),
    _TrackInfo(title: 'Fragments', asset: 'musics/fragments.mp3'),
    _TrackInfo(title: 'Purpose', asset: 'musics/purpose.mp3'),
    _TrackInfo(title: 'Lights', asset: 'musics/lights.mp3'),
    _TrackInfo(title: 'Unexplored Moon', asset: 'musics/unexplored_moon.mp3'),
    _TrackInfo(title: 'Ethereal', asset: 'musics/ethereal.mp3'),
    _TrackInfo(title: 'Shine', asset: 'musics/shine.mp3'),
  ];
  int _musicIndex = 0;
  int _breathIndex = 0;

  String get _audioAsset =>
      _mode == _AudioMode.breath
          ? _breathTracks[_breathIndex].asset
          : _musicTracks[_musicIndex].asset;

  String get _currentTitle =>
      _mode == _AudioMode.breath
          ? _breathTracks[_breathIndex].title
          : _musicTracks[_musicIndex].title;

  String get _currentQuote {
    if (_mode == _AudioMode.breath) {
      return 'Almost everything will work again if you unplug it for a few minutes, including you.';
    } else {
      return 'Let the music carry your thoughts away and bring your focus back gently.';
    }
  }

  @override
  void initState() {
    super.initState();
    _audioPlayer.onPlayerStateChanged.listen((state) {
      setState(() {
        _isPlaying = state == PlayerState.playing;
      });
    });
    _audioPlayer.onDurationChanged.listen((d) {
      setState(() {
        _duration = d;
      });
    });
    _audioPlayer.onPositionChanged.listen((p) {
      setState(() {
        _position = p;
      });
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  String _formatTime(Duration d) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(d.inMinutes.remainder(60));
    final seconds = twoDigits(d.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  Future<void> _skip(int seconds) async {
    final newPosition = _position + Duration(seconds: seconds);
    final clamped =
        newPosition < Duration.zero
            ? Duration.zero
            : (newPosition > _duration ? _duration : newPosition);
    await _audioPlayer.seek(clamped);
  }

  Future<void> _playCurrent({bool restart = true}) async {
    if (!_isPlaying && !restart) return;
    await _audioPlayer.stop();
    await _audioPlayer.play(AssetSource(_audioAsset));
  }

  Future<void> _nextTrack() async {
    if (_mode == _AudioMode.music) {
      setState(() {
        _musicIndex = (_musicIndex + 1) % _musicTracks.length;
      });
      if (_isPlaying) await _playCurrent();
    } else if (_mode == _AudioMode.breath && _breathTracks.length > 1) {
      setState(() {
        _breathIndex = (_breathIndex + 1) % _breathTracks.length;
      });
      if (_isPlaying) await _playCurrent();
    }
  }

  Future<void> _previousTrack() async {
    if (_mode == _AudioMode.music) {
      setState(() {
        _musicIndex =
            (_musicIndex - 1 + _musicTracks.length) % _musicTracks.length;
      });
      if (_isPlaying) await _playCurrent();
    } else if (_mode == _AudioMode.breath && _breathTracks.length > 1) {
      setState(() {
        _breathIndex =
            (_breathIndex - 1 + _breathTracks.length) % _breathTracks.length;
      });
      if (_isPlaying) await _playCurrent();
    }
  }

  void _showTrackList(BuildContext context) {
    final tracks = _mode == _AudioMode.breath ? _breathTracks : _musicTracks;
    final currentIndex =
        _mode == _AudioMode.breath ? _breathIndex : _musicIndex;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.55,
          minChildSize: 0.35,
          maxChildSize: 0.85,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEAF6FB), Color(0xFFD6EFFF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(28),
                  topRight: Radius.circular(28),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 20,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 60,
                    height: 6,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.65),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                    child: Row(
                      children: [
                        Icon(
                          HugeIcons.strokeRoundedPlaylist03,
                          color: const Color(0xFF1976D2),
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _mode == _AudioMode.breath
                                ? 'Breathing Tracks'
                                : 'Music Tracks',
                            style: GoogleFonts.poppins(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF22215B),
                            ),
                          ),
                        ),
                        Text(
                          '${tracks.length}',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            color: Colors.blueGrey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: tracks.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, i) {
                        final t = tracks[i];
                        final selected = i == currentIndex;
                        return InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () async {
                            setState(() {
                              if (_mode == _AudioMode.breath) {
                                _breathIndex = i;
                              } else {
                                _musicIndex = i;
                              }
                            });
                            if (_isPlaying) {
                              await _playCurrent();
                            }
                            if (Navigator.of(context).canPop()) {
                              Navigator.of(context).pop();
                            }
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOut,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(18),
                              color:
                                  selected
                                      ? const Color(
                                        0xFF1976D2,
                                      ).withOpacity(0.12)
                                      : Colors.white.withOpacity(0.80),
                              border: Border.all(
                                color:
                                    selected
                                        ? const Color(
                                          0xFF1976D2,
                                        ).withOpacity(0.55)
                                        : const Color(
                                          0xFF64B5F6,
                                        ).withOpacity(0.30),
                                width: 1.2,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 46,
                                  height: 46,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: const LinearGradient(
                                      colors: [
                                        Color(0xFF64B5F6),
                                        Color(0xFF1976D2),
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Center(
                                    child: Icon(
                                      HugeIcons.strokeRoundedPlaylist03,
                                      size: 24,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        t.title,
                                        style: GoogleFonts.poppins(
                                          fontSize: 15.5,
                                          fontWeight: FontWeight.w600,
                                          color: const Color(0xFF22215B),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        _mode == _AudioMode.breath
                                            ? 'Breathing'
                                            : 'Music',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12.5,
                                          color: Colors.blueGrey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (selected)
                                  Icon(
                                    Icons.check_circle,
                                    color: const Color(0xFF1976D2),
                                    size: 26,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _miniControl({
    required IconData icon,
    required VoidCallback onPressed,
    String? tooltip,
    bool enabled = true,
  }) {
    final btn = Opacity(
      opacity: enabled ? 1.0 : 0.45,
      child: Container(
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color:
              enabled
                  ? const Color(0xFF1976D2).withOpacity(0.10)
                  : const Color(0xFF1976D2).withOpacity(0.06),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
          border: Border.all(
            color: const Color(0xFF64B5F6).withOpacity(0.35),
            width: 1,
          ),
        ),
        child: IconButton(
          icon: Icon(
            icon,
            size: 24,
            color: enabled ? const Color(0xFF1976D2) : Colors.blueGrey[300],
          ),
          onPressed: enabled ? onPressed : null,
          splashRadius: 28,
          tooltip: tooltip,
        ),
      ),
    );
    return btn;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _AudioModeToggle(
          mode: _mode,
          onChanged: (m) async {
            if (_mode == m) return;
            final wasPlaying = _isPlaying;
            setState(() => _mode = m);
            await _audioPlayer.stop();
            if (wasPlaying) {
              await _audioPlayer.play(AssetSource(_audioAsset));
            }
          },
        ),
        const SizedBox(height: 20),
        // Meditation image
        SizedBox(
          width: 250,
          height: 250,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 500),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child:
                _mode == _AudioMode.breath
                    ? ClipRRect(
                      key: const ValueKey('lottie_breath'),
                      borderRadius: BorderRadius.circular(18),
                      child: Lottie.network(
                        'https://lottie.host/86341b51-24c2-4ec3-941c-375f8517a924/MHPV9B38Nm.json',
                        fit: BoxFit.cover,
                        repeat: true,
                        animate: true,
                      ),
                    )
                    : ClipRRect(
                      key: const ValueKey('lottie_music'),
                      borderRadius: BorderRadius.circular(18),
                      child: Lottie.network(
                        'https://lottie.host/eeab2932-adec-479c-989f-ae0dd4df0ed9/5aYdxfICT1.json',
                        fit: BoxFit.cover,
                        repeat: true,
                        animate: true,
                      ),
                    ),
          ),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFFE3F2FD),
              ),
              child: const Icon(
                Icons.spa_rounded,
                color: Color(0xFF64B5F6),
                size: 30,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _mode == _AudioMode.breath
                        ? 'Calming Audio'
                        : 'Relaxing Music',
                    style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1976D2),
                    ),
                  ),
                  Text(
                    _currentTitle,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.blueGrey[600],
                    ),
                  ),
                ],
              ),
            ),
            // Playlist icon button
            _PlaylistButton(onTap: () => _showTrackList(context)),
          ],
        ),
        const SizedBox(height: 18),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
            overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
            activeTrackColor: const Color(0xFF64B5F6),
            inactiveTrackColor: const Color(0xFFE3E8F0),
            thumbColor: const Color(0xFF64B5F6),
            overlayColor: const Color(0x2264B5F6),
          ),
          child: Slider(
            min: 0,
            max: _duration.inSeconds.toDouble(),
            value: _position.inSeconds.clamp(0, _duration.inSeconds).toDouble(),
            onChanged: (value) async {
              final pos = Duration(seconds: value.toInt());
              await _audioPlayer.seek(pos);
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              _formatTime(_position),
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.blueGrey),
            ),
            Text(
              _formatTime(_duration),
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.blueGrey),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _miniControl(
              icon: Icons.skip_previous_rounded,
              onPressed: _previousTrack,
              tooltip: 'Previous Track',
              enabled:
                  _mode == _AudioMode.music ||
                  (_mode == _AudioMode.breath && _breathTracks.length > 1),
            ),
            const SizedBox(width: 10),
            _miniControl(
              icon: Icons.replay_5_rounded,
              onPressed: () => _skip(-5),
              tooltip: '-5 seconds',
            ),
            const SizedBox(width: 16),

            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.10),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(
                  color: Colors.white.withOpacity(0.35),
                  width: 1.2,
                ),
              ),
              child: IconButton(
                icon: Icon(
                  _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                ),
                iconSize: 40,
                color: Colors.white,
                onPressed: () async {
                  if (_isPlaying) {
                    await _audioPlayer.pause();
                  } else {
                    await _audioPlayer.play(AssetSource(_audioAsset));
                  }
                },
                splashRadius: 40,
              ),
            ),
            const SizedBox(width: 16),
            _miniControl(
              icon: Icons.forward_5_rounded,
              onPressed: () => _skip(5),
              tooltip: '+5 seconds',
            ),
            const SizedBox(width: 10),
            _miniControl(
              icon: Icons.skip_next_rounded,
              onPressed: _nextTrack,
              tooltip: 'Next Track',
              enabled:
                  _mode == _AudioMode.music ||
                  (_mode == _AudioMode.breath && _breathTracks.length > 1),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _CalmingQuote(text: _currentQuote),
        const SizedBox(height: 18),
        Padding(
          padding: EdgeInsets.only(bottom: 6.0),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'How to do:',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Color(0xFF22215B),
              ),
            ),
          ),
        ),
        // Breathing animation
        _BreathingExercise(isPlaying: _isPlaying),
      ],
    );
  }
}

class _PlaylistButton extends StatelessWidget {
  final VoidCallback onTap;
  const _PlaylistButton({required this.onTap});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 4.0),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF1976D2).withOpacity(0.10),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFF64B5F6).withOpacity(0.45),
              width: 1.2,
            ),
          ),
          child: const Icon(
            HugeIcons.strokeRoundedPlaylist03,
            color: Color(0xFF1976D2),
            size: 26,
          ),
        ),
      ),
    );
  }
}

class _BreathingExercise extends StatefulWidget {
  final bool isPlaying;
  const _BreathingExercise({Key? key, required this.isPlaying})
    : super(key: key);
  @override
  State<_BreathingExercise> createState() => _BreathingExerciseState();
}

enum _BreathPhase { inhale, hold, exhale }

class _BreathingExerciseState extends State<_BreathingExercise>
    with SingleTickerProviderStateMixin {
  _BreathPhase _phase = _BreathPhase.inhale;
  int _secondsLeft = 4;
  late int _phaseDuration;
  late AnimationController _progressController;

  static const int inhaleSeconds = 4;
  static const int holdSeconds = 7;
  static const int exhaleSeconds = 8;

  @override
  void initState() {
    super.initState();
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: inhaleSeconds),
      upperBound: 1.0,
      lowerBound: 0.0,
    );
    _progressController.addListener(_onTick);
    if (widget.isPlaying) {
      _startPhase(_BreathPhase.inhale);
    }
  }

  @override
  void didUpdateWidget(covariant _BreathingExercise oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !oldWidget.isPlaying) {
      _startPhase(_phase);
    } else if (!widget.isPlaying && oldWidget.isPlaying) {
      _progressController.stop();
    }
  }

  void _onTick() {
    final elapsed = _progressController.value * _phaseDuration;
    final secondsLeft = (_phaseDuration - elapsed).ceil().clamp(
      0,
      _phaseDuration,
    );
    if (secondsLeft != _secondsLeft) {
      setState(() {
        _secondsLeft = secondsLeft;
      });
    }
    if (_progressController.isCompleted) {
      switch (_phase) {
        case _BreathPhase.inhale:
          _startPhase(_BreathPhase.hold);
          break;
        case _BreathPhase.hold:
          _startPhase(_BreathPhase.exhale);
          break;
        case _BreathPhase.exhale:
          _startPhase(_BreathPhase.inhale);
          break;
      }
    }
  }

  void _startPhase(_BreathPhase phase) {
    setState(() {
      _phase = phase;
      switch (phase) {
        case _BreathPhase.inhale:
          _phaseDuration = inhaleSeconds;
          _secondsLeft = inhaleSeconds;
          _progressController.duration = const Duration(seconds: inhaleSeconds);
          break;
        case _BreathPhase.hold:
          _phaseDuration = holdSeconds;
          _secondsLeft = holdSeconds;
          _progressController.duration = const Duration(seconds: holdSeconds);
          break;
        case _BreathPhase.exhale:
          _phaseDuration = exhaleSeconds;
          _secondsLeft = exhaleSeconds;
          _progressController.duration = const Duration(seconds: exhaleSeconds);
          break;
      }
      _progressController.reset();
      if (widget.isPlaying) {
        _progressController.forward();
      }
    });
  }

  @override
  void dispose() {
    _progressController.removeListener(_onTick);
    _progressController.dispose();
    super.dispose();
  }

  String get _label {
    switch (_phase) {
      case _BreathPhase.inhale:
        return "Inhale";
      case _BreathPhase.hold:
        return "Hold";
      case _BreathPhase.exhale:
        return "Exhale";
    }
  }

  Color get _phaseColor {
    switch (_phase) {
      case _BreathPhase.inhale:
        return const Color(0xFF64B5F6);
      case _BreathPhase.hold:
        return Colors.amber[600]!;
      case _BreathPhase.exhale:
        return const Color(0xFF1976D2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double size = 140;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              AnimatedBuilder(
                animation: _progressController,
                builder: (context, child) {
                  return SizedBox(
                    width: size,
                    height: size,
                    child: CircularProgressIndicator(
                      value: _progressController.value,
                      strokeWidth: 10,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(_phaseColor),
                    ),
                  );
                },
              ),
              Container(
                width: size - 28,
                height: size - 28,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blueAccent.withOpacity(0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder:
                          (child, anim) => FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(scale: anim, child: child),
                          ),
                      child: Text(
                        _label,
                        key: ValueKey(_label),
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _phaseColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 400),
                      transitionBuilder:
                          (child, anim) => FadeTransition(
                            opacity: anim,
                            child: ScaleTransition(scale: anim, child: child),
                          ),
                      child: Text(
                        '$_secondsLeft',
                        key: ValueKey(_secondsLeft),
                        style: GoogleFonts.poppins(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(
          "4-7-8 Breathing: Inhale, hold, exhale",
          style: GoogleFonts.poppins(color: Colors.grey[700], fontSize: 13),
        ),
      ],
    );
  }
}

// Calming Quote stub
class _CalmingQuote extends StatelessWidget {
  final String text;
  const _CalmingQuote({Key? key, required this.text}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Calming Quote',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFF22215B),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[100],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            text,
            style: GoogleFonts.poppins(
              color: Colors.grey[800],
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}

class _AudioModeToggle extends StatefulWidget {
  final _AudioMode mode;
  final ValueChanged<_AudioMode> onChanged;
  const _AudioModeToggle({
    Key? key,
    required this.mode,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<_AudioModeToggle> createState() => _AudioModeToggleState();
}

class _AudioModeToggleState extends State<_AudioModeToggle> {
  double _dragX = 0;
  bool _dragging = false;

  void _finishDrag(Size size) {
    final threshold = 0;
    final decided = _dragX >= threshold ? _AudioMode.music : _AudioMode.breath;
    widget.onChanged(decided);
    setState(() {
      _dragX = 0;
      _dragging = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool isMusic = widget.mode == _AudioMode.music;

    final Alignment baseAlign =
        isMusic ? Alignment.centerRight : Alignment.centerLeft;
    final double dragOffsetFactor =
        (_dragging ? _dragX.clamp(-1, 1) : 0) * 0.45;
    final Alignment effectiveAlign = Alignment(
      (baseAlign.x == -1 ? -1 : 1) *
          (1 + dragOffsetFactor * (baseAlign.x == -1 ? 1 : -1)),
      0,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final width =
            constraints.maxWidth == double.infinity
                ? 260.0
                : constraints.maxWidth;
        final knobWidth = (width - 12) / 2;
        return GestureDetector(
          onHorizontalDragStart: (_) => setState(() => _dragging = true),
          onHorizontalDragUpdate: (d) {
            setState(() => _dragX += d.primaryDelta! / width * 2);
          },
          onHorizontalDragEnd: (_) => _finishDrag(Size(width, 52)),
          onTapUp: (d) {
            final localX = d.localPosition.dx;
            final half = width / 2;
            final newMode =
                localX > half ? _AudioMode.music : _AudioMode.breath;
            widget.onChanged(newMode);
          },
          child: Container(
            width: width,
            height: 52,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              gradient: LinearGradient(
                colors: [
                  const Color(0xFFE3F2FD),
                  const Color(0xFFE0F7FA).withOpacity(0.9),
                ],
              ),
              border: Border.all(
                color: const Color(0xFF64B5F6).withOpacity(0.35),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                // Labels
                Row(
                  children: [
                    Expanded(
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.spa_rounded,
                              size: 18,
                              color:
                                  isMusic
                                      ? Colors.blueGrey[500]
                                      : const Color(0xFF1976D2),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Breath',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color:
                                    isMusic
                                        ? Colors.blueGrey[500]
                                        : const Color(0xFF1976D2),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.music_note_rounded,
                              size: 18,
                              color:
                                  isMusic
                                      ? const Color(0xFF1976D2)
                                      : Colors.blueGrey[500],
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Music',
                              style: GoogleFonts.poppins(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color:
                                    isMusic
                                        ? const Color(0xFF1976D2)
                                        : Colors.blueGrey[500],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                // Knob
                AnimatedAlign(
                  alignment: effectiveAlign,
                  duration:
                      _dragging
                          ? const Duration(milliseconds: 80)
                          : const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  child: Container(
                    width: knobWidth,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.blue.withOpacity(0.12),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color:
                            isMusic
                                ? const Color(0xFF1976D2).withOpacity(0.35)
                                : const Color(0xFF64B5F6).withOpacity(0.45),
                        width: 1.2,
                      ),
                    ),
                    child: Center(
                      child: Icon(
                        isMusic ? Icons.music_note_rounded : Icons.spa_rounded,
                        color:
                            isMusic
                                ? const Color(0xFF1976D2)
                                : const Color(0xFF64B5F6),
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Pomodoro Timer Widget
class PomodoroTimer extends StatefulWidget {
  @override
  State<PomodoroTimer> createState() => _PomodoroTimerState();
}

class _PomodoroTimerState extends State<PomodoroTimer>
    with SingleTickerProviderStateMixin {
  int _focusMinutes = 25;
  int _shortBreakMinutes = 5;
  int _longBreakMinutes = 15;

  late int _totalSeconds;
  late int _secondsLeft;
  late AnimationController _controller;
  bool _isRunning = false;
  String _mode = 'Focus';
  int _completedPomodoros = 0;

  String? _focusTask;

  // alarm
  final AudioPlayer _alarmPlayer = AudioPlayer();
  final String _alarmAsset = 'audio/alarm.mp3';

  Future<void> _playAlarm() async {
    try {
      await _alarmPlayer.stop();
      await _alarmPlayer.play(AssetSource(_alarmAsset));
    } catch (e) {}
  }

  void _showTaskDialog() async {
    String? task = _focusTask;
    TextEditingController controller = TextEditingController(text: task);
    await showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          backgroundColor: const Color(0xFFF7F8FA),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final maxHeight = MediaQuery.of(context).size.height * 0.7;
              return ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 28,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Focus Task',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF1976D2),
                          ),
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          controller: controller,
                          autofocus: true,
                          maxLength: 60,
                          decoration: InputDecoration(
                            labelText: 'What do you want to accomplish?',
                            labelStyle: GoogleFonts.poppins(
                              color: Colors.blueGrey[600],
                            ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: const BorderSide(
                                color: Color(0xFF64B5F6),
                                width: 1.2,
                              ),
                            ),
                          ),
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            color: Colors.blueGrey[900],
                          ),
                        ),
                        const SizedBox(height: 18),
                        if (_focusTask != null && _focusTask!.isNotEmpty) ...[
                          TextButton(
                            onPressed: () {
                              setState(() => _focusTask = null);
                              Navigator.of(context).pop();
                            },
                            child: Text(
                              'Clear',
                              style: GoogleFonts.poppins(
                                color: Colors.red[400],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                        ],
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text(
                                'Cancel',
                                style: GoogleFonts.poppins(
                                  color: Colors.blueGrey[500],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF64B5F6),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 24,
                                  vertical: 12,
                                ),
                              ),
                              onPressed: () {
                                setState(
                                  () => _focusTask = controller.text.trim(),
                                );
                                Navigator.of(context).pop();
                              },
                              child: Text(
                                'Save',
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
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
            },
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _setTimer(_focusMinutes * 60);
    _controller = AnimationController(
      vsync: this,
      duration: Duration(seconds: _totalSeconds),
    );
    _controller.addListener(_onTick);
  }

  void _setTimer(int seconds) {
    _totalSeconds = seconds;
    _secondsLeft = seconds;
  }

  void _onTick() {
    final seconds = (_totalSeconds * (1 - _controller.value)).ceil();
    if (seconds != _secondsLeft) {
      setState(() {
        _secondsLeft = seconds;
      });
    }
    if (_controller.isCompleted) {
      setState(() {
        _isRunning = false;
        if (_mode == 'Focus') {
          _completedPomodoros = (_completedPomodoros + 1) % 4;
        }
      });
      _playAlarm();
    }
  }

  void _start() {
    setState(() => _isRunning = true);
    _controller.forward(from: 1 - _secondsLeft / _totalSeconds);
  }

  void _pause() {
    setState(() => _isRunning = false);
    _controller.stop();
  }

  void _setMode(String mode) {
    setState(() {
      _mode = mode;
      if (mode == 'Focus') {
        _setTimer(_focusMinutes * 60);
      } else if (mode == 'Short Break') {
        _setTimer(_shortBreakMinutes * 60);
      } else {
        _setTimer(_longBreakMinutes * 60);
      }
      _controller.duration = Duration(seconds: _totalSeconds);
      _controller.reset();
      _isRunning = false;
    });
  }

  void _showCustomTimerDialog() async {
    int focus = _focusMinutes;
    int shortBreak = _shortBreakMinutes;
    int longBreak = _longBreakMinutes;
    bool focusValid = true;
    bool shortBreakValid = true;
    bool longBreakValid = true;
    void updateValidity() {
      focusValid = focus >= 1 && focus <= 60;
      shortBreakValid = shortBreak >= 1 && shortBreak <= 60;
      longBreakValid = longBreak >= 1 && longBreak <= 60;
    }

    updateValidity();
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            void onFocusChanged(int v) {
              focus = v;
              setDialogState(() {
                focusValid = focus >= 1 && focus <= 60;
              });
            }

            void onShortBreakChanged(int v) {
              shortBreak = v;
              setDialogState(() {
                shortBreakValid = shortBreak >= 1 && shortBreak <= 60;
              });
            }

            void onLongBreakChanged(int v) {
              longBreak = v;
              setDialogState(() {
                longBreakValid = longBreak >= 1 && longBreak <= 60;
              });
            }

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              backgroundColor: const Color(0xFFF7F8FA),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 28,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Customize Pomodoro Timer',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1976D2),
                      ),
                    ),
                    const SizedBox(height: 18),
                    _CustomTimerField(
                      label: 'Focus (minutes)',
                      initialValue: focus,
                      onChanged: onFocusChanged,
                      showError: !focusValid,
                    ),
                    const SizedBox(height: 14),
                    _CustomTimerField(
                      label: 'Short Break (minutes)',
                      initialValue: shortBreak,
                      onChanged: onShortBreakChanged,
                      showError: !shortBreakValid,
                    ),
                    const SizedBox(height: 14),
                    _CustomTimerField(
                      label: 'Long Break (minutes)',
                      initialValue: longBreak,
                      onChanged: onLongBreakChanged,
                      showError: !longBreakValid,
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            'Cancel',
                            style: GoogleFonts.poppins(
                              color: Colors.blueGrey[500],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF64B5F6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                          ),
                          onPressed:
                              (focusValid && shortBreakValid && longBreakValid)
                                  ? () {
                                    focus = focus.clamp(1, 60);
                                    shortBreak = shortBreak.clamp(1, 60);
                                    longBreak = longBreak.clamp(1, 60);
                                    setState(() {
                                      _focusMinutes = focus;
                                      _shortBreakMinutes = shortBreak;
                                      _longBreakMinutes = longBreak;
                                      _setMode(_mode);
                                    });
                                    Navigator.of(context).pop();
                                  }
                                  : null,
                          child: Text(
                            'Save',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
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
      },
    );
  }

  @override
  void dispose() {
    _controller.removeListener(_onTick);
    _controller.dispose();
    _alarmPlayer.dispose();
    super.dispose();
  }

  String get _formattedTime {
    final minutes = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final double ringSize = 220;
    final Color ringColor =
        _mode == 'Focus'
            ? const Color(0xFF64B5F6)
            : _mode == 'Short Break'
            ? Colors.green[400]!
            : Colors.deepOrange[300]!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 8),
        // Focus Task
        if (_mode == 'Focus') ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.task_alt, color: Color(0xFF1976D2), size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: _showTaskDialog,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Color(0xFF64B5F6), width: 1),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _focusTask == null || _focusTask!.isEmpty
                                ? 'Add a focus task...'
                                : _focusTask!,
                            style: GoogleFonts.poppins(
                              color:
                                  _focusTask == null || _focusTask!.isEmpty
                                      ? Colors.blueGrey[400]
                                      : Color(0xFF1976D2),
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Icon(Icons.edit, color: Colors.blueGrey[300], size: 18),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
        ],

        // Circular timer with image
        Stack(
          alignment: Alignment.center,
          children: [
            // Ring
            SizedBox(
              width: ringSize,
              height: ringSize,
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1 - _controller.value),
                duration: const Duration(milliseconds: 300),
                builder: (context, value, child) {
                  return CircularProgressIndicator(
                    value: value,
                    strokeWidth: 16,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(ringColor),
                  );
                },
              ),
            ),
            // Image inside the ring
            SizedBox(
              width: ringSize - 48,
              height: ringSize - 48,
              child: Image.asset('lib/images/working.png', fit: BoxFit.contain),
            ),
          ],
        ),
        const SizedBox(height: 24),
        // Large digital timer
        Text(
          _formattedTime,
          style: GoogleFonts.poppins(
            fontSize: 54,
            fontWeight: FontWeight.w600,
            color: Colors.blueGrey[900],
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 24),
        // Gradient Start/Pause button
        SizedBox(
          width: 160,
          height: 48,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: _isRunning ? _pause : _start,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
              child: Text(
                _isRunning ? 'Pause' : 'Start',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        // Settings link
        GestureDetector(
          onTap: _showCustomTimerDialog,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.settings, color: Colors.blue[400], size: 22),
              const SizedBox(width: 6),
              Text(
                'Settings',
                style: GoogleFonts.poppins(
                  color: Colors.blue[400],
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  decoration: TextDecoration.underline,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Mode switcher
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 10,
          children: [
            ChoiceChip(
              label: const Text('Focus'),
              selected: _mode == 'Focus',
              onSelected: (_) => _setMode('Focus'),
              selectedColor: const Color(0xFF64B5F6),
              labelStyle: GoogleFonts.poppins(
                color: _mode == 'Focus' ? Colors.white : Colors.blueGrey[700],
                fontWeight: FontWeight.w500,
              ),
              backgroundColor: Colors.grey[200],
            ),
            ChoiceChip(
              label: const Text('Short Break'),
              selected: _mode == 'Short Break',
              onSelected: (_) => _setMode('Short Break'),
              selectedColor: Colors.green[400],
              labelStyle: GoogleFonts.poppins(
                color:
                    _mode == 'Short Break'
                        ? Colors.white
                        : Colors.blueGrey[700],
                fontWeight: FontWeight.w500,
              ),
              backgroundColor: Colors.grey[200],
            ),
            ChoiceChip(
              label: const Text('Long Break'),
              selected: _mode == 'Long Break',
              onSelected: (_) => _setMode('Long Break'),
              selectedColor: Colors.deepOrange[300],
              labelStyle: GoogleFonts.poppins(
                color:
                    _mode == 'Long Break' ? Colors.white : Colors.blueGrey[700],
                fontWeight: FontWeight.w500,
              ),
              backgroundColor: Colors.grey[200],
            ),
          ],
        ),
        const SizedBox(height: 18),
        // Pomodoro info
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                'What is Pomodoro timer?',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 16.5,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1976D2),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'A Pomodoro timer is a time management tool based on the Pomodoro Technique, which breaks down work into focused 25-minute intervals, separated by short breaks. These intervals are called "pomodoros," named after the Italian word for tomato, referencing the tomato-shaped kitchen timer used by the technique\'s creator, Francesco Cirillo.',
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 14.5,
                  color: Colors.blueGrey[800],
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 16),
              // Pomodoro instructions
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'How to use the Pomodoro Timer:',
                  style: GoogleFonts.poppins(
                    fontSize: 15.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PomodoroStep(
                    number: 1,
                    text:
                        'Choose a task: Select a specific task you want to focus on.',
                  ),
                  _PomodoroStep(
                    number: 2,
                    text: 'Set the timer: Start a 25-minute timer.',
                  ),
                  _PomodoroStep(
                    number: 3,
                    text:
                        'Work with focus: Work on the chosen task without any distractions or interruptions until the timer rings.',
                  ),
                  _PomodoroStep(
                    number: 4,
                    text:
                        'Take a short break: When the timer goes off, take a 5-minute break to rest and recharge.',
                  ),
                  _PomodoroStep(
                    number: 5,
                    text:
                        'Repeat the cycle: Repeat steps 2-4 three more times.',
                  ),
                  _PomodoroStep(
                    number: 6,
                    text:
                        'Take a longer break: After completing four Pomodoros, take a longer break of 15-30 minutes.',
                  ),
                  _PomodoroStep(
                    number: 7,
                    text:
                        'Repeat as needed: Continue this cycle to complete your tasks for the day.',
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Custom timer field widget
class _CustomTimerField extends StatefulWidget {
  final String label;
  final int initialValue;
  final ValueChanged<int> onChanged;
  final bool showError;
  const _CustomTimerField({
    required this.label,
    required this.initialValue,
    required this.onChanged,
    this.showError = false,
  });

  @override
  State<_CustomTimerField> createState() => _CustomTimerFieldState();
}

class _CustomTimerFieldState extends State<_CustomTimerField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toString());
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          keyboardType: TextInputType.number,
          style: GoogleFonts.poppins(fontSize: 16, color: Colors.blueGrey[900]),
          decoration: InputDecoration(
            labelText: widget.label,
            labelStyle: GoogleFonts.poppins(color: Colors.blueGrey[600]),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFF64B5F6),
                width: 1.2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Color(0xFF64B5F6),
                width: 1.2,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(color: Color(0xFF1976D2), width: 2),
            ),
          ),
          onChanged: (val) {
            final v = int.tryParse(val) ?? 0;
            widget.onChanged(v);
          },
        ),
        if (widget.showError)
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              'Please enter a value between 1 and 60.',
              style: GoogleFonts.poppins(
                color: Colors.blueGrey[500],
                fontSize: 13,
              ),
            ),
          ),
      ],
    );
  }
}

class _PomodoroStep extends StatelessWidget {
  final int number;
  final String text;
  const _PomodoroStep({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: const Color(0xFF64B5F6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                number.toString(),
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                color: Colors.blueGrey[800],
                fontSize: 14.2,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StretchStep extends StatelessWidget {
  final String text;
  const _StretchStep(this.text, {Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(fontSize: 16, color: Color(0xFF1976D2)),
          ),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.poppins(
                fontSize: 15,
                color: Color(0xFF22215B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RelaxationFullScreenPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            HugeIcons.strokeRoundedArrowLeft02,
            color: Color(0xFF1976D2),
            size: 30,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Relaxation',
          style: GoogleFonts.poppins(
            color: const Color(0xFF22215B),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEAF6FB), Color(0xFFD6EFFF)], // lighter blue/teal
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [const SizedBox(height: 8), CalmingAudioPlayer()],
            ),
          ),
        ),
      ),
    );
  }
}

class FocusBoostFullScreenPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            HugeIcons.strokeRoundedArrowLeft02,
            color: Color(0xFF1976D2),
            size: 30,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Focus Boost',
          style: GoogleFonts.poppins(
            color: const Color(0xFF22215B),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFE3F0FF), Color(0xFFB2DFDB)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: PomodoroTimer(),
          ),
        ),
      ),
    );
  }
}
