import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tranquil/pages/profile_page.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _darkMode = false;
  bool _manageAccountExpanded = false;
  bool _hasInternet = true;
  late final Connectivity _connectivity;
  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateInternetStatus,
    );
    _checkInternet();
  }

  Future<void> _checkInternet() async {
    final results = await _connectivity.checkConnectivity();
    _updateInternetStatus(results);
  }

  void _updateInternetStatus(List<ConnectivityResult> results) {
    final hasInternet = results.any((r) => r != ConnectivityResult.none);
    if (mounted) {
      setState(() {
        _hasInternet = hasInternet;
      });
    }
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  void _editAccount() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (context) => const ProfilePage()));
  }

  void _deleteAccount() async {
    final responsive = context.responsive;
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                responsive.getBorderRadius(20),
              ),
            ),
            backgroundColor: const Color(0xFFF7F8FA),
            title: Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: Colors.red,
                  size: responsive.getIconSize(28),
                ),
                SizedBox(width: responsive.getSpacing(8)),
                Text(
                  'Delete Account',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF22215B),
                    fontSize: responsive.getFontSize(18),
                  ),
                ),
              ],
            ),
            content: Text(
              'Are you sure you want to delete your account? This action cannot be undone.',
              style: GoogleFonts.poppins(
                color: const Color(0xFF22215B),
                fontSize: responsive.getFontSize(14),
              ),
            ),
            actionsPadding: EdgeInsets.symmetric(
              horizontal: responsive.getPadding(12),
              vertical: responsive.getSpacing(8),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.blueGrey[700],
                  textStyle: GoogleFonts.poppins(
                    fontSize: responsive.getFontSize(14),
                  ),
                ),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      responsive.getBorderRadius(12),
                    ),
                  ),
                  textStyle: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: responsive.getFontSize(14),
                  ),
                ),
                child: const Text('Delete'),
              ),
            ],
          ),
    );
    if (confirm == true) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => Center(
              child: CircularProgressIndicator(color: Color(0xFF1976D2)),
            ),
      );
      try {
        final user = FirebaseAuth.instance.currentUser;
        if (user != null) {
          final userDoc =
              await FirebaseFirestore.instance
                  .collection('users')
                  .where('email', isEqualTo: user.email)
                  .limit(1)
                  .get();
          if (userDoc.docs.isNotEmpty) {
            await userDoc.docs.first.reference.delete();
          }

          await user.delete();
        }

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', false);

        if (mounted) {
          Navigator.of(context).pop();
          Navigator.of(
            context,
          ).pushNamedAndRemoveUntil('/login', (route) => false);
        }
      } on FirebaseAuthException catch (e) {
        Navigator.of(context).pop();
        String errorMsg = 'Failed to delete account.';
        if (e.code == 'requires-recent-login') {
          errorMsg = 'Please re-login and try again to delete your account.';
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMsg, style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(
              'Settings',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF22215B),
                fontSize: responsive.getFontSize(18),
              ),
            ),
            backgroundColor: _darkMode ? Colors.grey[900] : Colors.white,
            iconTheme: IconThemeData(
              color: _darkMode ? Colors.white : const Color(0xFF1976D2),
            ),
            elevation: 0,
          ),
          backgroundColor:
              _darkMode ? Colors.grey[900] : const Color(0xFFF7F8FA),
          body: ListView(
            padding: EdgeInsets.all(responsive.getPadding(24)),
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  HugeIcons.strokeRoundedNotification01,
                  color: Color(0xFF1976D2),
                  size: responsive.getIconSize(24),
                ),
                title: Text(
                  'Notifications',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w600,
                    color: _darkMode ? Colors.white : const Color(0xFF22215B),
                    fontSize: responsive.getFontSize(16),
                  ),
                ),
                trailing: Switch(
                  value: _notificationsEnabled,
                  onChanged: (val) {
                    setState(() => _notificationsEnabled = val);
                  },
                  activeColor: const Color(0xFF1976D2),
                ),
              ),
              Divider(height: responsive.getSpacing(32)),
              // Manage Account
              GestureDetector(
                onTap: () {
                  setState(() {
                    _manageAccountExpanded = !_manageAccountExpanded;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  curve: Curves.easeOut,
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.getPadding(18),
                    vertical: responsive.getSpacing(18),
                  ),
                  decoration: BoxDecoration(
                    color: _darkMode ? Colors.grey[850] : Colors.white,
                    borderRadius: BorderRadius.circular(
                      responsive.getBorderRadius(16),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: responsive.getElevation(8),
                        offset: Offset(0, responsive.getSpacing(2)),
                      ),
                    ],
                    border: Border.all(
                      color: const Color(0xFF1976D2).withOpacity(0.13),
                      width: 1.2,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        HugeIcons.strokeRoundedListSetting,
                        color: const Color(0xFF1976D2),
                        size: responsive.getIconSize(24),
                      ),
                      SizedBox(width: responsive.getSpacing(14)),
                      Expanded(
                        child: Text(
                          'Manage Account',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: responsive.getFontSize(16),
                            color:
                                _darkMode
                                    ? Colors.white
                                    : const Color(0xFF22215B),
                          ),
                        ),
                      ),
                      Icon(
                        _manageAccountExpanded
                            ? Icons.expand_less
                            : Icons.expand_more,
                        color: Colors.grey,
                        size: responsive.getIconSize(24),
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedCrossFade(
                firstChild: const SizedBox.shrink(),
                secondChild: Column(
                  children: [
                    SizedBox(height: responsive.getSpacing(10)),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        HugeIcons.strokeRoundedUserEdit01,
                        color: Color(0xFF1976D2),
                        size: responsive.getIconSize(24),
                      ),
                      title: Text(
                        'Edit Account',
                        style: GoogleFonts.poppins(
                          fontSize: responsive.getFontSize(15),
                        ),
                      ),
                      onTap: _editAccount,
                    ),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        HugeIcons.strokeRoundedDelete02,
                        color: Colors.red,
                        size: responsive.getIconSize(24),
                      ),
                      title: Text(
                        'Delete Account',
                        style: GoogleFonts.poppins(
                          color: Colors.red,
                          fontSize: responsive.getFontSize(15),
                        ),
                      ),
                      onTap: _deleteAccount,
                    ),
                  ],
                ),
                crossFadeState:
                    _manageAccountExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                duration: const Duration(milliseconds: 200),
              ),
              // About button
              const Divider(height: 32),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(
                  HugeIcons.strokeRoundedInformationCircle,
                  color: Color(0xFF1976D2),
                ),
                title: Text('About', style: GoogleFonts.poppins()),
                onTap: () {
                  showDialog(
                    context: context,
                    builder:
                        (context) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          backgroundColor: const Color(0xFFF7F8FA),
                          title: Row(
                            children: [
                              Icon(
                                HugeIcons.strokeRoundedInformationCircle,
                                color: Color(0xFF1976D2),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'About',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF22215B),
                                ),
                              ),
                            ],
                          ),
                          content: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Stress Reliever App',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: const Color(0xFF1976D2),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                'Your pocket companion for mental wellness',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  color: Colors.blueGrey,
                                ),
                              ),
                              const SizedBox(height: 14),
                              Divider(color: Colors.blueGrey[100]),
                              const SizedBox(height: 14),
                              Text(
                                'Stress Reliever is designed to help you manage stress, boost your mood, and build healthy habits. Enjoy features like guided meditation, activity reminders, mood tracking, and wellness resources—all in a simple, beautiful interface. Whether you need a moment of calm, a motivational quote, or a way to track your progress, Stress Reliever is here for you every step of the way.',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 15,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 18),
                              Center(
                                child: Text(
                                  'Take a deep breath. You got this! 💙',
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF1976D2),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              style: TextButton.styleFrom(
                                foregroundColor: const Color(0xFF1976D2),
                                textStyle: GoogleFonts.poppins(),
                              ),
                              child: const Text('OK'),
                            ),
                          ],
                        ),
                  );
                },
              ),
            ],
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }
}
