import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:async';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tranquil/widgets/mood_checker.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({Key? key}) : super(key: key);

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  StreamSubscription<DocumentSnapshot>? _metadataSubscription;
  String? _semesterLabelFromMeta;
  bool _hasInternet = true;
  late final Connectivity _connectivity;
  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;

  //Preset avatars
  final List<String> avatars = [
    'lib/images/avatars/defaultavatar.png',
    'lib/images/avatars/girl1.png',
    'lib/images/avatars/boy1.png',
    'lib/images/avatars/boy2.png',
    'lib/images/avatars/boy3.png',
    'lib/images/avatars/boy4.png',
    'lib/images/avatars/girl2.png',
    'lib/images/avatars/girl3.png',
    'lib/images/avatars/girl4.png',
  ];

  String selectedAvatar = 'lib/images/avatars/defaultavatar.png';
  Map<String, dynamic> userData = {};

  final TextEditingController _bioController = TextEditingController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _guardianNameController = TextEditingController();
  final TextEditingController _guardianPhoneController =
      TextEditingController();
  final TextEditingController _houseNumberController = TextEditingController();
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _barangayController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  Timer? _debounce;
  bool _isEditingBio = false;
  bool _isEditingFullName = false;
  bool _isEditingEmail = false;
  bool _isEditingPhone = false;
  bool _isEditingGuardianName = false;
  bool _isEditingGuardianPhone = false;
  bool _isEditingCourse = false;
  bool _isEditingYearLevel = false;
  bool _isEditingHouseNumber = false;
  bool _isEditingStreet = false;
  bool _isEditingBarangay = false;
  bool _isEditingCity = false;

  final List<String> _courses = <String>[
    'BS Accountancy',
    'BS Business Administration Major in Financial Management',
    'BS Business Administration Major in Human Resource  Management',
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
    'BS Information Science',
    'BS Criminology',
  ];

  final List<String> _yearLevels = <String>[
    '1st Year',
    '2nd Year',
    '3rd Year',
    '4th Year',
    '5th Year',
  ];

  String? _tempCourse;
  String? _tempYearLevel;
  String? _lastMood;

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateInternetStatus,
    );
    _checkInternet();
    _loadUserData().then((_) => _syncStudentToLatestSemester());
    _listenToSemesterFromMetadata();
    _loadLastMoodFromPrefs();
  }

  Future<void> _loadLastMoodFromPrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final mood = prefs.getString('lastMoodSelection');
      if (!mounted) return;
      setState(() => _lastMood = mood);
    } catch (_) {}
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

  Future<void> _loadUserData() async {
    final user = _auth.currentUser;
    if (user != null) {
      try {
        final QuerySnapshot userQuery =
            await _firestore
                .collection('users')
                .where('email', isEqualTo: user.email)
                .limit(1)
                .get();

        if (userQuery.docs.isNotEmpty) {
          final userData = userQuery.docs.first.data() as Map<String, dynamic>;
          setState(() {
            this.userData = userData;
            selectedAvatar = userData['avatar'] ?? avatars[0];
            _bioController.text = (userData['bio'] ?? '').toString();
            _fullNameController.text = userData['fullName'] ?? '';
            _emailController.text = userData['email'] ?? '';
            final String ph = (userData['phoneNumber'] ?? '').toString();
            _phoneController.text = ph.isNotEmpty ? ph : '+63';
            _guardianNameController.text = userData['guardianName'] ?? '';
            final String gph = (userData['guardianPhone'] ?? '').toString();
            _guardianPhoneController.text = gph.isNotEmpty ? gph : '+63';

            _houseNumberController.text = userData['houseNumber'] ?? '';
            _streetController.text = userData['street'] ?? '';
            _barangayController.text = userData['barangay'] ?? '';
            _cityController.text = userData['city'] ?? '';
            _tempCourse = userData['course'];
            _tempYearLevel = userData['yearLevel'];
          });
        } else {
          throw 'User data not found';
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Error loading profile: $e',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }

  void _listenToSemesterFromMetadata() {
    try {
      _metadataSubscription = _firestore
          .collection('metadata')
          .doc('info')
          .snapshots()
          .listen((doc) {
            if (!mounted) return;
            if (!doc.exists) {
              setState(() => _semesterLabelFromMeta = null);
              return;
            }
            final data = doc.data();
            final key =
                (data?['termKey'] ??
                        data?['currentTermKey'] ??
                        data?['activeSemester'] ??
                        data?['semesterDocId'])
                    as String?;
            setState(() {
              _semesterLabelFromMeta =
                  key == null ? null : _extractSemesterLabelFromKey(key);
            });
          }, onError: (_) {});
    } catch (_) {}
  }

  Future<void> _syncStudentToLatestSemester() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final latestSnap =
          await _firestore
              .collection('semester')
              .orderBy('createdAt', descending: true)
              .limit(1)
              .get();

      if (latestSnap.docs.isEmpty) return;

      final latestDoc = latestSnap.docs.first;
      final latestSemesterId = latestDoc.id;

      if (mounted) {
        setState(() {
          _semesterLabelFromMeta ??= _extractSemesterLabelFromKey(
            latestSemesterId,
          );
        });
      }

      final lastSyncedId = userData['lastSemesterSyncedId'];
      if (lastSyncedId == latestSemesterId) return;

      Map<String, dynamic> baseData;
      if (userData.isNotEmpty) {
        baseData = Map<String, dynamic>.from(userData);
      } else {
        final uq =
            await _firestore
                .collection('users')
                .where('email', isEqualTo: user.email)
                .limit(1)
                .get();
        if (uq.docs.isEmpty) return;
        baseData = Map<String, dynamic>.from(uq.docs.first.data());
      }

      final studentNumber = (baseData['studentNumber'] ?? '').toString().trim();
      if (studentNumber.isEmpty) return;

      final targetRef = _firestore
          .collection('semester')
          .doc(latestSemesterId)
          .collection('users')
          .doc(studentNumber);

      final target = await targetRef.get();
      final payload = {
        ...baseData,
        'syncedFromUserAt': FieldValue.serverTimestamp(),
        'sourceUserEmail': user.email,
      };

      if (!target.exists) {
        await targetRef.set(payload);
      } else {
        await targetRef.set(payload, SetOptions(merge: true));
      }

      await _firestore.collection('users').doc(studentNumber).set({
        'lastSemesterSyncedId': latestSemesterId,
        'lastSemesterSyncedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  String? _extractSemesterLabelFromKey(String key) {
    final lower = key.toLowerCase();
    if (lower.contains('1st') || lower.contains('first')) return '1st Semester';
    if (lower.contains('2nd') || lower.contains('second'))
      return '2nd Semester';
    return null;
  }

  void _showAvatarPicker() {
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Choose Avatar',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                GridView.builder(
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                  itemCount: avatars.length,
                  itemBuilder: (context, index) {
                    return GestureDetector(
                      onTap: () async {
                        setState(() => selectedAvatar = avatars[index]);
                        await _firestore
                            .collection('users')
                            .doc(userData['studentNumber'])
                            .update({'avatar': avatars[index]});
                        Navigator.pop(context);
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(
                            color:
                                selectedAvatar == avatars[index]
                                    ? Color(0xFF1976D2)
                                    : Colors.transparent,
                            width: 2,
                          ),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.all(5),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            avatars[index],
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
    );
  }

  //update bio
  Future<void> _updateBio() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_bioController.text.trim()) == (userData['bio'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'bio': _bioController.text});

        if (mounted) {
          setState(() {
            userData['bio'] = _bioController.text;
          });
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Bio updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating bio: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  //update full name
  Future<void> _updateFullName() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_fullNameController.text.trim()) ==
            (userData['fullName'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'fullName': _fullNameController.text});
        setState(() {
          userData['fullName'] = _fullNameController.text;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Full Name updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating Full Name: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  //update email
  Future<void> _updateEmail() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_emailController.text.trim()) ==
            (userData['email'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }

        await user.updateEmail(_emailController.text);
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'email': _emailController.text});
        setState(() {
          userData['email'] = _emailController.text;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Email updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating Email: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  //update phone number
  Future<void> _updatePhoneNumber() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_phoneController.text.trim()) ==
            (userData['phoneNumber'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'phoneNumber': _phoneController.text});
        setState(() {
          userData['phoneNumber'] = _phoneController.text;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Phone Number updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating Phone Number: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // update course
  Future<void> _updateCourse() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final current = userData['course'];
        if (_tempCourse == null || _tempCourse == current) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'course': _tempCourse});
        setState(() {
          userData['course'] = _tempCourse;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Course updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating Course: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // update year level
  Future<void> _updateYearLevel() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final current = userData['yearLevel'];
        if (_tempYearLevel == null || _tempYearLevel == current) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'yearLevel': _tempYearLevel});
        setState(() {
          userData['yearLevel'] = _tempYearLevel;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Year Level updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating Year Level: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // update guardian name
  Future<void> _updateGuardianName() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_guardianNameController.text.trim()) ==
            (userData['guardianName'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'guardianName': _guardianNameController.text});
        setState(() {
          userData['guardianName'] = _guardianNameController.text;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Guardian Name updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating Guardian Name: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // update guardian phone number
  Future<void> _updateGuardianPhone() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_guardianPhoneController.text.trim()) ==
            (userData['guardianPhone'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'guardianPhone': _guardianPhoneController.text});
        setState(() {
          userData['guardianPhone'] = _guardianPhoneController.text;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Guardian Phone Number updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating Guardian Phone Number: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // update house number
  Future<void> _updateHouseNumber() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_houseNumberController.text.trim()) ==
            (userData['houseNumber'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'houseNumber': _houseNumberController.text});
        setState(() {
          userData['houseNumber'] = _houseNumberController.text;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'House Number updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating House Number: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // update street
  Future<void> _updateStreet() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_streetController.text.trim()) ==
            (userData['street'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'street': _streetController.text});
        setState(() {
          userData['street'] = _streetController.text;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Street updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating Street: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // update barangay
  Future<void> _updateBarangay() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_barangayController.text.trim()) ==
            (userData['barangay'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'barangay': _barangayController.text});
        setState(() {
          userData['barangay'] = _barangayController.text;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Barangay updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating Barangay: $e',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // update city
  Future<void> _updateCity() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        if ((_cityController.text.trim()) == (userData['city'] ?? '').trim()) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'No changes apply.',
                  style: GoogleFonts.poppins(),
                ),
                backgroundColor: Colors.orange,
              ),
            );
          }
          return;
        }
        await _firestore
            .collection('users')
            .doc(userData['studentNumber'])
            .update({'city': _cityController.text});
        setState(() {
          userData['city'] = _cityController.text;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'City updated successfully!',
                style: GoogleFonts.poppins(),
              ),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error updating City: $e',
              style: GoogleFonts.poppins(),
            ),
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
          backgroundColor: const Color(0xFFF7F8FA),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: const Color(0xFFF7F8FA),
            leading: InkResponse(
              onTap: () async {
                await HapticFeedback.lightImpact();
                Navigator.pop(context);
              },
              child: Icon(
                HugeIcons.strokeRoundedArrowLeft02,
                color: Color(0xFF1976D2),
                size: responsive.getIconSize(30),
              ),
              radius: responsive.scaleWidth(24),
              highlightShape: BoxShape.circle,
            ),
            title: Text(
              'Profile',
              style: GoogleFonts.poppins(
                color: Color(0xFF22215B),
                fontWeight: FontWeight.bold,
                fontSize: responsive.getFontSize(18),
              ),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(responsive.getPadding(20)),
            child: Column(
              children: [
                Text(
                  "Hi, ${userData['fullName']?.split(' ')[0] ?? 'there'}!",
                  style: GoogleFonts.poppins(
                    fontSize: responsive.getFontSize(24),
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF22215B),
                  ),
                ),
                SizedBox(height: responsive.getSpacing(20)),

                if (_lastMood != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(
                        responsive.getBorderRadius(20),
                      ),
                      onTap: _onTapChangeMood,
                      child: Chip(
                        backgroundColor: const Color(0xFFE3F2FD),
                        avatar: CircleAvatar(
                          backgroundColor: Colors.white,
                          child: Text(
                            _emojiForMood(_lastMood!),
                            style: TextStyle(
                              fontSize: responsive.getFontSize(18),
                            ),
                          ),
                        ),
                        label: Text(
                          _lastMood!,
                          style: GoogleFonts.poppins(
                            color: const Color(0xFF1976D2),
                            fontWeight: FontWeight.w600,
                            fontSize: responsive.getFontSize(14),
                          ),
                        ),
                        shape: StadiumBorder(
                          side: BorderSide(color: Colors.lightBlue.shade100),
                        ),
                      ),
                    ),
                  )
                else
                  Align(
                    alignment: Alignment.centerLeft,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(
                        responsive.getBorderRadius(20),
                      ),
                      onTap: _onTapChangeMood,
                      child: Chip(
                        backgroundColor: Colors.grey.shade100,
                        label: Text(
                          'Set your mood',
                          style: GoogleFonts.poppins(
                            color: Colors.grey.shade700,
                            fontWeight: FontWeight.w500,
                            fontSize: responsive.getFontSize(14),
                          ),
                        ),
                        avatar: Icon(
                          Icons.mood,
                          color: Color(0xFF1976D2),
                          size: responsive.getIconSize(18),
                        ),
                        shape: StadiumBorder(
                          side: BorderSide(color: Colors.grey.shade300),
                        ),
                      ),
                    ),
                  ),

                SizedBox(height: responsive.getSpacing(8)),

                // Avatar section
                GestureDetector(
                  onTap: _showAvatarPicker,
                  child: Stack(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.grey[200],
                        ),
                        child: ClipOval(
                          child: Image.asset(
                            selectedAvatar,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Color(0xFF1976D2),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            HugeIcons.strokeRoundedEdit03,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // User info cards
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.08),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 8,
                    ),
                    child: Column(
                      children: [
                        _buildEditableInfoCard(
                          'Full Name',
                          _fullNameController,
                          _isEditingFullName,
                          () async {
                            if (_isEditingFullName) {
                              await _updateFullName();
                            }
                            setState(() {
                              _isEditingFullName = !_isEditingFullName;
                            });
                          },
                          icon: HugeIcons.strokeRoundedUser03,
                        ),
                        _buildDivider(),
                        _buildEqualInfoCard(
                          'Student Number',
                          userData['studentNumber'] ?? 'Loading...',
                          icon: HugeIcons.strokeRoundedIdentityCard,
                        ),
                        _buildDivider(),
                        _buildEditableDropdownTopLabelCard(
                          label: 'Course',
                          icon: HugeIcons.strokeRoundedBook02,
                          isEditing: _isEditingCourse,
                          currentValue: userData['course'],
                          items: _courses,
                          tempValue: _tempCourse,
                          onChanged: (val) => setState(() => _tempCourse = val),
                          onEdit: () async {
                            if (_isEditingCourse) {
                              await _updateCourse();
                            }
                            setState(
                              () => _isEditingCourse = !_isEditingCourse,
                            );
                          },
                        ),
                        _buildDivider(),
                        _buildEqualInfoCard(
                          'College',
                          userData['college'] ?? 'Not set',
                          icon: HugeIcons.strokeRoundedMortarboard02,
                        ),
                        _buildDivider(),
                        _buildEditableDropdownTopLabelCard(
                          label: 'Year Level',
                          icon: HugeIcons.strokeRoundedCalendar02,
                          isEditing: _isEditingYearLevel,
                          currentValue: userData['yearLevel'],
                          items: _yearLevels,
                          tempValue: _tempYearLevel,
                          onChanged:
                              (val) => setState(() => _tempYearLevel = val),
                          onEdit: () async {
                            if (_isEditingYearLevel) {
                              await _updateYearLevel();
                            }
                            setState(
                              () => _isEditingYearLevel = !_isEditingYearLevel,
                            );
                          },
                        ),
                        _buildDivider(),
                        _buildEqualInfoCard(
                          'Semester',
                          _semesterLabelFromMeta ??
                              (userData['semester'] ?? 'Not set'),
                          icon: HugeIcons.strokeRoundedCalendar02,
                        ),
                        _buildDivider(),
                        _buildEditableInfoCard(
                          'Email',
                          _emailController,
                          _isEditingEmail,
                          () async {
                            if (_isEditingEmail) {
                              await _updateEmail();
                            }
                            setState(() {
                              _isEditingEmail = !_isEditingEmail;
                            });
                          },
                          icon: HugeIcons.strokeRoundedMail01,
                        ),
                        _buildDivider(),
                        _buildEditableInfoCard(
                          'Phone Number',
                          _phoneController,
                          _isEditingPhone,
                          () async {
                            if (_isEditingPhone) {
                              await _updatePhoneNumber();
                            }
                            setState(() {
                              _isEditingPhone = !_isEditingPhone;
                            });
                          },
                          icon: HugeIcons.strokeRoundedCall02,
                        ),
                        _buildDivider(),
                        _buildEditableInfoCard(
                          'Guardian Name',
                          _guardianNameController,
                          _isEditingGuardianName,
                          () async {
                            if (_isEditingGuardianName) {
                              await _updateGuardianName();
                            }
                            setState(() {
                              _isEditingGuardianName = !_isEditingGuardianName;
                            });
                          },
                          icon: HugeIcons.strokeRoundedUser03,
                        ),
                        _buildDivider(),
                        _buildEditableInfoCard(
                          'Guardian Phone Number',
                          _guardianPhoneController,
                          _isEditingGuardianPhone,
                          () async {
                            if (_isEditingGuardianPhone) {
                              await _updateGuardianPhone();
                            }
                            setState(() {
                              _isEditingGuardianPhone =
                                  !_isEditingGuardianPhone;
                            });
                          },
                          icon: HugeIcons.strokeRoundedCall02,
                        ),
                        _buildDivider(),
                        _buildEditableInfoCard(
                          'House Number',
                          _houseNumberController,
                          _isEditingHouseNumber,
                          () async {
                            if (_isEditingHouseNumber) {
                              await _updateHouseNumber();
                            }
                            setState(() {
                              _isEditingHouseNumber = !_isEditingHouseNumber;
                            });
                          },
                          icon: HugeIcons.strokeRoundedHome09,
                        ),
                        _buildDivider(),
                        _buildEditableInfoCard(
                          'Street',
                          _streetController,
                          _isEditingStreet,
                          () async {
                            if (_isEditingStreet) {
                              await _updateStreet();
                            }
                            setState(() {
                              _isEditingStreet = !_isEditingStreet;
                            });
                          },
                          icon: HugeIcons.strokeRoundedNavigator01,
                        ),
                        _buildDivider(),
                        _buildEditableInfoCard(
                          'Barangay',
                          _barangayController,
                          _isEditingBarangay,
                          () async {
                            if (_isEditingBarangay) {
                              await _updateBarangay();
                            }
                            setState(() {
                              _isEditingBarangay = !_isEditingBarangay;
                            });
                          },
                          icon: HugeIcons.strokeRoundedCity03,
                        ),
                        _buildDivider(),
                        _buildEditableInfoCard(
                          'City',
                          _cityController,
                          _isEditingCity,
                          () async {
                            if (_isEditingCity) {
                              await _updateCity();
                            }
                            setState(() {
                              _isEditingCity = !_isEditingCity;
                            });
                          },
                          icon: HugeIcons.strokeRoundedCity02,
                        ),
                      ],
                    ),
                  ),
                ),

                const Padding(padding: EdgeInsets.only(bottom: 20)),

                //bio
                Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: BorderSide(
                      color: Color(0xFF1976D2).withOpacity(0.08),
                    ),
                  ),
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 8,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 7,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    HugeIcons.strokeRoundedInformationCircle,
                                    color: Color(0xFF1976D2),
                                    size: 22,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    'Bio',
                                    style: GoogleFonts.poppins(
                                      color: Colors.grey[600],
                                      fontSize: 16,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              IconButton(
                                icon: Icon(
                                  _isEditingBio
                                      ? HugeIcons.strokeRoundedCheckmarkCircle02
                                      : HugeIcons.strokeRoundedEdit03,
                                  size: 20,
                                  color:
                                      _isEditingBio
                                          ? Colors.green
                                          : Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  if (_isEditingBio) {
                                    await _updateBio();
                                  }
                                  setState(() {
                                    _isEditingBio = !_isEditingBio;
                                  });
                                },
                              ),
                            ],
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap:
                              !_isEditingBio
                                  ? () {
                                    setState(() {
                                      _isEditingBio = true;
                                    });
                                  }
                                  : null,
                          child: Padding(
                            padding: const EdgeInsets.only(
                              left: 7,
                              right: 7,
                              bottom: 12,
                            ),
                            child: TextField(
                              controller: _bioController,
                              style: GoogleFonts.poppins(fontSize: 16),
                              maxLines: 3,
                              enabled: _isEditingBio,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) async {
                                if (_isEditingBio) {
                                  await _updateBio();
                                  if (mounted) {
                                    setState(() => _isEditingBio = false);
                                  }
                                }
                              },
                              decoration: InputDecoration(
                                hintText: 'Write something about yourself...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: Colors.grey[300]!,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color:
                                        _isEditingBio
                                            ? Colors.blue
                                            : Colors.grey[300]!,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Colors.blue,
                                  ),
                                ),
                                disabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: Colors.grey[300]!,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.all(12),
                                filled: !_isEditingBio,
                                fillColor:
                                    _isEditingBio
                                        ? Colors.white
                                        : Colors.grey[50],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }

  Future<void> _onTapChangeMood() async {
    try {
      final selectedMood = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => const MoodChecker(),
      );
      if (selectedMood == null) return;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastMoodSelection', selectedMood);
      if (!mounted) return;
      setState(() => _lastMood = selectedMood);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Mood saved: $selectedMood',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.green,
        ),
      );
    } catch (_) {}
  }

  String _emojiForMood(String mood) {
    switch (mood) {
      case 'Happy':
        return '😊';
      case 'Sad':
        return '😔';
      case 'Tired':
        return '😴';
      case 'Excited':
        return '😃';
      case 'Calm':
        return '😌';
      case 'Stressed':
        return '😢';
      default:
        return '🙂';
    }
  }

  Widget _buildEqualInfoCard(String label, String value, {IconData? icon}) {
    final bool isTopLabelCard = [
      'Student Number',
      'Course',
      'College',
      'Year Level',
      'Semester',
    ].contains(label);
    if (isTopLabelCard) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.grey[600],
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, color: Color(0xFF1976D2), size: 22),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: Text(
                    value,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.left,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[
            Icon(icon, color: Color(0xFF1976D2), size: 22),
            const SizedBox(width: 12),
          ],
          Text(
            label,
            style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 16),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.right,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableDropdownTopLabelCard({
    required String label,
    required IconData icon,
    required bool isEditing,
    required String? currentValue,
    required List<String> items,
    required String? tempValue,
    required ValueChanged<String?> onChanged,
    required VoidCallback onEdit,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: !isEditing ? onEdit : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(icon, color: const Color(0xFF1976D2), size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: GoogleFonts.poppins(
                      color: Colors.grey[600],
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    isEditing
                        ? HugeIcons.strokeRoundedCheckmarkCircle02
                        : HugeIcons.strokeRoundedEdit03,
                    size: 20,
                    color: isEditing ? Colors.green : const Color(0xFF1976D2),
                  ),
                  onPressed: onEdit,
                ),
              ],
            ),
            const SizedBox(height: 2),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder:
                  (child, anim) => FadeTransition(
                    opacity: anim,
                    child: SizeTransition(
                      sizeFactor: anim,
                      axisAlignment: -1,
                      child: child,
                    ),
                  ),
              child:
                  isEditing
                      ? DropdownButtonHideUnderline(
                        key: const ValueKey('editing'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.grey.shade300),
                            color: Colors.white,
                          ),
                          child: DropdownButton<String>(
                            isExpanded: true,
                            value: tempValue ?? currentValue,
                            icon: const Icon(Icons.arrow_drop_down),
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                            onChanged: onChanged,
                            items:
                                items
                                    .map(
                                      (e) => DropdownMenuItem<String>(
                                        value: e,
                                        child: Text(
                                          e,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                          ),
                        ),
                      )
                      : Padding(
                        key: const ValueKey('view'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 4,
                          vertical: 4,
                        ),
                        child: Text(
                          currentValue ?? 'Not set',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Divider(height: 1, thickness: 1, color: Colors.grey[300]);
  }

  Widget _buildEditableInfoCard(
    String label,
    TextEditingController controller,
    bool isEditing,
    VoidCallback onEdit, {
    IconData? icon,
  }) {
    final isFullNameCard =
        icon == HugeIcons.strokeRoundedUser03 &&
        (label == 'Full Name' || label == 'Guardian Name');
    final isEmailCard =
        icon == HugeIcons.strokeRoundedMail01 && label == 'Email';
    final isPhoneCard = label.toLowerCase().contains('phone');
    final isAddressCard =
        label == 'House Number' ||
        label == 'Street' ||
        label == 'Barangay' ||
        label == 'City';
    if (isFullNameCard || isEmailCard || isPhoneCard || isAddressCard) {
      return InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: !isEditing ? onEdit : null,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.08),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.poppins(
                  color: Colors.grey[600],
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (icon != null) ...[
                    Icon(icon, color: Color(0xFF1976D2), size: 22),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child:
                        isEditing
                            ? TextField(
                              controller: controller,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              keyboardType:
                                  isPhoneCard
                                      ? TextInputType.phone
                                      : TextInputType.text,
                              inputFormatters:
                                  isPhoneCard
                                      ? [
                                        PhilippinesPhoneFormatter(
                                          maxDigits: 10,
                                        ),
                                      ]
                                      : null,
                              decoration: InputDecoration(
                                isDense: true,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                  horizontal: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: BorderSide(
                                    color: Colors.grey[300]!,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                  borderSide: const BorderSide(
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                            )
                            : Text(
                              controller.text,
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              textAlign: TextAlign.left,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                  ),
                  IconButton(
                    icon: Icon(
                      isEditing
                          ? HugeIcons.strokeRoundedCheckmarkCircle02
                          : HugeIcons.strokeRoundedEdit03,
                      size: 20,
                      color: isEditing ? Colors.green : Color(0xFF1976D2),
                    ),
                    onPressed: onEdit,
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    }
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: !isEditing ? onEdit : null,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.08),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, color: Color(0xFF1976D2), size: 22),
              const SizedBox(width: 12),
            ],
            Text(
              label,
              style: GoogleFonts.poppins(color: Colors.grey[600], fontSize: 16),
            ),
            const SizedBox(width: 20),
            Expanded(
              child:
                  isEditing
                      ? TextField(
                        controller: controller,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 8,
                            horizontal: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: Colors.blue),
                          ),
                        ),
                      )
                      : Text(
                        controller.text,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.right,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                      ),
            ),
            IconButton(
              icon: Icon(
                isEditing
                    ? HugeIcons.strokeRoundedCheckmarkCircle02
                    : HugeIcons.strokeRoundedEdit03,
                size: 20,
                color: isEditing ? Colors.green : Color(0xFF1976D2),
              ),
              onPressed: onEdit,
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _metadataSubscription?.cancel();
    _connectivitySubscription.cancel();
    _bioController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _guardianNameController.dispose();
    _guardianPhoneController.dispose();
    _houseNumberController.dispose();
    _streetController.dispose();
    _barangayController.dispose();
    _cityController.dispose();
    super.dispose();
  }
}

class PhilippinesPhoneFormatter extends TextInputFormatter {
  final int maxDigits;

  PhilippinesPhoneFormatter({this.maxDigits = 10});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String digitsOnly = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.startsWith('63')) {
      digitsOnly = digitsOnly.substring(2);
    }

    if (digitsOnly.startsWith('0')) {
      digitsOnly = digitsOnly.substring(1);
    }
    if (digitsOnly.length > maxDigits) {
      digitsOnly = digitsOnly.substring(0, maxDigits);
    }

    final String newText = '+63$digitsOnly';

    return TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(offset: newText.length),
      composing: TextRange.empty,
    );
  }
}
