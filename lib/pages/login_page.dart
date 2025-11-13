import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tranquil/components/my_button.dart';
import 'package:tranquil/components/my_textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tranquil/pages/forgotpassword_page.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:lottie/lottie.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class LoginPage extends StatefulWidget {
  LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final studentnumberController = TextEditingController();
  final passwordController = TextEditingController();

  bool _obscurePassword = true;

  bool _isForgotPressed = false;
  bool _isRegisterPressed = false;

  bool _isRegisterLoading = false;
  bool _isSigningIn = false;

  bool _studentNumberError = false;
  bool _passwordError = false;
  bool _studentNumberInvalid = false;
  bool _passwordInvalid = false;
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

  @override
  void dispose() {
    studentnumberController.dispose();
    passwordController.dispose();
    _connectivitySubscription.cancel();
    super.dispose();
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

  Future<void> signUserIn() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    final hasInternet = connectivityResult != ConnectivityResult.none;
    if (!hasInternet) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No internet connection, please try again later.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    setState(() {
      _isSigningIn = true;
      _studentNumberError = studentnumberController.text.isEmpty;
      _passwordError = passwordController.text.isEmpty;
      _studentNumberInvalid = false;
      _passwordInvalid = false;
    });

    if (_studentNumberError || _passwordError) {
      setState(() => _isSigningIn = false);
      return;
    }

    if (_containsInvalidChars(studentnumberController.text)) {
      setState(() {
        _studentNumberInvalid = true;
        _isSigningIn = false;
      });
      return;
    }
    if (_containsInvalidChars(passwordController.text)) {
      setState(() {
        _passwordInvalid = true;
        _isSigningIn = false;
      });
      return;
    }

    try {
      final String docId = studentnumberController.text.trim();

      final userDoc = await _firestore
          .collection('users')
          .doc(docId)
          .get(const GetOptions(source: Source.server));

      if (!userDoc.exists) {
        throw 'Student number not founzd';
      }

      final userData = userDoc.data()!;

      if (userData['isApproved'] != true) {
        throw 'Your account is pending approval. Please wait for admin confirmation.';
      }

      try {
        final UserCredential userCredential = await _auth
            .signInWithEmailAndPassword(
              email: userData['email'],
              password: passwordController.text,
            );

        await setUserOnline(docId);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        await prefs.setString('studentNumber', docId);

        if (mounted && userCredential.user != null) {
          Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
        }
      } on FirebaseAuthException catch (e) {
        switch (e.code) {
          case 'network-request-failed':
            throw 'No internet connection, please try again later.';
          case 'slow-internet-speed':
            throw 'Authentication error';
          default:
            throw 'Incorrect Student Number or Password. Please try again!';
        }
      }
    } catch (e) {
      if (mounted) {
        if (e is FirebaseException && e.code == 'unavailable') {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'No internet connection, please try again later.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString(), style: GoogleFonts.poppins()),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isSigningIn = false);
      }
    }
  }

  Future<void> setUserOnline(String studentNumber) async {
    try {
      await _firestore.collection('users').doc(studentNumber).update({
        'isOnline': true,
        'lastActive': FieldValue.serverTimestamp(),
      });
    } catch (e) {}
  }

  Future<void> setUserOffline(String studentNumber) async {
    try {
      await _firestore.collection('users').doc(studentNumber).update({
        'isOnline': false,
        'lastActive': FieldValue.serverTimestamp(),
      });
    } catch (e) {}
  }

  bool _containsInvalidChars(String input) {
    final validRegExp = RegExp(r'^[a-zA-Z0-9_]+$');
    return !validRegExp.hasMatch(input);
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    if (routeArgs is Map && routeArgs['verified'] == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Your email has been verified. Please wait for admin approval.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pushReplacementNamed('/login');
      });
    }
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF7F8FA),
          body: SafeArea(
            child: SingleChildScrollView(
              child: Container(
                height:
                    MediaQuery.of(context).size.height -
                    MediaQuery.of(context).padding.top,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(height: responsive.getSpacing(10)),

                      //logo
                      Image.asset(
                        'lib/images/logo.png',
                        height: responsive.scaleWidth(120),
                        width: responsive.scaleWidth(120),
                      ),

                      SizedBox(height: responsive.getSpacing(25)),

                      //text 1
                      Text(
                        'Login here',
                        style: GoogleFonts.poppins(
                          color: Color(0xFF22215B),
                          fontSize: responsive.getFontSize(20),
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: responsive.getSpacing(30)),

                      //student number textfield
                      MyTextfield(
                        controller: studentnumberController,
                        hintText: 'Student Number',
                        obscureText: false,
                        hasError: _studentNumberError || _studentNumberInvalid,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(8),
                        ],
                      ),
                      if (_studentNumberError)
                        Padding(
                          padding: EdgeInsets.only(
                            left: responsive.getPadding(16),
                            top: responsive.getSpacing(4),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Student Number is required',
                              style: GoogleFonts.poppins(
                                color: Colors.red,
                                fontSize: responsive.getFontSize(12),
                              ),
                            ),
                          ),
                        ),
                      if (_studentNumberInvalid)
                        Padding(
                          padding: EdgeInsets.only(
                            left: responsive.getPadding(16),
                            top: responsive.getSpacing(4),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'No emojis or special characters allowed',
                              style: GoogleFonts.poppins(
                                color: Colors.red,
                                fontSize: responsive.getFontSize(12),
                              ),
                            ),
                          ),
                        ),

                      SizedBox(height: responsive.getSpacing(15)),

                      //password textfield
                      MyTextfield(
                        controller: passwordController,
                        hintText: 'Password',
                        obscureText: _obscurePassword,
                        hasError: _passwordError || _passwordInvalid,
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? HugeIcons.strokeRoundedViewOffSlash
                                : HugeIcons.strokeRoundedView,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      if (_passwordError)
                        Padding(
                          padding: EdgeInsets.only(
                            left: responsive.getPadding(16),
                            top: responsive.getSpacing(4),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Password is required',
                              style: GoogleFonts.poppins(
                                color: Colors.red,
                                fontSize: responsive.getFontSize(12),
                              ),
                            ),
                          ),
                        ),
                      if (_passwordInvalid)
                        Padding(
                          padding: EdgeInsets.only(
                            left: responsive.getPadding(16),
                            top: responsive.getSpacing(4),
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'No emojis or special characters allowed',
                              style: GoogleFonts.poppins(
                                color: Colors.red,
                                fontSize: responsive.getFontSize(12),
                              ),
                            ),
                          ),
                        ),

                      SizedBox(height: responsive.getSpacing(10)),

                      //forgot password text
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: responsive.getPadding(25),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(4),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder:
                                        (context) => const ForgotPasswordPage(),
                                  ),
                                );
                              },
                              onHighlightChanged: (isPressed) {
                                setState(() => _isForgotPressed = isPressed);
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 100),
                                padding: EdgeInsets.symmetric(
                                  horizontal: responsive.getPadding(4),
                                  vertical: responsive.getSpacing(2),
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      _isForgotPressed
                                          ? Colors.grey[200]
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(
                                    responsive.getBorderRadius(4),
                                  ),
                                ),
                                child: Text(
                                  'Forgot Password?',
                                  style: GoogleFonts.poppins(
                                    color: Color(0xFF1976D2),
                                    fontSize: responsive.getFontSize(14),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      SizedBox(height: responsive.getSpacing(25)),

                      //sign in button
                      MyButton(onTap: signUserIn),

                      SizedBox(height: responsive.getSpacing(50)),

                      //register section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            "Don't have an account?",
                            style: GoogleFonts.poppins(
                              color: const Color(0xFF22215B),
                              fontSize: responsive.getFontSize(14),
                            ),
                          ),
                          InkWell(
                            borderRadius: BorderRadius.circular(
                              responsive.getBorderRadius(4),
                            ),
                            onTap: () {
                              Navigator.pushNamed(context, '/register');
                            },
                            onHighlightChanged: (isPressed) {
                              setState(() => _isRegisterPressed = isPressed);
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 100),
                              padding: EdgeInsets.symmetric(
                                horizontal: responsive.getPadding(4),
                                vertical: responsive.getSpacing(2),
                              ),
                              decoration: BoxDecoration(
                                color:
                                    _isRegisterPressed
                                        ? Colors.grey[200]
                                        : Colors.transparent,
                                borderRadius: BorderRadius.circular(
                                  responsive.getBorderRadius(4),
                                ),
                              ),
                              child: Text(
                                " Register here",
                                style: GoogleFonts.poppins(
                                  color: Color(0xFF1976D2),
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsive.getFontSize(14),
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

        if (_isRegisterLoading)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.getPadding(20),
                  vertical: responsive.getSpacing(16),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(
                    responsive.getBorderRadius(8),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: responsive.scaleWidth(120),
                      height: responsive.scaleWidth(120),
                      child: Lottie.asset(
                        'lib/animations/loading.json',
                        repeat: true,
                      ),
                    ),
                    SizedBox(height: responsive.getSpacing(8)),
                    Text(
                      'Loading...',
                      style: GoogleFonts.poppins(
                        color: Colors.grey[800],
                        fontSize: responsive.getFontSize(16),
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        if (_isSigningIn)
          Container(
            color: Colors.black.withOpacity(0.5),
            child: Center(
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.getPadding(20),
                  vertical: responsive.getSpacing(16),
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(
                    responsive.getBorderRadius(8),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: responsive.scaleWidth(120),
                      height: responsive.scaleWidth(120),
                      child: Lottie.asset(
                        'lib/animations/loading.json',
                        repeat: true,
                      ),
                    ),
                    SizedBox(height: responsive.getSpacing(8)),
                    Text(
                      'Signing in...',
                      style: GoogleFonts.poppins(
                        color: Colors.grey[800],
                        fontSize: responsive.getFontSize(16),
                        decoration: TextDecoration.none,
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
