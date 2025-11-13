import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:intl/intl.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

String _normalizeStatus(Map<String, dynamic> data) {
  final raw = (data['status'] ?? '').toString().toLowerCase().trim();
  final student = (data['studentStatus'] ?? '').toString().toLowerCase().trim();
  final isDone = data['isDone'] == true;

  if (isDone || raw == 'done' || student == 'completed') return 'completed';
  if (raw == 'accepted' || raw == 'approved') return 'accepted';
  if (raw == 'declined' || raw == 'rejected') return 'declined';
  if (raw == 'cancelled' || raw == 'canceled') return 'cancelled';
  if (raw == 'pending' || raw == 'onprocess') return 'onProcess';
  return raw.isEmpty ? 'onProcess' : raw;
}

Color _statusColorNormalized(String status) {
  switch (status) {
    case 'accepted':
      return Colors.green;
    case 'completed':
      return Colors.green;
    case 'cancelled':
      return Colors.grey;
    case 'declined':
      return Colors.red;
    case 'onProcess':
    default:
      return Colors.orange;
  }
}

String _statusTextNormalized(String status) {
  switch (status) {
    case 'accepted':
      return 'Accepted';
    case 'completed':
      return 'Completed';
    case 'cancelled':
      return 'Cancelled';
    case 'declined':
      return 'Declined';
    case 'onProcess':
    default:
      return 'onProcess';
  }
}

class AppointmentHistoryPage extends StatefulWidget {
  @override
  _AppointmentHistoryPageState createState() => _AppointmentHistoryPageState();
}

class _AppointmentHistoryPageState extends State<AppointmentHistoryPage> {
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
    final responsive = context.responsive;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return Stack(
        children: [
          Scaffold(
            appBar: AppBar(
              title: Text(
                'Appointment History',
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(18),
                ),
              ),
            ),
            body: Center(
              child: Text(
                'Not logged in',
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(16),
                ),
              ),
            ),
          ),
          NoInternetOverlay(show: !_hasInternet),
        ],
      );
    }
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            iconTheme: IconThemeData(color: Color(0xFF1976D2)),
            leading: IconButton(
              icon: Icon(
                HugeIcons.strokeRoundedArrowLeft02,
                color: Color(0xFF1976D2),
                size: responsive.getIconSize(30),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Appointment History',
              style: GoogleFonts.poppins(
                color: const Color(0xFF22215B),
                fontWeight: FontWeight.bold,
                fontSize: responsive.getFontSize(20),
              ),
            ),
            centerTitle: true,
          ),
          backgroundColor: Colors.white,
          body: StreamBuilder<QuerySnapshot>(
            stream:
                FirebaseFirestore.instance
                    .collection('appointments')
                    .where('userId', isEqualTo: user.uid)
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              }
              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Text(
                    'No appointment history.',
                    style: GoogleFonts.poppins(),
                  ),
                );
              }
              final docs = snapshot.data!.docs;
              return ListView.separated(
                padding: const EdgeInsets.all(24),
                itemCount: docs.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, i) {
                  final appt = docs[i].data() as Map<String, dynamic>;
                  final docId = docs[i].id;
                  final normalized = _normalizeStatus(appt);
                  final fullName =
                      (appt['fullName'] ?? appt['userName'] ?? '').toString();
                  final studentStatus =
                      (appt['studentStatus'] ?? '').toString();
                  final statusColor = _statusColorNormalized(normalized);
                  final statusText = _statusTextNormalized(normalized);

                  Widget card = _AnimatedTapCard(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder:
                            (context) =>
                                AppointmentDetailModal(appointment: appt),
                      );
                    },
                    child: Container(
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
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.person,
                                          color: Color(0xFF1976D2),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Name: ' + fullName,
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Color(0xFF22215B),
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.event,
                                          color: Color(0xFF1976D2),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Date: ${appt['date'] ?? ''}',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Color(0xFF22215B),
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.access_time,
                                          color: Color(0xFF1976D2),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            'Time: ${appt['time'] ?? ''}',
                                            style: GoogleFonts.poppins(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                              color: Color(0xFF22215B),
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Flexible(
                                flex: 0,
                                child: Container(
                                  constraints: BoxConstraints(maxWidth: 100),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    statusText,
                                    style: GoogleFonts.poppins(
                                      color: statusColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Reason:',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          Text(
                            appt['reason'] ?? '',
                            style: GoogleFonts.poppins(),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Color(0xFF1976D2),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Status: ' +
                                      (appt['status']?.toString() ?? ''),
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Color(0xFF22215B),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(
                                Icons.verified_outlined,
                                color: Color(0xFF1976D2),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Student Status: ' + studentStatus,
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Color(0xFF22215B),
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );

                  if (normalized == 'accepted' ||
                      normalized == 'declined' ||
                      normalized == 'cancelled' ||
                      normalized == 'completed') {
                    return Dismissible(
                      key: ValueKey(docId),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        color: Colors.red,
                        child: Icon(
                          Icons.delete,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      confirmDismiss: (direction) async {
                        return await showDialog<bool>(
                              context: context,
                              builder:
                                  (context) => AlertDialog(
                                    backgroundColor: Color(0xFFF7F8FA),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    title: Text(
                                      'Delete Appointment',
                                      style: GoogleFonts.poppins(
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1976D2),
                                        fontSize: 20,
                                      ),
                                    ),
                                    content: Text(
                                      'Are you sure you want to delete this appointment? This action cannot be undone.',
                                      style: GoogleFonts.poppins(
                                        color: Colors.grey[800],
                                        fontSize: 15,
                                      ),
                                    ),
                                    actions: [
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          backgroundColor: Colors.grey,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                        ),
                                        onPressed:
                                            () => Navigator.of(
                                              context,
                                            ).pop(false),
                                        child: Text(
                                          'Cancel',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          backgroundColor: Colors.red,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 8,
                                          ),
                                        ),
                                        onPressed:
                                            () =>
                                                Navigator.of(context).pop(true),
                                        child: Text(
                                          'Delete',
                                          style: GoogleFonts.poppins(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                            ) ??
                            false;
                      },
                      onDismissed: (direction) async {
                        await FirebaseFirestore.instance
                            .collection('appointments')
                            .doc(docId)
                            .delete();
                      },
                      child: card,
                    );
                  } else {
                    return card;
                  }
                },
              );
            },
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }
}

class AppointmentDetailPage extends StatelessWidget {
  final Map<String, dynamic> appointment;
  const AppointmentDetailPage({Key? key, required this.appointment})
    : super(key: key);

  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
      case 'approved':
        return Colors.green;
      case 'completed':
        return Colors.green;
      case 'declined':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      case 'onProcess':
      default:
        return Colors.orange;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'accepted':
      case 'approved':
        return 'Accepted';
      case 'completed':
        return 'Completed';
      case 'declined':
        return 'Declined';
      case 'cancelled':
        return 'Cancelled';
      case 'onProcess':
      default:
        return 'onProcess';
    }
  }

  @override
  Widget build(BuildContext context) {
    String? formattedCreatedAt;
    final ts = appointment['createdAt'];
    if (ts != null) {
      DateTime? dt;
      if (ts is Timestamp) {
        dt = ts.toDate();
      } else if (ts is DateTime) {
        dt = ts;
      } else if (ts is String) {
        dt = DateTime.tryParse(ts);
      }
      formattedCreatedAt =
          dt != null
              ? DateFormat('yyyy-MM-dd HH:mm').format(dt)
              : ts.toString();
    }

    final normalized = _normalizeStatus(appointment);
    final statusColor = _statusColor(normalized);
    final statusText = _statusText(normalized);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF1976D2)),
        title: Text(
          'Appointment Details',
          style: GoogleFonts.poppins(
            color: const Color(0xFF22215B),
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
      ),
      backgroundColor: const Color(0xFFF7F8FA),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          child: Card(
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.person, color: Color(0xFF1976D2)),
                      const SizedBox(width: 10),
                      Text(
                        (appointment['fullName'] ??
                                appointment['userName'] ??
                                '')
                            .toString(),
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          color: const Color(0xFF22215B),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.event, color: Color(0xFF1976D2)),
                      const SizedBox(width: 10),
                      Text(
                        'Date:',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1976D2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        appointment['date'] ?? '',
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.access_time, color: Color(0xFF1976D2)),
                      const SizedBox(width: 10),
                      Text(
                        'Time:',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1976D2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        appointment['time'] ?? '',
                        style: GoogleFonts.poppins(fontSize: 16),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.info_outline, color: statusColor),
                      const SizedBox(width: 10),
                      Text(
                        'Status:',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          statusText,
                          style: GoogleFonts.poppins(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(),
                  const SizedBox(height: 10),
                  Text(
                    'Reason',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF1976D2),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    appointment['reason'] ?? '',
                    style: GoogleFonts.poppins(fontSize: 16),
                  ),
                  if (formattedCreatedAt != null) ...[
                    const SizedBox(height: 18),
                    const Divider(),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today,
                          color: Color(0xFF1976D2),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Created At:',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1976D2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formattedCreatedAt,
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedTapCard extends StatefulWidget {
  final Widget child;
  final VoidCallback onTap;
  const _AnimatedTapCard({required this.child, required this.onTap});

  @override
  State<_AnimatedTapCard> createState() => _AnimatedTapCardState();
}

class _AnimatedTapCardState extends State<_AnimatedTapCard>
    with SingleTickerProviderStateMixin {
  double _scale = 1.0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 80),
      lowerBound: 0.95,
      upperBound: 1.0,
      value: 1.0,
    );
    _controller.addListener(() {
      setState(() {
        _scale = _controller.value;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    _controller.reverse();
  }

  void _onTapUp(TapUpDetails details) {
    _controller.forward();
  }

  void _onTapCancel() {
    _controller.forward();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: widget.onTap,
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 80),
          child: widget.child,
        ),
      ),
    );
  }
}

class AppointmentDetailModal extends StatelessWidget {
  final Map<String, dynamic> appointment;
  const AppointmentDetailModal({Key? key, required this.appointment})
    : super(key: key);

  Color _statusColor(String status) {
    switch (status) {
      case 'accepted':
      case 'approved':
        return Colors.green;
      case 'completed':
        return Colors.green;
      case 'declined':
        return Colors.red;
      case 'cancelled':
        return Colors.grey;
      case 'onProcess':
      default:
        return Colors.orange;
    }
  }

  String _statusText(String status) {
    switch (status) {
      case 'accepted':
      case 'approved':
        return 'Accepted';
      case 'completed':
        return 'Completed';
      case 'declined':
        return 'Declined';
      case 'cancelled':
        return 'Cancelled';
      case 'onProcess':
      default:
        return 'onProcess';
    }
  }

  @override
  Widget build(BuildContext context) {
    String? formattedCreatedAt;
    if (appointment['createdAt'] != null) {
      var ts = appointment['createdAt'];
      DateTime? dt;
      if (ts is Timestamp) {
        dt = ts.toDate();
      } else if (ts is DateTime) {
        dt = ts;
      } else if (ts is String) {
        dt = DateTime.tryParse(ts);
      }
      if (dt != null) {
        formattedCreatedAt = DateFormat('yyyy-MM-dd HH:mm').format(dt);
      } else {
        formattedCreatedAt = appointment['createdAt'].toString();
      }
    }
    final normalized = _normalizeStatus(appointment);
    final statusColor = _statusColor(normalized);
    final statusText = _statusText(normalized);
    return DraggableScrollableSheet(
      initialChildSize: 0.55,
      minChildSize: 0.4,
      maxChildSize: 0.85,
      expand: false,
      builder:
          (context, scrollController) => Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 16,
                  offset: Offset(0, -4),
                ),
              ],
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: SingleChildScrollView(
              controller: scrollController,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.person, color: Color(0xFF1976D2)),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          (appointment['fullName'] ??
                                  appointment['userName'] ??
                                  '')
                              .toString(),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                            color: Color(0xFF22215B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.event, color: Color(0xFF1976D2)),
                      const SizedBox(width: 10),
                      Text(
                        'Date:',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1976D2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          appointment['date'] ?? '',
                          style: GoogleFonts.poppins(fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.access_time, color: Color(0xFF1976D2)),
                      const SizedBox(width: 10),
                      Text(
                        'Time:',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF1976D2),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          appointment['time'] ?? '',
                          style: GoogleFonts.poppins(fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 10,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Icon(Icons.info_outline, color: statusColor),
                      Text(
                        'Status:',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          statusText,
                          style: GoogleFonts.poppins(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Divider(),
                  const SizedBox(height: 10),
                  Text(
                    'Reason',
                    style: GoogleFonts.poppins(
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1976D2),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    appointment['reason'] ?? '',
                    style: GoogleFonts.poppins(fontSize: 16),
                  ),
                  if (formattedCreatedAt != null) ...[
                    const SizedBox(height: 18),
                    Divider(),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: Color(0xFF1976D2),
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          'Created At:',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1976D2),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            formattedCreatedAt,
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.grey[700],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
    );
  }
}
