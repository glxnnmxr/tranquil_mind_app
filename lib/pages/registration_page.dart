import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:tranquil/components/my_textfield.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/gestures.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:lottie/lottie.dart';
import 'dart:async';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';

class RegistrationPage extends StatefulWidget {
  RegistrationPage({super.key});

  @override
  State<RegistrationPage> createState() => _RegistrationPageState();
}

class _RegistrationPageState extends State<RegistrationPage>
    with SingleTickerProviderStateMixin {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<QuerySnapshot>? _termsSubscription;
  String? _currentTermKey;

  late AnimationController buttonController;
  late Animation<double> buttonAnimation;
  bool _isSigningUp = false;
  bool _isLoginPressed = false;

  final lastNameController = TextEditingController();
  final firstNameController = TextEditingController();
  final middleNameController = TextEditingController();
  final studentnumberController = TextEditingController();
  final phoneNumberController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmpasswordController = TextEditingController();
  final guardianNameController = TextEditingController();
  final guardianPhoneController = TextEditingController();
  final houseNumberController = TextEditingController();
  final streetController = TextEditingController();
  final barangayController = TextEditingController();
  final cityController = TextEditingController();

  //guardian relationship
  final List<String> _guardianRelationships = <String>[
    'Mother',
    'Father',
    'Grandmother',
    'Grandfather',
    'Aunt',
    'Uncle',
    'Sibling',
    'Legal Guardian',
    'Other',
  ];
  String? _selectedGuardianRelationship;
  bool _guardianRelationshipError = false;

  bool _lastNameError = false;
  bool _firstNameError = false;
  bool _middleNameError = false;
  bool _studentNumberError = false;
  bool _emailError = false;
  bool _passwordError = false;
  bool _confirmPasswordError = false;
  bool _guardianNameError = false;
  bool _guardianPhoneError = false;

  // address
  bool _houseNumberError = false;
  bool _streetError = false;
  bool _barangayError = false;
  bool _cityError = false;

  bool _lastNameInvalid = false;
  bool _firstNameInvalid = false;
  bool _middleNameInvalid = false;
  bool _studentNumberInvalid = false;
  bool _emailInvalid = false;
  bool _passwordInvalid = false;
  bool _confirmPasswordInvalid = false;
  bool _guardianNameInvalid = false;
  bool _guardianPhoneInvalid = false;

  bool _houseNumberInvalid = false;
  bool _streetInvalid = false;
  bool _barangayInvalid = false;
  bool _cityInvalid = false;
  bool _hasInternet = true;
  late final Connectivity _connectivity;
  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;
  final List<String> _securityQuestions = [
    'What is the name of your first pet?',
    'What is your mother\'s maiden name?',
    'What city were you born in?',
    'What is your favorite teacher\'s name?',
    'What is your favorite food?',
  ];
  String? _selectedSecurityQuestion;
  final TextEditingController _securityAnswerController =
      TextEditingController();
  bool _securityQuestionError = false;
  bool _securityAnswerError = false;

  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptedTerms = false;

  // course & year level
  final List<String> _courses = <String>[
    'BS Accountancy',
    'BS Business Administration Major in Financial Management',
    'BS Business Administration Major in Human Resource Management',
    'BS Business Administration Major in Marketing Management',
    'BS Business Administration Major in Management Accounting',
    'BS Office Administration',
    'Bachelor of Arts in Communication',
    'Bachelor of Elementary Education',
    'Bachelor of Early Childhood Education',
    'Bachelor of Special Needs Education',
    'BS Education Major in English',
    'BS Education Major in Filipino',
    'BS Education Major in Mathematics',
    'BS Education Major in Science',
    'BS Education Major in Social Studies',
    'Bachelor of Physical Education',
    'Bachelor of Culture & Arts Education',
    'BS Psychology',
    'BS Nursing',
    'BS Social Work',
    'BS Midwifery',
    'BS Pharmacy',
    'BS Hotel Management',
    'BS Tourism Management',
    'BS Architecture',
    'BS Civil Engineering',
    'BS Electrical Engineering',
    'BS Computer Engineering',
    'BS Electronics Engineering',
    'BS Information Technology',
    'BL Information Science',
    'BS Criminology',
  ];

  final Set<String> _ceaCourses = {
    'BS Civil Engineering',
    'BS Electrical Engineering',
    'BS Electronics Engineering',
    'BS Computer Engineering',
    'BS Architecture',
  };

  final Set<String> _copCourses = {'BS Pharmacy'};

  final Set<String> _cohsCourses = {'BS Nursing', 'BS Midwifery'};

  final Set<String> _casCourses = {'Bachelor of Arts in Communication'};

  final Set<String> _ccjeCourses = {'BS Criminology'};

  final Set<String> _coiteCourses = {
    'BS Information Technology',
    'BL Information Science',
  };

  final Set<String> _cohumCourses = {'BS Social Work', 'BS Psychology'};

  final Set<String> _chtmCourses = {
    'BS Hotel Management',
    'BS Tourism Management',
  };

  final Set<String> _cteCourses = {
    'BS Education Major in English',
    'BS Education Major in Mathematics',
    'BS Education Major in Science',
    'BS Education Major in Filipino',
    'BS Education Major in Social Studies',
    'Bachelor of Elementary Education',
    'Bachelor of Early Childhood Education',
    'Bachelor of Culture & Arts Education',
    'Bachelor of Physical Education',
    'Bachelor of Special Needs Education',
  };

  final Set<String> _cbmaCourses = {
    'BS Accountancy',
    'BS Business Administration Major in Financial Management',
    'BS Business Administration Major in Human Resource Management',
    'BS Business Administration Major in Marketing Management',
    'BS Office Administration',
  };
  final List<String> _yearLevels = <String>[
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    '5th Year',
  ];
  String? _selectedCourse;
  String? _selectedYearLevel;

  bool _courseError = false;
  bool _yearLevelError = false;

  bool? _hasShiftedCourse;
  String? _previousCourse;
  bool _previousCourseError = false;
  final TextEditingController _shiftReasonController = TextEditingController();
  bool _shiftReasonError = false;

  final ScrollController _scrollController = ScrollController();
  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _guardianPhoneFocusNode = FocusNode();

  Widget _buildStyledDropdown({
    required String hint,
    required List<String> items,
    required String? value,
    required bool hasError,
    required void Function(String?) onChanged,
  }) {
    final double borderRadius = 16.0;
    OutlineInputBorder _outline(Color c, {double w = 1}) => OutlineInputBorder(
      borderSide: BorderSide(color: c, width: w),
      borderRadius: BorderRadius.circular(borderRadius),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25.0),
      child: DropdownButtonFormField<String>(
        value: value,
        isExpanded: true,
        icon: const Icon(Icons.arrow_drop_down, color: Colors.grey),
        decoration: InputDecoration(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          fillColor: Colors.white,
          filled: true,
          enabledBorder: _outline(hasError ? Colors.red : Colors.grey),
          focusedBorder: _outline(
            hasError ? Colors.red : const Color(0xFF1976D2),
            w: 1.5,
          ),
          errorBorder: _outline(Colors.red, w: 2),
          focusedErrorBorder: _outline(Colors.red, w: 2),
        ),
        dropdownColor: Colors.white,
        hint: Text(
          hint,
          style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 14),
        ),
        style: GoogleFonts.poppins(color: Colors.black87, fontSize: 14),
        items:
            items
                .map(
                  (e) => DropdownMenuItem<String>(
                    value: e,
                    child: Text(e, overflow: TextOverflow.ellipsis),
                  ),
                )
                .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _sectionTitle(String text) {
    final responsive = context.responsive;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: responsive.getPadding(25.0)),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text,
          style: GoogleFonts.poppins(
            fontSize: responsive.getFontSize(15),
            fontWeight: FontWeight.w600,
            color: const Color(0xFF22215B),
            letterSpacing: .2,
          ),
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateInternetStatus,
    );
    _checkInternet();
    buttonController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    buttonAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: buttonController, curve: Curves.easeInOut),
    );

    _phoneFocusNode.addListener(() => setState(() {}));
    _guardianPhoneFocusNode.addListener(() => setState(() {}));

    _listenToActiveTerm();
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
    buttonController.dispose();
    lastNameController.dispose();
    firstNameController.dispose();
    middleNameController.dispose();
    studentnumberController.dispose();
    phoneNumberController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmpasswordController.dispose();
    guardianNameController.dispose();
    guardianPhoneController.dispose();
    houseNumberController.dispose();
    streetController.dispose();
    barangayController.dispose();
    cityController.dispose();
    _securityAnswerController.dispose();
    _shiftReasonController.dispose();
    _scrollController.dispose();
    _phoneFocusNode.dispose();
    _guardianPhoneFocusNode.dispose();
    _termsSubscription?.cancel();
    _connectivitySubscription.cancel();
    super.dispose();
  }

  void _listenToActiveTerm() {
    try {
      _termsSubscription = _firestore
          .collection('semester')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .snapshots()
          .listen((snap) {
            if (!mounted) return;
            if (snap.docs.isEmpty) {
              setState(() => _currentTermKey = null);
              return;
            }
            setState(() {
              _currentTermKey = snap.docs.first.id;
            });
          }, onError: (_) {});
    } catch (_) {}
  }

  String? _extractSemesterLabelFromKey(String key) {
    final lower = key.toLowerCase();
    if (lower.contains('1st')) return '1st Semester';
    if (lower.contains('2nd')) return '2nd Semester';
    if (lower.contains('first')) return '1st Semester';
    if (lower.contains('second')) return '2nd Semester';
    return null;
  }

  Future<void> signUp() async {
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
      _lastNameError = lastNameController.text.isEmpty;
      _firstNameError = firstNameController.text.isEmpty;
      _middleNameError = middleNameController.text.isEmpty;
      _studentNumberError = studentnumberController.text.isEmpty;
      _emailError = emailController.text.isEmpty;
      _passwordError = passwordController.text.isEmpty;
      _confirmPasswordError = confirmpasswordController.text.isEmpty;
      _guardianNameError = guardianNameController.text.isEmpty;
      _guardianPhoneError = guardianPhoneController.text.isEmpty;
      _houseNumberError = houseNumberController.text.isEmpty;
      _streetError = streetController.text.isEmpty;
      _barangayError = barangayController.text.isEmpty;
      _cityError = cityController.text.isEmpty;
      _guardianRelationshipError =
          _selectedGuardianRelationship == null ||
          _selectedGuardianRelationship!.isEmpty;
      _securityQuestionError =
          _selectedSecurityQuestion == null ||
          _selectedSecurityQuestion!.isEmpty;
      _securityAnswerError = _securityAnswerController.text.trim().isEmpty;
      _courseError = _selectedCourse == null || _selectedCourse!.isEmpty;
      _yearLevelError =
          _selectedYearLevel == null || _selectedYearLevel!.isEmpty;

      _lastNameInvalid = false;
      _firstNameInvalid = false;
      _middleNameInvalid = false;
      _studentNumberInvalid = false;
      _emailInvalid = false;
      _passwordInvalid = false;
      _confirmPasswordInvalid = false;
      _guardianNameInvalid = false;
      _guardianPhoneInvalid = false;
      _houseNumberInvalid = false;
      _streetInvalid = false;
      _barangayInvalid = false;
      _cityInvalid = false;
      _previousCourseError = false;
      _shiftReasonError = false;
    });

    if (_lastNameError ||
        _firstNameError ||
        _middleNameError ||
        _studentNumberError ||
        _emailError ||
        _passwordError ||
        _confirmPasswordError ||
        _courseError ||
        _yearLevelError ||
        _guardianNameError ||
        _guardianPhoneError ||
        _houseNumberError ||
        _streetError ||
        _barangayError ||
        _cityError ||
        _guardianRelationshipError ||
        _securityQuestionError ||
        _securityAnswerError) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please complete all required fields highlighted in red.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (_hasShiftedCourse == true) {
      setState(() {
        _previousCourseError =
            _previousCourse == null || _previousCourse!.isEmpty;
        _shiftReasonError = _shiftReasonController.text.trim().isEmpty;
      });
      if (_previousCourseError || _shiftReasonError) {
        return;
      }
    }
    if (!_acceptedTerms) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please agree to the Terms & Conditions first.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    if (studentnumberController.text.length != 8) {
      setState(() => _studentNumberInvalid = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Student Number must be exactly 8 digits.',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_containsInvalidNameChars(lastNameController.text)) {
      setState(() => _lastNameInvalid = true);
      return;
    }
    if (_containsInvalidNameChars(firstNameController.text)) {
      setState(() => _firstNameInvalid = true);
      return;
    }
    if (_containsInvalidNameChars(middleNameController.text)) {
      setState(() => _middleNameInvalid = true);
      return;
    }
    if (_containsInvalidChars(studentnumberController.text)) {
      setState(() => _studentNumberInvalid = true);
      return;
    }
    if (_containsInvalidChars(emailController.text)) {
      setState(() => _emailInvalid = true);
      return;
    }
    if (_containsInvalidChars(passwordController.text)) {
      setState(() => _passwordInvalid = true);
      return;
    }
    if (_containsInvalidChars(confirmpasswordController.text)) {
      setState(() => _confirmPasswordInvalid = true);
      return;
    }
    if (_containsInvalidNameChars(guardianNameController.text)) {
      setState(() => _guardianNameInvalid = true);
      return;
    }
    if (!_isDigitsOnly(houseNumberController.text)) {
      setState(() => _houseNumberInvalid = true);
      return;
    }
    if (_containsInvalidAddressChars(streetController.text)) {
      setState(() => _streetInvalid = true);
      return;
    }
    if (_containsInvalidAddressChars(barangayController.text)) {
      setState(() => _barangayInvalid = true);
      return;
    }
    if (_containsInvalidAddressChars(cityController.text)) {
      setState(() => _cityInvalid = true);
      return;
    }
    if (guardianPhoneController.text.isNotEmpty &&
        guardianPhoneController.text.length < 10) {
      setState(() => _guardianPhoneInvalid = true);
      return;
    }

    if (passwordController.text != confirmpasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Passwords do not match', style: GoogleFonts.poppins()),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isSigningUp = true);

    try {
      final String? effectiveSemester =
          _currentTermKey == null
              ? null
              : _extractSemesterLabelFromKey(_currentTermKey!);
      if (effectiveSemester == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'No semester is configured by admin yet. Please try again later.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return;
      }

      final String docId = studentnumberController.text.trim();
      final existingStudent = await _firestore
          .collection('users')
          .doc(docId)
          .get(const GetOptions(source: Source.server));

      if (existingStudent.exists) {
        throw 'A student with this number is already registered';
      }
      UserCredential userCredential = await _auth
          .createUserWithEmailAndPassword(
            email: emailController.text,
            password: passwordController.text,
          );

      if (userCredential.user != null && !userCredential.user!.emailVerified) {
        await userCredential.user!.sendEmailVerification();
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder:
              (context) => AlertDialog(
                backgroundColor: Color(0xFFF7F8FA),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Text(
                  'Verify your email',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1976D2),
                    fontSize: 20,
                  ),
                ),
                content: Text(
                  'A verification link has been sent to your email. Please check your inbox and verify your email before logging in.',
                  style: GoogleFonts.poppins(
                    color: Colors.grey[800],
                    fontSize: 15,
                  ),
                ),
                actions: [
                  TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: Colors.white,
                      backgroundColor: Color(0xFF1976D2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () async {
                      await userCredential.user!.reload();
                      final refreshedUser = FirebaseAuth.instance.currentUser;
                      if (refreshedUser != null &&
                          refreshedUser.emailVerified) {
                        Navigator.of(context).pop();
                        Navigator.pushReplacementNamed(
                          context,
                          '/login',
                          arguments: {'verified': true},
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please verify your email before proceeding.',
                              style: GoogleFonts.poppins(),
                            ),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    child: Text(
                      'I have verified',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
        );
      }

      final String fullName =
          '${firstNameController.text.trim()}'
                  '${middleNameController.text.trim().isNotEmpty ? ' ' + middleNameController.text.trim() : ''}'
                  ' ${lastNameController.text.trim()}'
              .trim();

      String digits = phoneNumberController.text.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      if (digits.startsWith('0')) digits = digits.substring(1);
      final storedPhone = '+63$digits';

      String gDigits = guardianPhoneController.text.replaceAll(
        RegExp(r'[^0-9]'),
        '',
      );
      if (gDigits.startsWith('0')) gDigits = gDigits.substring(1);
      final storedGuardianPhone = gDigits.isEmpty ? null : '+63$gDigits';

      final normalizedAnswer =
          _securityAnswerController.text.trim().toLowerCase();
      final securityAnswerHash =
          sha256.convert(utf8.encode(normalizedAnswer)).toString();

      String? college;
      if (_selectedCourse != null) {
        if (_ceaCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF ENGINEERING AND ARCHITECTURE';
        } else if (_copCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF PHARMACY';
        } else if (_cohsCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF HEALTH SCIENCES';
        } else if (_casCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF ARTS AND SCIENCES';
        } else if (_ccjeCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF CRIMINAL JUSTICE EDUCATION';
        } else if (_cohumCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF HUMAN SCIENCES';
        } else if (_chtmCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF HOSPITALITY AND TOURISM MANAGEMENT';
        } else if (_cteCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF TEACHER EDUCATION';
        } else if (_cbmaCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF BUSINESS MANAGEMENT AND ACCOUNTANCY';
        } else if (_coiteCourses.contains(_selectedCourse)) {
          college = 'COLLEGE OF INFORMATION AND TECHNOLOGY EDUCATION';
        }
      }

      final Map<String, dynamic> userData = {
        'fullName': fullName,
        'firstName': firstNameController.text.trim(),
        'middleName': middleNameController.text.trim(),
        'lastName': lastNameController.text.trim(),
        'studentNumber': docId,
        'phoneNumber': storedPhone,
        'email': emailController.text,
        'houseNumber': houseNumberController.text.trim(),
        'street': streetController.text.trim(),
        'barangay': barangayController.text.trim(),
        'city': cityController.text.trim(),
        'course': _selectedCourse,
        'yearLevel': _selectedYearLevel,
        'semester': effectiveSemester,
        'hasShiftedCourse': _hasShiftedCourse ?? false,
        'previousCourse': _hasShiftedCourse == true ? _previousCourse : 'none',
        'shiftReason':
            _hasShiftedCourse == true
                ? _shiftReasonController.text.trim()
                : 'none',
        'guardianName': guardianNameController.text.trim(),
        'guardianPhone': storedGuardianPhone,
        'guardianRelationship': _selectedGuardianRelationship,
        'securityQuestion': _selectedSecurityQuestion,
        'securityAnswerHash': securityAnswerHash,
        'createdAt': Timestamp.now(),
        'role': 'student',
        'isApproved': false,
        'authUID': userCredential.user!.uid,
      };

      if (college != null) {
        userData['college'] = college;
      }

      await _firestore.collection('users').doc(docId).set(userData);

      if (_currentTermKey != null) {
        await _saveUserUnderSemesterCollection(
          _currentTermKey!,
          docId,
          userData,
        );
      }

      await _saveSelectedSemesterRecord(docId);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Account created successfully! Please wait for admin approval.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String errorMessage = 'Registration failed.';

        switch (e.code) {
          case 'email-already-in-use':
            errorMessage = 'This email is already registered.';
            break;
          case 'weak-password':
            errorMessage =
                'Password is too weak. Please use a stronger password.';
            break;
          case 'invalid-email':
            errorMessage = 'Invalid email address.';
            break;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage, style: GoogleFonts.poppins()),
            backgroundColor: Colors.red,
          ),
        );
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
        setState(() => _isSigningUp = false);
      }
    }
  }

  Future<void> _saveSelectedSemesterRecord(String studentId) async {
    if (_currentTermKey == null) return;
    final inferred = _extractSemesterLabelFromKey(_currentTermKey!);
    if (inferred == null) return;
    final semesterId = _currentTermKey!;
    final Map<String, dynamic> data = {
      'course': _selectedCourse,
      'yearLevel': _selectedYearLevel,
      'semester': inferred,
      'termKey': _currentTermKey,
      'updatedAt': Timestamp.now(),
    };
    await _firestore
        .collection('users')
        .doc(studentId)
        .collection('semesters')
        .doc(semesterId)
        .set(data);
  }

  Future<void> _saveUserUnderSemesterCollection(
    String termKey,
    String studentId,
    Map<String, dynamic> userData,
  ) async {
    final Map<String, dynamic> semUserData = {
      ...userData,
      'termKey': termKey,
      'savedAt': Timestamp.now(),
    };
    await _firestore
        .collection('semester')
        .doc(termKey)
        .collection('users')
        .doc(studentId)
        .set(semUserData);
  }

  bool _containsInvalidChars(String input) {
    final validRegExp = RegExp(r'^[a-zA-Z0-9_ @.]+$');
    return !validRegExp.hasMatch(input);
  }

  bool _containsInvalidNameChars(String input) {
    final nameRegExp = RegExp(r"^[a-zA-Z' -]+$");
    return !nameRegExp.hasMatch(input);
  }

  bool _containsInvalidAddressChars(String input) {
    final addrRegExp = RegExp(r"^[a-zA-Z0-9#.,'\/ -]+$");
    return !addrRegExp.hasMatch(input);
  }

  bool _isDigitsOnly(String input) {
    final digits = RegExp(r'^\d+$');
    return digits.hasMatch(input);
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return WillPopScope(
      onWillPop: () async {
        if (_isSigningUp) {
          setState(() => _isSigningUp = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Creating account has been canceled.',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
        return true;
      },
      child: Stack(
        children: [
          Scaffold(
            backgroundColor: Color(0xFFF7F8FA),
            body: SafeArea(
              child: Scrollbar(
                controller: _scrollController,
                thickness: responsive.scaleWidth(6),
                radius: Radius.circular(responsive.getBorderRadius(8)),
                thumbVisibility: true,
                interactive: true,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const BouncingScrollPhysics(),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: responsive.getSpacing(30)),

                        //text 1
                        Text(
                          'Create new Account',
                          style: GoogleFonts.poppins(
                            color: Color(0xFF22215B),
                            fontSize: responsive.getFontSize(20),
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        SizedBox(height: responsive.getSpacing(20)),

                        _sectionTitle('Personal Information'),
                        SizedBox(height: responsive.getSpacing(8)),

                        // last name
                        MyTextfield(
                          controller: lastNameController,
                          hintText: 'Last Name',
                          obscureText: false,
                          hasError: _lastNameError || _lastNameInvalid,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[a-zA-Z' -]"),
                            ),
                            FirstLetterCapitalizationFormatter(),
                          ],
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_lastNameError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Last Name is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        if (_lastNameInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'No numbers or special characters allowed',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        // first name
                        MyTextfield(
                          controller: firstNameController,
                          hintText: 'First Name',
                          obscureText: false,
                          hasError: _firstNameError || _firstNameInvalid,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[a-zA-Z' -]"),
                            ),
                            FirstLetterCapitalizationFormatter(),
                          ],
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_firstNameError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'First Name is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        if (_firstNameInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'No numbers or special characters allowed',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        // middle name
                        MyTextfield(
                          controller: middleNameController,
                          hintText: 'Middle Name',
                          obscureText: false,
                          hasError: _middleNameError || _middleNameInvalid,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[a-zA-Z' -]"),
                            ),
                            FirstLetterCapitalizationFormatter(),
                          ],
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_middleNameError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Middle Name is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        if (_middleNameInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'No numbers or special characters allowed',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        //student number
                        MyTextfield(
                          controller: studentnumberController,
                          hintText: 'Student Number',
                          obscureText: false,
                          hasError:
                              _studentNumberError || _studentNumberInvalid,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(8),
                          ],
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_studentNumberError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Student Number is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        if (_studentNumberInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Student Number must be exactly 8 digits',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        //phone number
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    _phoneFocusNode.hasFocus
                                        ? const Color(0xFF1976D2)
                                        : Colors.grey,
                                width: _phoneFocusNode.hasFocus ? 1.5 : 1.0,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  '+63',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  width: 1,
                                  height: 24,
                                  color: Colors.grey[400],
                                ),
                                Expanded(
                                  child: TextField(
                                    focusNode: _phoneFocusNode,
                                    controller: phoneNumberController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(10),
                                    ],
                                    style: GoogleFonts.poppins(fontSize: 14),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      hintText: 'Phone Number',
                                      hintStyle: GoogleFonts.poppins(
                                        color: Colors.grey[500],
                                        fontSize: 14,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        _sectionTitle('Address'),
                        const SizedBox(height: 8),
                        // House Number
                        MyTextfield(
                          controller: houseNumberController,
                          hintText: 'House/Unit Number',
                          obscureText: false,
                          hasError: _houseNumberError || _houseNumberInvalid,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_houseNumberError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'House/Unit Number is required',
                                style: GoogleFonts.poppins(fontSize: 10),
                              ),
                            ),
                          ),
                        if (_houseNumberInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'House/Unit Number must be digits only',
                                style: GoogleFonts.poppins(fontSize: 10),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        // Street
                        MyTextfield(
                          controller: streetController,
                          hintText: 'Street',
                          obscureText: false,
                          hasError: _streetError || _streetInvalid,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[a-zA-Z0-9#.,'\\/ -]"),
                            ),
                            WordCapitalizationFormatter(),
                          ],
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_streetError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Street is required',
                                style: GoogleFonts.poppins(fontSize: 10),
                              ),
                            ),
                          ),
                        if (_streetInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Only letters, numbers, spaces and # . , \ / - allowed',
                                style: GoogleFonts.poppins(fontSize: 10),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        // Barangay
                        MyTextfield(
                          controller: barangayController,
                          hintText: 'Barangay',
                          obscureText: false,
                          hasError: _barangayError || _barangayInvalid,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[a-zA-Z0-9#.,'\\/ -]"),
                            ),
                            WordCapitalizationFormatter(),
                          ],
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_barangayError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Barangay is required',
                                style: GoogleFonts.poppins(fontSize: 10),
                              ),
                            ),
                          ),
                        if (_barangayInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Only letters, numbers, spaces and # . , \ / - allowed',
                                style: GoogleFonts.poppins(fontSize: 10),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        // City
                        MyTextfield(
                          controller: cityController,
                          hintText: 'City/Municipality',
                          obscureText: false,
                          hasError: _cityError || _cityInvalid,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[a-zA-Z0-9#.,'\\/ -]"),
                            ),
                            WordCapitalizationFormatter(),
                          ],
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_cityError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'City/Municipality is required',
                                style: GoogleFonts.poppins(fontSize: 10),
                              ),
                            ),
                          ),
                        if (_cityInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Only letters, numbers, spaces and # . , \ / - allowed',
                                style: GoogleFonts.poppins(fontSize: 10),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        _sectionTitle('Guardian Information'),
                        const SizedBox(height: 8),

                        // guardian relationship
                        _buildStyledDropdown(
                          hint: 'Relationship to Guardian',
                          items: _guardianRelationships,
                          value: _selectedGuardianRelationship,
                          hasError: _guardianRelationshipError,
                          onChanged: (val) {
                            setState(() {
                              _selectedGuardianRelationship = val;
                              if (val != null)
                                _guardianRelationshipError = false;
                            });
                          },
                        ),
                        if (_guardianRelationshipError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 41.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Guardian relationship is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        const SizedBox(height: 10),

                        // guardian full name
                        MyTextfield(
                          controller: guardianNameController,
                          hintText: 'Guardian Name(First Name, Last Name)',
                          obscureText: false,
                          hasError: _guardianNameError || _guardianNameInvalid,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[a-zA-Z' -]"),
                            ),
                            WordCapitalizationFormatter(),
                          ],
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_guardianNameError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Guardian Full Name is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        if (_guardianNameInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'No numbers or special characters allowed',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        //guardian phone number
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color:
                                    _guardianPhoneFocusNode.hasFocus
                                        ? const Color(0xFF1976D2)
                                        : Colors.grey,
                                width:
                                    _guardianPhoneFocusNode.hasFocus
                                        ? 1.5
                                        : 1.0,
                              ),
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 4,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  '+63',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Colors.grey[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  width: 1,
                                  height: 24,
                                  color: Colors.grey[400],
                                ),
                                Expanded(
                                  child: TextField(
                                    focusNode: _guardianPhoneFocusNode,
                                    controller: guardianPhoneController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(10),
                                    ],
                                    style: GoogleFonts.poppins(fontSize: 14),
                                    decoration: InputDecoration(
                                      isDense: true,
                                      hintText: 'Guardian Phone Number',
                                      hintStyle: GoogleFonts.poppins(
                                        color: Colors.grey[500],
                                        fontSize: 14,
                                      ),
                                      border: InputBorder.none,
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            vertical: 8,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (_guardianPhoneError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Guardian Phone Number is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        if (_guardianPhoneInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Guardian Phone must be 10 digits',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        _sectionTitle('Academic Information'),
                        const SizedBox(height: 8),
                        _buildStyledDropdown(
                          hint: 'Select Course',
                          items: _courses,
                          value: _selectedCourse,
                          hasError: _courseError,
                          onChanged: (val) {
                            setState(() {
                              _selectedCourse = val;
                              if (val != null) _courseError = false;
                            });
                          },
                        ),
                        if (_courseError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 41.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Course is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        //year level
                        _buildStyledDropdown(
                          hint: 'Select Year Level',
                          items: _yearLevels,
                          value: _selectedYearLevel,
                          hasError: _yearLevelError,
                          onChanged: (val) {
                            setState(() {
                              _selectedYearLevel = val;
                              if (val != null) _yearLevelError = false;
                            });
                          },
                        ),
                        if (_yearLevelError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 41.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Year Level is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        // shifted course question
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Have you shifted course before?",
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  _ChoiceChipSmall(
                                    label: 'Yes',
                                    selected: _hasShiftedCourse == true,
                                    onTap: () {
                                      setState(() {
                                        _hasShiftedCourse = true;
                                      });
                                    },
                                  ),
                                  const SizedBox(width: 10),
                                  _ChoiceChipSmall(
                                    label: 'No',
                                    selected: _hasShiftedCourse == false,
                                    onTap: () {
                                      setState(() {
                                        _hasShiftedCourse = false;
                                        _previousCourse = null;
                                        _shiftReasonController.clear();
                                        _previousCourseError = false;
                                        _shiftReasonError = false;
                                      });
                                    },
                                  ),
                                ],
                              ),
                              if (_hasShiftedCourse == true) ...[
                                const SizedBox(height: 10),
                                _buildStyledDropdown(
                                  hint: 'Select Previous Course',
                                  items: _courses,
                                  value: _previousCourse,
                                  hasError: _previousCourseError,
                                  onChanged: (val) {
                                    setState(() {
                                      _previousCourse = val;
                                      if (val != null)
                                        _previousCourseError = false;
                                    });
                                  },
                                ),
                                if (_previousCourseError)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 41.0,
                                      top: 4.0,
                                    ),
                                    child: Text(
                                      'Previous course is required',
                                      style: GoogleFonts.poppins(
                                        color: Colors.red,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                MyTextfield(
                                  controller: _shiftReasonController,
                                  hintText: 'Reason for shifting',
                                  obscureText: false,
                                  hasError: _shiftReasonError,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r"[a-zA-Z0-9'., -]"),
                                    ),
                                    FirstLetterCapitalizationFormatter(),
                                  ],
                                  isDense: true,
                                  contentPadding: EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  borderRadius: 16,
                                ),
                                if (_shiftReasonError)
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 41.0,
                                      top: 4.0,
                                    ),
                                    child: Text(
                                      'Reason is required',
                                      style: GoogleFonts.poppins(
                                        color: Colors.red,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                              ],
                            ],
                          ),
                        ),

                        _sectionTitle('Account Credentials'),
                        const SizedBox(height: 8),
                        MyTextfield(
                          controller: emailController,
                          hintText: 'Email',
                          obscureText: false,
                          hasError: _emailError || _emailInvalid,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_emailError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Email is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        if (_emailInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'No emojis or special characters allowed',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        //password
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
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_passwordError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Password is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        if (_passwordInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'No emojis or special characters allowed',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 10),

                        //confirm pass
                        MyTextfield(
                          controller: confirmpasswordController,
                          hintText: 'Confirm Password',
                          obscureText: _obscureConfirmPassword,
                          hasError:
                              _confirmPasswordError || _confirmPasswordInvalid,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscureConfirmPassword
                                  ? HugeIcons.strokeRoundedViewOffSlash
                                  : HugeIcons.strokeRoundedView,
                              color: Colors.grey,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscureConfirmPassword =
                                    !_obscureConfirmPassword;
                              });
                            },
                          ),
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          borderRadius: 16,
                        ),
                        if (_confirmPasswordError)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'Confirm Password is required',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),
                        if (_confirmPasswordInvalid)
                          Padding(
                            padding: const EdgeInsets.only(
                              left: 16.0,
                              top: 4.0,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                'No emojis or special characters allowed',
                                style: GoogleFonts.poppins(
                                  color: Colors.red,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ),

                        const SizedBox(height: 14),

                        _sectionTitle('Security & Recovery'),
                        const SizedBox(height: 8),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Security Question (for password recovery)',
                                style: GoogleFonts.poppins(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 8),
                              DropdownButtonFormField<String>(
                                value: _selectedSecurityQuestion,
                                isExpanded: true,
                                icon: const Icon(
                                  Icons.arrow_drop_down,
                                  color: Colors.grey,
                                ),
                                decoration: InputDecoration(
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  fillColor: Colors.white,
                                  filled: true,
                                  enabledBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color:
                                          _securityQuestionError
                                              ? Colors.red
                                              : Colors.grey,
                                      width: 1,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderSide: BorderSide(
                                      color:
                                          _securityQuestionError
                                              ? Colors.red
                                              : const Color(0xFF1976D2),
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  errorBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  focusedErrorBorder: OutlineInputBorder(
                                    borderSide: const BorderSide(
                                      color: Colors.red,
                                      width: 2,
                                    ),
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                dropdownColor: Colors.white,
                                hint: Text(
                                  'Select Security Question',
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                                style: GoogleFonts.poppins(
                                  color: Colors.black87,
                                  fontSize: 14,
                                ),
                                items:
                                    _securityQuestions
                                        .map(
                                          (q) => DropdownMenuItem<String>(
                                            value: q,
                                            child: Text(
                                              q,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        )
                                        .toList(),
                                onChanged: (val) {
                                  setState(() {
                                    _selectedSecurityQuestion = val;
                                    if (val != null)
                                      _securityQuestionError = false;
                                  });
                                },
                              ),
                              if (_securityQuestionError)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 4.0,
                                    left: 4.0,
                                  ),
                                  child: Text(
                                    'Security Question is required',
                                    style: GoogleFonts.poppins(
                                      color: Colors.red,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 10),
                              MyTextfield(
                                controller: _securityAnswerController,
                                hintText: 'Your Answer',
                                obscureText: false,
                                hasError: _securityAnswerError,
                                inputFormatters: [
                                  FilteringTextInputFormatter.allow(
                                    RegExp(r"[a-zA-Z0-9'., -]"),
                                  ),
                                  FirstLetterCapitalizationFormatter(),
                                ],
                                isDense: true,
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 12,
                                ),
                                borderRadius: 16,
                              ),
                              if (_securityAnswerError)
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 4.0,
                                    left: 4.0,
                                  ),
                                  child: Text(
                                    'Answer is required',
                                    style: GoogleFonts.poppins(
                                      color: Colors.red,
                                      fontSize: 10,
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 2),
                              Text(
                                'Make sure you can remember this answer. It will be required to recover your account.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.grey[600],
                                  height: 1.2,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        //terms & Conditions
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12.0),
                          child: Align(
                            alignment: Alignment.center,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 360),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Transform.translate(
                                    offset: const Offset(0, -2),
                                    child: SizedBox(
                                      height: 24,
                                      width: 24,
                                      child: Checkbox(
                                        value: _acceptedTerms,
                                        onChanged:
                                            (v) => setState(
                                              () => _acceptedTerms = v ?? false,
                                            ),
                                        activeColor: const Color(0xFF1976D2),
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        visualDensity: VisualDensity.compact,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () {
                                        showDialog(
                                          context: context,
                                          builder: (ctx) {
                                            final width =
                                                MediaQuery.of(ctx).size.width *
                                                0.9;
                                            return Dialog(
                                              insetPadding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 20,
                                                    vertical: 28,
                                                  ),
                                              backgroundColor:
                                                  Colors.transparent,
                                              child: Container(
                                                width: width.clamp(
                                                  320.0,
                                                  540.0,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: const Color(
                                                    0xFFFDFEFF,
                                                  ),
                                                  borderRadius:
                                                      BorderRadius.circular(24),
                                                  boxShadow: [
                                                    BoxShadow(
                                                      color: Colors.black
                                                          .withOpacity(0.08),
                                                      blurRadius: 18,
                                                      offset: const Offset(
                                                        0,
                                                        8,
                                                      ),
                                                    ),
                                                  ],
                                                  border: Border.all(
                                                    color: const Color(
                                                      0xFFE3ECF7,
                                                    ),
                                                    width: 1.2,
                                                  ),
                                                ),
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(24),
                                                  child: Column(
                                                    mainAxisSize:
                                                        MainAxisSize.min,
                                                    children: [
                                                      Container(
                                                        width: double.infinity,
                                                        padding:
                                                            const EdgeInsets.fromLTRB(
                                                              20,
                                                              18,
                                                              20,
                                                              16,
                                                            ),
                                                        decoration: const BoxDecoration(
                                                          gradient: LinearGradient(
                                                            colors: [
                                                              Color(0xFF64B5F6),
                                                              Color(0xFF1976D2),
                                                            ],
                                                            begin:
                                                                Alignment
                                                                    .topLeft,
                                                            end:
                                                                Alignment
                                                                    .bottomRight,
                                                          ),
                                                        ),
                                                        child: Row(
                                                          children: [
                                                            const Icon(
                                                              Icons
                                                                  .description_rounded,
                                                              color:
                                                                  Colors.white,
                                                              size: 26,
                                                            ),
                                                            const SizedBox(
                                                              width: 10,
                                                            ),
                                                            Expanded(
                                                              child: Text(
                                                                'Terms & Conditions',
                                                                style: GoogleFonts.poppins(
                                                                  color:
                                                                      Colors
                                                                          .white,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                  fontSize: 18,
                                                                ),
                                                              ),
                                                            ),
                                                            IconButton(
                                                              icon: const Icon(
                                                                Icons
                                                                    .close_rounded,
                                                                color:
                                                                    Colors
                                                                        .white70,
                                                              ),
                                                              onPressed:
                                                                  () =>
                                                                      Navigator.of(
                                                                        ctx,
                                                                      ).pop(),
                                                              splashRadius: 20,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      //Content
                                                      Flexible(
                                                        child: Container(
                                                          constraints:
                                                              const BoxConstraints(
                                                                maxHeight: 420,
                                                              ),
                                                          padding:
                                                              const EdgeInsets.fromLTRB(
                                                                22,
                                                                18,
                                                                22,
                                                                8,
                                                              ),
                                                          child: Scrollbar(
                                                            thumbVisibility:
                                                                true,
                                                            child: SingleChildScrollView(
                                                              child: Text(
                                                                'Stress Reliever Mobile App\nManaged by the Peer Assistance and Care Center (PACC), Urdaneta City University (UCU)\n\nLast Updated: September 9, 2025\n\n1. Acceptance of Terms\nBy downloading, accessing, or using this mobile application ("App"), you agree to comply with and be bound by these Terms and Conditions. If you do not agree, please do not use the App.\n\n2. Purpose of the App\nThis App is designed to provide students of Urdaneta City University with stress-relieving activities, exercises, quotes, and supportive resources to promote well-being.\nThe App does not replace professional counseling, therapy, or medical advice.\nFor serious mental health concerns, students are encouraged to seek professional help through PACC or licensed professionals.\n\n3. Eligibility\nThis App is intended for currently enrolled UCU students.\nBy using the App, you confirm that you are a student of UCU and agree to use it only for personal and educational purposes.\n\n4. User Responsibilities\nYou agree to:\n• Use the App in a respectful and lawful manner.\n• Not misuse, modify, or distribute the App without permission.\n• Avoid sharing false, offensive, or harmful content through any interactive features (if available).\n\n5. Privacy and Data Protection\nThe App may collect limited, non-sensitive information such as usage data for improvement purposes.\nPersonal information will be handled responsibly by PACC and will not be shared with third parties without consent, unless required by law.\nThe App complies with UCU’s data privacy policies and the Philippine Data Privacy Act of 2012 (RA 10173).\n\n6. Limitation of Liability\nThe App is provided “as is” without guarantees of uninterrupted or error-free service.\nPACC and UCU are not liable for damages, stress, or harm resulting from the use or inability to use the App.\nUsers are solely responsible for their use of the App’s features.\n\n7. Updates and Changes\nPACC reserves the right to update, modify, or discontinue any feature of the App at any time. Continued use of the App after changes means you accept the updated Terms.\n\n8. Intellectual Property\nAll content within the App (exercises, quotes, designs, and materials) are owned by UCU and PACC unless otherwise stated. Unauthorized reproduction or distribution is prohibited.\n\n9. Contact Information\nFor concerns, feedback, or mental health support, please contact:\nPeer Assistance and Care Center (PACC)\nUrdaneta City University',
                                                                style: GoogleFonts.poppins(
                                                                  fontSize:
                                                                      13.2,
                                                                  height: 1.37,
                                                                  color: const Color(
                                                                    0xFF2F3542,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      const SizedBox(height: 4),
                                                      // Agree button
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.fromLTRB(
                                                              22,
                                                              0,
                                                              22,
                                                              22,
                                                            ),
                                                        child: SizedBox(
                                                          width:
                                                              double.infinity,
                                                          child: DecoratedBox(
                                                            decoration: BoxDecoration(
                                                              gradient: const LinearGradient(
                                                                colors: [
                                                                  Color(
                                                                    0xFF64B5F6,
                                                                  ),
                                                                  Color(
                                                                    0xFF1976D2,
                                                                  ),
                                                                ],
                                                                begin:
                                                                    Alignment
                                                                        .topLeft,
                                                                end:
                                                                    Alignment
                                                                        .bottomRight,
                                                              ),
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    18,
                                                                  ),
                                                              boxShadow: [
                                                                BoxShadow(
                                                                  color: const Color(
                                                                    0xFF1976D2,
                                                                  ).withOpacity(
                                                                    0.35,
                                                                  ),
                                                                  blurRadius:
                                                                      10,
                                                                  offset:
                                                                      const Offset(
                                                                        0,
                                                                        4,
                                                                      ),
                                                                ),
                                                              ],
                                                            ),
                                                            child: Material(
                                                              color:
                                                                  Colors
                                                                      .transparent,
                                                              child: InkWell(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      18,
                                                                    ),
                                                                onTap: () {
                                                                  setState(
                                                                    () =>
                                                                        _acceptedTerms =
                                                                            true,
                                                                  );
                                                                  Navigator.of(
                                                                    ctx,
                                                                  ).pop();
                                                                },
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsets.symmetric(
                                                                        vertical:
                                                                            16,
                                                                        horizontal:
                                                                            12,
                                                                      ),
                                                                  child: Row(
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    children: [
                                                                      const Icon(
                                                                        Icons
                                                                            .check_circle_rounded,
                                                                        color:
                                                                            Colors.white,
                                                                        size:
                                                                            22,
                                                                      ),
                                                                      const SizedBox(
                                                                        width:
                                                                            8,
                                                                      ),
                                                                      Text(
                                                                        'Agree & Continue',
                                                                        style: GoogleFonts.poppins(
                                                                          color:
                                                                              Colors.white,
                                                                          fontWeight:
                                                                              FontWeight.w600,
                                                                          fontSize:
                                                                              15.5,
                                                                        ),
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
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                      child: RichText(
                                        text: TextSpan(
                                          style: GoogleFonts.poppins(
                                            fontSize: 12,
                                            color: Colors.grey[700],
                                            height: 1.15,
                                          ),
                                          children: [
                                            const TextSpan(
                                              text: "I've agreed to the ",
                                            ),
                                            TextSpan(
                                              text: 'Terms & Conditions',
                                              style: GoogleFonts.poppins(
                                                color: const Color(0xFF1976D2),
                                                fontWeight: FontWeight.w600,
                                                decoration:
                                                    TextDecoration.underline,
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

                        const SizedBox(height: 15),

                        // sign up button
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 25.0),
                          child: GestureDetector(
                            onTapDown:
                                _isSigningUp
                                    ? null
                                    : (_) => buttonController.forward(),
                            onTapUp:
                                _isSigningUp
                                    ? null
                                    : (_) async {
                                      await buttonController.reverse();
                                      signUp();
                                    },
                            onTapCancel:
                                _isSigningUp
                                    ? null
                                    : () => buttonController.reverse(),
                            child: AnimatedBuilder(
                              animation: buttonAnimation,
                              builder:
                                  (context, child) => Transform.scale(
                                    scale: buttonAnimation.value,
                                    child: Container(
                                      padding: const EdgeInsets.all(25),
                                      decoration: BoxDecoration(
                                        gradient:
                                            _isSigningUp || !_acceptedTerms
                                                ? null
                                                : const LinearGradient(
                                                  colors: [
                                                    Color(0xFF64B5F6),
                                                    Color(0xFF1976D2),
                                                  ],
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                ),
                                        color:
                                            (_isSigningUp || !_acceptedTerms)
                                                ? Colors.grey
                                                : null,
                                        borderRadius: BorderRadius.circular(25),
                                        boxShadow: [
                                          BoxShadow(
                                            color: (_isSigningUp
                                                    ? Colors.grey
                                                    : Color(0xFF1976D2))
                                                .withOpacity(0.3),
                                            spreadRadius: 1,
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: Center(
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            if (_isSigningUp) ...[
                                              SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                      color: Colors.white,
                                                      strokeWidth: 2,
                                                    ),
                                              ),
                                              const SizedBox(width: 12),
                                            ],
                                            Text(
                                              _isSigningUp
                                                  ? "Creating Account..."
                                                  : !_acceptedTerms
                                                  ? "Agree to Terms"
                                                  : "Sign Up",
                                              style: GoogleFonts.poppins(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 16,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        //already have an account text
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Already have an account?',
                              style: GoogleFonts.poppins(),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTapDown:
                                  (_) => setState(() => _isLoginPressed = true),
                              onTapUp: (_) {
                                setState(() => _isLoginPressed = false);
                                Navigator.pop(context);
                              },
                              onTapCancel:
                                  () => setState(() => _isLoginPressed = false),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color:
                                      _isLoginPressed
                                          ? Colors.grey[200]
                                          : Colors.transparent,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  'Login here',
                                  style: GoogleFonts.poppins(
                                    color: Color(0xFF1976D2),
                                    fontWeight: FontWeight.bold,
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

          if (_isSigningUp)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Lottie.asset(
                        'lib/animations/loading.json',
                        width: 140,
                        height: 140,
                        repeat: true,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Creating your account...',
                        style: GoogleFonts.poppins(
                          color: Colors.grey[800],
                          fontSize: 14.5,
                          fontWeight: FontWeight.w500,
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
      ),
    );
  }
}

class FirstLetterCapitalizationFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) {
      return newValue.copyWith(composing: TextRange.empty);
    }
    final transformed =
        text.substring(0, 1).toUpperCase() + text.substring(1).toLowerCase();
    return TextEditingValue(
      text: transformed,
      selection: TextSelection.collapsed(offset: transformed.length),
      composing: TextRange.empty,
    );
  }
}

class WordCapitalizationFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final text = newValue.text;
    if (text.isEmpty) {
      return newValue.copyWith(composing: TextRange.empty);
    }

    final buffer = StringBuffer();
    bool capitalizeNext = true;

    for (int i = 0; i < text.length; i++) {
      final char = text[i];
      if (capitalizeNext && RegExp(r'[a-zA-Z]').hasMatch(char)) {
        buffer.write(char.toUpperCase());
        capitalizeNext = false;
      } else {
        buffer.write(char.toLowerCase());
      }

      if (char == ' ' || char == '-' || char == "'") {
        capitalizeNext = true;
      }
    }

    final transformed = buffer.toString();
    return TextEditingValue(
      text: transformed,
      selection: TextSelection.collapsed(offset: transformed.length),
      composing: TextRange.empty,
    );
  }
}

class _ChoiceChipSmall extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ChoiceChipSmall({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF1976D2) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: selected ? const Color(0xFF1976D2) : Colors.grey.shade400,
            width: selected ? 1.5 : 1,
          ),
          boxShadow:
              selected
                  ? [
                    BoxShadow(
                      color: const Color(0xFF1976D2).withOpacity(0.25),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    ),
                  ]
                  : [],
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(
            color: selected ? Colors.white : Colors.grey[800],
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
