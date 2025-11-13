import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hugeicons/hugeicons.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({Key? key}) : super(key: key);

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

enum _ResetStage { email, question, ready }

class _ForgotPasswordPageState extends State<ForgotPasswordPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _answerController = TextEditingController();
  bool _isLoading = false;
  bool _codeSent = false;
  bool _emailError = false;
  bool _emojiError = false;
  bool _invalidEmail = false;
  bool _answerError = false;
  bool _answerEmojiError = false;
  bool _answerIncorrect = false;
  bool _hasInternet = true;
  late final Connectivity _connectivity;
  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;

  _ResetStage _stage = _ResetStage.email;
  String? _securityQuestion;
  String? _securityAnswerHash;

  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateInternetStatus,
    );
    _checkInternet();
    _slideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 380),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(1, 0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _slideController, curve: Curves.easeOutCubic),
    );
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

  bool _containsEmoji(String input) {
    final emojiRegex = RegExp(
      r'[\u{1F600}-\u{1F64F}\u{1F300}-\u{1F5FF}\u{1F680}-\u{1F6FF}\u{2600}-\u{26FF}\u{2700}-\u{27BF}]',
      unicode: true,
    );
    return emojiRegex.hasMatch(input);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _answerController.dispose();
    _slideController.dispose();
    _connectivitySubscription.cancel();
    super.dispose();
  }

  Future<void> _fetchSecurityQuestion() async {
    setState(() {
      _emailError = _emailController.text.trim().isEmpty;
      _emojiError = _containsEmoji(_emailController.text.trim());
      _invalidEmail = false;
    });
    if (_emailError || _emojiError) return;
    setState(() => _isLoading = true);
    try {
      final query =
          await FirebaseFirestore.instance
              .collection('users')
              .where('email', isEqualTo: _emailController.text.trim())
              .limit(1)
              .get();
      if (query.docs.isEmpty) {
        setState(() {
          _invalidEmail = true;
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No account found for this email.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      final data = query.docs.first.data();
      _securityQuestion = data['securityQuestion'] as String?;
      _securityAnswerHash = data['securityAnswerHash'] as String?;
      if (_securityQuestion == null || _securityAnswerHash == null) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Security question not set for this account.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      setState(() {
        _stage = _ResetStage.question;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _verifyAnswer() {
    setState(() {
      _answerError = _answerController.text.trim().isEmpty;
      _answerEmojiError = _containsEmoji(_answerController.text.trim());
      _answerIncorrect = false;
    });
    if (_answerError || _answerEmojiError) return;
    final normalized = _answerController.text.trim().toLowerCase();
    final hash = sha256.convert(utf8.encode(normalized)).toString();
    if (hash == _securityAnswerHash) {
      setState(() {
        _stage = _ResetStage.ready;
      });
      _slideController.forward();
    } else {
      setState(() => _answerIncorrect = true);
    }
  }

  void _sendResetLink() async {
    setState(() => _isLoading = true);
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: _emailController.text.trim(),
        actionCodeSettings: ActionCodeSettings(
          url: 'https://tranquil.page.link/reset',
          handleCodeInApp: true,
          iOSBundleId: 'com.example.tranquil',
          androidPackageName: 'com.example.tranquil',
          androidInstallApp: true,
          androidMinimumVersion: '21',
        ),
      );
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _codeSent = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Password reset link sent to your email.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.blue,
        ),
      );
    } on FirebaseAuthException catch (e) {
      setState(() => _isLoading = false);
      String errorMsg = 'Error sending reset email.';
      if (e.code == 'network-request-failed') {
        errorMsg = 'No internet connection, please try again.';
      } else if (e.code == 'user-not-found') {
        errorMsg = 'User not found.';
      } else if (e.message != null) {
        errorMsg = e.message!;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMsg, style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Color(0xFFF7F8FA),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: Color(0xFFF7F8FA),
            leading: IconButton(
              icon: Icon(
                HugeIcons.strokeRoundedArrowLeft02,
                color: Color(0xFF1976D2),
                size: responsive.getIconSize(30),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Forgot Password',
              style: GoogleFonts.poppins(
                color: Color(0xFF22215B),
                fontWeight: FontWeight.bold,
                fontSize: responsive.getFontSize(18),
              ),
            ),
            centerTitle: true,
          ),
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(responsive.getPadding(24)),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(height: responsive.getSpacing(30)),
                    HugeIcon(
                      icon: HugeIcons.strokeRoundedForgotPassword,
                      size: responsive.getIconSize(64),
                      color: const Color(0xFF1976D2),
                    ),
                    SizedBox(height: responsive.getSpacing(20)),
                    Text(
                      'Reset your password',
                      style: GoogleFonts.poppins(
                        fontSize: responsive.getFontSize(22),
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF22215B),
                      ),
                    ),
                    SizedBox(height: responsive.getSpacing(10)),
                    Text(
                      'Enter your email to verify the question and reset your password.',
                      style: GoogleFonts.poppins(
                        fontSize: responsive.getFontSize(15),
                        color: Colors.grey[700],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(height: responsive.getSpacing(30)),
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 350),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      child: _buildStageContent(),
                    ),
                    SizedBox(height: responsive.getSpacing(30)),
                    if (_isLoading)
                      Column(
                        children: [
                          const CircularProgressIndicator(color: Colors.blue),
                          SizedBox(height: responsive.getSpacing(16)),
                          Text(
                            _stage == _ResetStage.ready
                                ? 'Sending reset link...'
                                : 'Loading...',
                            style: GoogleFonts.poppins(
                              color: Colors.blue,
                              fontSize: responsive.getFontSize(16),
                            ),
                          ),
                        ],
                      ),
                    if (!_isLoading) _buildActionArea(),
                  ],
                ),
              ),
            ),
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }

  Widget _buildStageContent() {
    final responsive = context.responsive;
    switch (_stage) {
      case _ResetStage.email:
        return Column(
          key: const ValueKey('email-stage'),
          children: [
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              style: GoogleFonts.poppins(fontSize: responsive.getFontSize(14)),
              decoration: InputDecoration(
                fillColor: Colors.white,
                filled: true,
                hintText: 'Email',
                hintStyle: GoogleFonts.poppins(
                  color: Colors.grey[400],
                  fontSize: responsive.getFontSize(14),
                ),
                contentPadding: EdgeInsets.symmetric(
                  vertical: responsive.getPadding(18),
                  horizontal: responsive.getPadding(16),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    responsive.getBorderRadius(30),
                  ),
                  borderSide: BorderSide(
                    color:
                        (_emailError || _invalidEmail || _emojiError)
                            ? Colors.red
                            : Colors.grey[300]!,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    responsive.getBorderRadius(30),
                  ),
                  borderSide: BorderSide(
                    color:
                        (_emailError || _invalidEmail || _emojiError)
                            ? Colors.red
                            : Colors.grey[300]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    responsive.getBorderRadius(30),
                  ),
                  borderSide: BorderSide(
                    color:
                        (_emailError || _invalidEmail || _emojiError)
                            ? Colors.red
                            : Colors.blue,
                  ),
                ),
              ),
            ),
            if (_emailError) _inlineMessage('Email is required'),
            if (_emojiError)
              _inlineMessage('No emojis or special characters allowed'),
            if (_invalidEmail) _inlineMessage('Your email is invalid'),
          ],
        );
      case _ResetStage.question:
        return Column(
          key: const ValueKey('question-stage'),
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              'Security Question',
              style: GoogleFonts.poppins(
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.w600,
                color: const Color(0xFF22215B),
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(responsive.getPadding(16)),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  responsive.getBorderRadius(16),
                ),
                border: Border.all(color: Colors.blue.shade100),
              ),
              child: Text(
                _securityQuestion ?? '—',
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(14.5),
                  color: Colors.grey[800],
                ),
              ),
            ),
            SizedBox(height: responsive.getSpacing(16)),
            TextField(
              controller: _answerController,
              style: GoogleFonts.poppins(fontSize: responsive.getFontSize(14)),
              decoration: InputDecoration(
                fillColor: Colors.white,
                filled: true,
                hintText: 'Your Answer',
                hintStyle: GoogleFonts.poppins(
                  color: Colors.grey[400],
                  fontSize: responsive.getFontSize(14),
                ),
                contentPadding: EdgeInsets.symmetric(
                  vertical: responsive.getPadding(18),
                  horizontal: responsive.getPadding(16),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    responsive.getBorderRadius(30),
                  ),
                  borderSide: BorderSide(
                    color:
                        _answerError || _answerIncorrect
                            ? Colors.red
                            : Colors.grey[300]!,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    responsive.getBorderRadius(30),
                  ),
                  borderSide: BorderSide(
                    color:
                        _answerError || _answerIncorrect
                            ? Colors.red
                            : Colors.grey[300]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    responsive.getBorderRadius(30),
                  ),
                  borderSide: BorderSide(
                    color:
                        _answerError || _answerIncorrect
                            ? Colors.red
                            : Colors.blue,
                  ),
                ),
              ),
              onSubmitted: (_) => _verifyAnswer(),
            ),
            if (_answerError) _inlineMessage('Answer is required'),
            if (_answerEmojiError)
              _inlineMessage('No emojis or special characters allowed'),
            if (_answerIncorrect)
              _inlineMessage('Incorrect answer. Try again.'),
            SizedBox(height: responsive.getSpacing(8)),
            Text(
              'Answer must match what you set during registration.',
              style: GoogleFonts.poppins(
                fontSize: responsive.getFontSize(12),
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
      case _ResetStage.ready:
        return Column(
          key: const ValueKey('ready-stage'),
          children: [
            Text(
              'Verified!',
              style: GoogleFonts.poppins(
                fontSize: responsive.getFontSize(20),
                fontWeight: FontWeight.bold,
                color: Colors.green.shade600,
              ),
            ),
            SizedBox(height: responsive.getSpacing(12)),
            Text(
              'You can now request a password reset link.',
              style: GoogleFonts.poppins(
                fontSize: responsive.getFontSize(14),
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        );
    }
  }

  Widget _inlineMessage(String text) {
    final responsive = context.responsive;
    return Padding(
      padding: EdgeInsets.only(
        left: responsive.getPadding(8.0),
        top: responsive.getSpacing(6.0),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: GoogleFonts.poppins(
            color: Colors.red,
            fontSize: responsive.getFontSize(12),
          ),
        ),
      ),
    );
  }

  Widget _buildActionArea() {
    if (_stage == _ResetStage.email) {
      return _primaryButton(label: 'Continue', onTap: _fetchSecurityQuestion);
    } else if (_stage == _ResetStage.question) {
      return _primaryButton(label: 'Verify Answer', onTap: _verifyAnswer);
    } else {
      return SlideTransition(
        position: _slideAnimation,
        child: _primaryButton(
          label: _codeSent ? 'Check your email' : 'Send Reset Link',
          onTap: _codeSent ? null : _sendResetLink,
          gradient: !_codeSent,
          disabled: _codeSent,
        ),
      );
    }
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback? onTap,
    bool gradient = true,
    bool disabled = false,
  }) {
    final responsive = context.responsive;
    return GestureDetector(
      onTap: disabled ? null : onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: responsive.getSpacing(18)),
        decoration: BoxDecoration(
          gradient:
              (!gradient || disabled)
                  ? null
                  : const LinearGradient(
                    colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
          color:
              (!gradient || disabled)
                  ? (disabled ? Colors.grey : const Color(0xFF1976D2))
                  : null,
          borderRadius: BorderRadius.circular(responsive.getBorderRadius(25)),
          boxShadow: [
            BoxShadow(
              color: (disabled ? Colors.grey : const Color(0xFF1976D2))
                  .withOpacity(0.3),
              blurRadius: responsive.getElevation(8),
              offset: Offset(0, responsive.getSpacing(4)),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: responsive.getFontSize(16),
            ),
          ),
        ),
      ),
    );
  }
}
