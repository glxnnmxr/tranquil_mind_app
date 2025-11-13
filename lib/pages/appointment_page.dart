import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'appointment_history_page.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class AppointmentPage extends StatefulWidget {
  const AppointmentPage({Key? key}) : super(key: key);

  @override
  State<AppointmentPage> createState() => _AppointmentPageState();
}

class _AppointmentPageState extends State<AppointmentPage> {
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  final TextEditingController _reasonController = TextEditingController();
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
    _reasonController.dispose();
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

  Future<String> _getUsersCollectionFullNameExact() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return '';
    try {
      final email = user.email;
      if (email == null || email.trim().isEmpty) return '';
      final q =
          await FirebaseFirestore.instance
              .collection('users')
              .where('email', isEqualTo: email)
              .limit(1)
              .get();
      if (q.docs.isEmpty) return '';
      final data = q.docs.first.data();
      final v = data['fullName'];
      if (v == null) return '';
      final s = v.toString().trim();
      return s;
    } catch (e) {
      debugPrint('Failed to fetch users.fullName: $e');
      return '';
    }
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _selectedDate ?? now;

    DateTime temp = initial;
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: StatefulBuilder(
            builder: (context, setSheetState) {
              return SafeArea(
                top: false,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      child: Row(
                        children: [
                          Text(
                            'Pick a date',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: 16,
                              color: const Color(0xFF22215B),
                            ),
                          ),
                          const Spacer(),
                          if (_selectedDate != null)
                            TextButton(
                              onPressed: () {
                                Navigator.pop(context, null);
                              },
                              child: Text(
                                'Clear',
                                style: GoogleFonts.poppins(color: Colors.red),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Divider(height: 1, color: Colors.grey.withOpacity(0.2)),
                    CalendarDatePicker(
                      initialDate: initial.isBefore(now) ? now : initial,
                      firstDate: DateTime(now.year, now.month, now.day),
                      lastDate: DateTime(now.year + 2),
                      onDateChanged: (d) {
                        setSheetState(() => temp = d);
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      child: SizedBox(
                        height: 44,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1976D2),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          onPressed: () => Navigator.pop(context, temp),
                          child: Text(
                            'Done',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    } else if (_selectedDate != null && picked == null) {
      setState(() => _selectedDate = null);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
      builder:
          (context, child) => Theme(
            data: Theme.of(context).copyWith(
              colorScheme: ColorScheme.light(
                primary: Color(0xFF1976D2),
                onPrimary: Colors.white,
                surface: Colors.white,
                onSurface: Color(0xFF22215B),
              ),
            ),
            child: child!,
          ),
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _confirmAppointment() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final existing =
        await FirebaseFirestore.instance
            .collection('appointments')
            .where('userId', isEqualTo: user.uid)
            .where('status', isEqualTo: 'onProcess')
            .get();

    if (existing.docs.isNotEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Only one appointment at a time is allowed. Please complete or cancel your current appointment before booking a new one.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Color(0xFF1976D2),
          ),
        );
      }
      return;
    }

    if (_selectedDate == null ||
        _selectedTime == null ||
        _reasonController.text.trim().isEmpty) {
      showDialog(
        context: context,
        builder:
            (context) => AlertDialog(
              title: Text(
                'Incomplete',
                style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              ),
              content: Text(
                'Please select date, time, and enter a reason.',
                style: GoogleFonts.poppins(),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('OK', style: GoogleFonts.poppins()),
                ),
              ],
            ),
      );
      return;
    }
    final dateStr =
        '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}';
    final timeStr = _selectedTime!.format(context);
    final reason = _reasonController.text.trim();
    final name = (await _getUsersCollectionFullNameExact()).trim();
    await FirebaseFirestore.instance.collection('appointments').add({
      'userId': user.uid,
      'fullName': name,
      'date': dateStr,
      'time': timeStr,
      'reason': reason,
      'status': 'onProcess',
      'createdAt': FieldValue.serverTimestamp(),
      'isDone': false,
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: Color(0xFFF7F8FA),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              'Appointment Confirmed',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1976D2),
                fontSize: 20,
              ),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Date: $dateStr', style: GoogleFonts.poppins()),
                Text('Time: $timeStr', style: GoogleFonts.poppins()),
                Text('Reason: $reason', style: GoogleFonts.poppins()),
                const SizedBox(height: 16),
                Text(
                  'Please wait for the approval from the sub-admin.',
                  style: GoogleFonts.poppins(
                    fontStyle: FontStyle.italic,
                    color: Colors.blueGrey,
                  ),
                ),
              ],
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
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'OK',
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

  Future<void> _markAppointmentDone(String docId) async {
    await FirebaseFirestore.instance
        .collection('appointments')
        .doc(docId)
        .update({'isDone': true});
  }

  Future<void> _cancelAppointment(String docId) async {
    await FirebaseFirestore.instance
        .collection('appointments')
        .doc(docId)
        .update({'status': 'cancelled', 'isDone': true});
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            title: Text(
              'Appointment',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF22215B),
                fontSize: responsive.getFontSize(20),
              ),
            ),
            backgroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Color(0xFF1976D2)),
            elevation: 0,
            centerTitle: false,
            leading: IconButton(
              icon: Icon(
                HugeIcons.strokeRoundedArrowLeft02,
                color: Color(0xFF1976D2),
                size: responsive.getIconSize(30),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: Icon(
                  HugeIcons.strokeRoundedTransactionHistory,
                  color: Color(0xFF1976D2),
                ),
                iconSize: responsive.getIconSize(30),
                tooltip: 'Appointment History',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => AppointmentHistoryPage(),
                    ),
                  );
                },
              ),
            ],
          ),
          resizeToAvoidBottomInset: true,
          body: SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(responsive.getPadding(24.0)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Date',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: responsive.getFontSize(16),
                      color: Color(0xFF1976D2),
                    ),
                  ),
                  SizedBox(height: responsive.getSpacing(8)),
                  _SelectionTile(
                    icon: Icons.calendar_today_rounded,
                    label: 'Date',
                    value:
                        _selectedDate == null
                            ? 'Choose a date'
                            : '${_selectedDate!.year}-${_selectedDate!.month.toString().padLeft(2, '0')}-${_selectedDate!.day.toString().padLeft(2, '0')}',
                    onTap: _pickDate,
                    onClear:
                        _selectedDate != null
                            ? () => setState(() => _selectedDate = null)
                            : null,
                  ),
                  SizedBox(height: responsive.getSpacing(10)),
                  _QuickDateChips(
                    selectedDate: _selectedDate,
                    onSelected: (d) => setState(() => _selectedDate = d),
                  ),
                  SizedBox(height: responsive.getSpacing(22)),
                  Text(
                    'Select Time',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _SelectionTile(
                    icon: Icons.access_time_rounded,
                    label: 'Time',
                    value:
                        _selectedTime == null
                            ? 'Choose a time'
                            : _selectedTime!.format(context),
                    onTap: _pickTime,
                    onClear:
                        _selectedTime != null
                            ? () => setState(() => _selectedTime = null)
                            : null,
                  ),
                  const SizedBox(height: 10),
                  _QuickTimeChips(
                    selectedDate: _selectedDate,
                    selectedTime: _selectedTime,
                    onSelected: (t) => setState(() => _selectedTime = t),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'Reason',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _reasonController,
                    minLines: 2,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: 'Enter the reason for your appointment',
                      hintStyle: GoogleFonts.poppins(color: Colors.grey[500]),
                      filled: true,
                      fillColor: Color(0xFFF7F8FA),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: Color(0xFF1976D2).withOpacity(0.18),
                          width: 1.2,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: Color(0xFF1976D2).withOpacity(0.18),
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(
                          color: Color(0xFF1976D2),
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                    ),
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      color: Color(0xFF22215B),
                    ),
                  ),
                  const SizedBox(height: 24),
                  _buildLatestAppointmentStatus(),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _confirmAppointment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF1976D2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Confirm',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ),
            ),
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }

  Widget _buildLatestAppointmentStatus() {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return SizedBox.shrink();

    return StreamBuilder<QuerySnapshot>(
      stream:
          FirebaseFirestore.instance
              .collection('appointments')
              .where('userId', isEqualTo: user.uid)
              .where('isDone', isEqualTo: false)
              .orderBy('createdAt', descending: true)
              .limit(1)
              .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          print('Firestore StreamBuilder error: ${snapshot.error}');
          return Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.red.withOpacity(0.18),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.red.withOpacity(0.08),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: Colors.red),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Error loading appointment.',
                    style: GoogleFonts.poppins(
                      color: Colors.red,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Container(
            margin: const EdgeInsets.only(top: 8),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: Colors.grey.withOpacity(0.18),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.08),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.grey),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'No consultation today.',
                    style: GoogleFonts.poppins(
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        final doc = snapshot.data!.docs.first;
        final appt = doc.data() as Map<String, dynamic>;
        final status = (appt['status'] ?? 'onProcess').toString();
        final studentStatus = (appt['studentStatus'] ?? '').toString();
        final studentStatusLower = studentStatus.toLowerCase().trim();
        final isDone = appt['isDone'] ?? false;
        Color statusColor;
        IconData statusIcon;
        String statusText;
        String statusChipText;
        if (status == 'onProcess') {
          statusColor = Colors.orange;
          statusIcon = Icons.info;
          statusText = 'Waiting for approval from the sub-admin...';
          statusChipText = 'Pending Approval';
        } else if (status == 'approved' || status == 'accepted') {
          statusColor = Colors.green;
          statusIcon = Icons.check_circle_outline;
          statusText = 'Your appointment is approved!';
          statusChipText = 'Accepted';
        } else if (status == 'rejected') {
          statusColor = Colors.red;
          statusIcon = Icons.cancel_outlined;
          statusText = 'Your appointment was rejected.';
          statusChipText = 'Rejected';
        } else {
          statusColor = Colors.blueGrey;
          statusIcon = Icons.info_outline;
          statusText = 'Status: $status';
          statusChipText = status.toString().isEmpty ? 'Unknown' : status;
        }

        String? secondaryStatusText;
        Color? studentStatusColor;
        String? studentStatusChipText;

        if (studentStatusLower == 'rescheduled') {
          studentStatusColor = Colors.deepOrange;
          studentStatusChipText = 'Rescheduled';
          secondaryStatusText =
              'This appointment was rescheduled. Please review the updated schedule.';
        } else if (studentStatusLower == 'referred') {
          studentStatusColor = const Color(0xFF1565C0);
          studentStatusChipText = 'Referred';
          final referralAddress =
              (appt['referralAddress'] ?? '').toString().trim();
          if (referralAddress.isNotEmpty) {
            secondaryStatusText =
                'You will be referred to another clinic location at: $referralAddress';
          } else {
            secondaryStatusText = 'Await further instructions.';
          }
        }

        Widget statusChip(String text, Color color) {
          return Chip(
            label: Text(
              text,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
            backgroundColor: color.withOpacity(0.12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: color.withOpacity(0.3)),
            ),
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            visualDensity: VisualDensity.compact,
          );
        }

        final chipWidgets = <Widget>[statusChip(statusChipText, statusColor)];
        if (studentStatusColor != null && studentStatusChipText != null) {
          chipWidgets.add(
            statusChip(studentStatusChipText, studentStatusColor),
          );
        }
        print('Appointment status: ' + status.toString());
        return Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: statusColor.withOpacity(0.18),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: statusColor.withOpacity(0.08),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Your Latest Appointment',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1976D2),
                  fontSize: 16,
                ),
              ),
              if (chipWidgets.isNotEmpty) ...[
                const SizedBox(height: 6),
                Wrap(spacing: 6, runSpacing: 6, children: chipWidgets),
              ],
              if (secondaryStatusText != null) ...[
                const SizedBox(height: 6),
                Text(
                  secondaryStatusText,
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Builder(
                builder: (context) {
                  final email = FirebaseAuth.instance.currentUser?.email;
                  if (email == null || email.trim().isEmpty) {
                    final fallback = (appt['fullName'] ?? '').toString().trim();
                    return Text(
                      'Full Name: ${fallback.isEmpty ? '—' : fallback}',
                      style: GoogleFonts.poppins(),
                    );
                  }
                  return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                    stream:
                        FirebaseFirestore.instance
                            .collection('users')
                            .where('email', isEqualTo: email)
                            .limit(1)
                            .snapshots(),
                    builder: (context, userSnap) {
                      String fullName = '';
                      if (userSnap.hasError) {
                        debugPrint('users stream error: ${userSnap.error}');
                      }
                      if (userSnap.hasData && userSnap.data!.docs.isNotEmpty) {
                        final m = userSnap.data!.docs.first.data();
                        fullName = (m['fullName'] ?? '').toString().trim();
                      }
                      if (fullName.isEmpty) {
                        fullName = (appt['fullName'] ?? '').toString().trim();
                      }
                      if (fullName.isEmpty) fullName = '—';

                      return Text(
                        'Full Name: $fullName',
                        style: GoogleFonts.poppins(),
                      );
                    },
                  );
                },
              ),
              Text(
                'Date:  \t${appt['date'] ?? ''}',
                style: GoogleFonts.poppins(),
              ),
              Text(
                'Time:  \t${_formatAppointmentTime(appt['time'])}',
                style: GoogleFonts.poppins(),
              ),
              Text(
                'Reason: ${appt['reason'] ?? ''}',
                style: GoogleFonts.poppins(),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(statusIcon, color: statusColor),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      statusText,
                      style: GoogleFonts.poppins(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (status == 'onProcess')
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: ElevatedButton(
                        onPressed: () => _cancelAppointment(doc.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Cancel',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  if ((status == 'approved' || status == 'accepted') && !isDone)
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0),
                      child: ElevatedButton(
                        onPressed: () => _markAppointmentDone(doc.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF1976D2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          'Done',
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatAppointmentTime(dynamic value) {
    if (value == null) return '—';
    final raw = value.toString().trim();
    if (raw.isEmpty) return '—';

    final displayFormat = DateFormat('h:mm a');
    final patterns = <DateFormat>[
      DateFormat('h:mm a'),
      DateFormat('hh:mm a'),
      DateFormat('H:mm'),
      DateFormat('HH:mm'),
    ];

    for (final pattern in patterns) {
      try {
        final parsed = pattern.parseStrict(raw);
        return displayFormat.format(parsed);
      } catch (_) {}
    }

    final match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)$',
      caseSensitive: false,
    ).firstMatch(raw);
    if (match != null) {
      final hour = int.tryParse(match.group(1)!);
      final minute = int.tryParse(match.group(2)!);
      final suffix = match.group(3)!.toUpperCase();
      if (hour != null && minute != null) {
        var h = hour;
        if (suffix == 'PM' && h < 12) h += 12;
        if (suffix == 'AM' && h == 12) h = 0;
        final parsed = DateTime(1970, 1, 1, h, minute);
        return displayFormat.format(parsed);
      }
    }

    return raw;
  }
}

class _SelectionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  const _SelectionTile({
    Key? key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    this.onClear,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final hasValue =
        value.trim().isNotEmpty && !value.toLowerCase().contains('choose');
    return Material(
      color: const Color(0xFFF7F8FA),
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 18),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF1976D2)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: const Color(0xFF22215B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (onClear != null && hasValue)
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: IconButton(
                    tooltip: 'Clear',
                    icon: const Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: Colors.redAccent,
                    ),
                    onPressed: onClear,
                  ),
                ),
              const Icon(Icons.chevron_right, color: Color(0xFF1976D2)),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickDateChips extends StatelessWidget {
  final DateTime? selectedDate;
  final ValueChanged<DateTime> onSelected;

  const _QuickDateChips({
    Key? key,
    required this.selectedDate,
    required this.onSelected,
  }) : super(key: key);

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _labelFor(DateTime d) {
    final now = DateTime.now();
    if (_isSameDay(d, DateTime(now.year, now.month, now.day))) return 'Today';
    if (_isSameDay(d, DateTime(now.year, now.month, now.day + 1)))
      return 'Tomorrow';
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}'
        .replaceAll('--', '-');
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final nextWeek = today.add(const Duration(days: 7));
    final dates = <DateTime>[today, tomorrow, nextWeek];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          dates.map((d) {
            final sel = selectedDate != null && _isSameDay(selectedDate!, d);
            return ChoiceChip(
              selected: sel,
              onSelected: (_) => onSelected(d),
              label: Text(
                _labelFor(d),
                style: GoogleFonts.poppins(
                  fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              selectedColor: const Color(0xFF1976D2).withOpacity(0.12),
              labelStyle: GoogleFonts.poppins(
                color: sel ? const Color(0xFF1976D2) : const Color(0xFF22215B),
              ),
              backgroundColor: const Color(0xFFF7F8FA),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: const Color(0xFF1976D2).withOpacity(0.18),
                ),
              ),
            );
          }).toList(),
    );
  }
}

class _QuickTimeChips extends StatelessWidget {
  final DateTime? selectedDate;
  final TimeOfDay? selectedTime;
  final ValueChanged<TimeOfDay> onSelected;

  const _QuickTimeChips({
    Key? key,
    required this.selectedDate,
    required this.selectedTime,
    required this.onSelected,
  }) : super(key: key);

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  int _toMinutes(TimeOfDay t) => t.hour * 60 + t.minute;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final times = <TimeOfDay>[
      const TimeOfDay(hour: 9, minute: 0),
      const TimeOfDay(hour: 10, minute: 0),
      const TimeOfDay(hour: 11, minute: 0),
      const TimeOfDay(hour: 13, minute: 0),
      const TimeOfDay(hour: 14, minute: 0),
      const TimeOfDay(hour: 15, minute: 0),
    ];

    final nowMins = now.hour * 60 + now.minute;
    final isToday = selectedDate != null && _isSameDay(selectedDate!, today);

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children:
          times.map((t) {
            final sel =
                selectedTime != null &&
                _toMinutes(selectedTime!) == _toMinutes(t);
            final disabled = isToday && _toMinutes(t) <= nowMins;

            return ChoiceChip(
              selected: sel,
              onSelected: disabled ? null : (_) => onSelected(t),
              label: Text(
                t.format(context),
                style: GoogleFonts.poppins(
                  fontWeight: sel ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
              selectedColor: const Color(0xFF1976D2).withOpacity(0.12),
              labelStyle: GoogleFonts.poppins(
                color:
                    disabled
                        ? Colors.grey
                        : sel
                        ? const Color(0xFF1976D2)
                        : const Color(0xFF22215B),
              ),
              backgroundColor:
                  disabled
                      ? Colors.grey.withOpacity(0.12)
                      : const Color(0xFFF7F8FA),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: const Color(0xFF1976D2).withOpacity(0.18),
                ),
              ),
            );
          }).toList(),
    );
  }
}
