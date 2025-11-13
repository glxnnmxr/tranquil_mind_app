import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({Key? key}) : super(key: key);

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  List<Map<String, String>> _activities = [];
  bool _loading = true;
  final Set<String> _dismissedAnnouncementIds = <String>{};
  final Set<String> _knownAnnouncementIds = <String>{};

  late FlutterLocalNotificationsPlugin _localNotifications;
  bool _hasAnnouncementsBaseline = false;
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
    _loadActivities();
    _loadDismissedAnnouncements();
    _initLocalNotifications();
    _loadKnownAnnouncementIds();
  }

  Future<void> _loadActivities() async {
    final prefs = await SharedPreferences.getInstance();
    final activitiesString = prefs.getStringList('activities') ?? [];
    setState(() {
      _activities =
          activitiesString
              .map(
                (e) => Map<String, String>.from(
                  (e.isNotEmpty)
                      ? Map<String, dynamic>.from(Uri.splitQueryString(e))
                      : {},
                ),
              )
              .toList();
      _loading = false;
    });
  }

  Future<void> _loadDismissedAnnouncements() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('dismissed_announcements') ?? <String>[];
    if (!mounted) return;
    setState(() {
      _dismissedAnnouncementIds
        ..clear()
        ..addAll(ids);
    });
  }

  Future<void> _dismissAnnouncement(String id) async {
    setState(() {
      _dismissedAnnouncementIds.add(id);
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'dismissed_announcements',
      _dismissedAnnouncementIds.toList(),
    );
  }

  Future<void> _initLocalNotifications() async {
    _localNotifications = FlutterLocalNotificationsPlugin();
    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);
    await _localNotifications.initialize(initSettings);
  }

  Future<void> _loadKnownAnnouncementIds() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList('known_announcements') ?? <String>[];
    _knownAnnouncementIds
      ..clear()
      ..addAll(ids);
    _hasAnnouncementsBaseline = _knownAnnouncementIds.isNotEmpty;
  }

  Future<void> _persistKnownAnnouncementIds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'known_announcements',
      _knownAnnouncementIds.toList(),
    );
  }

  Future<void> _notifyNewAnnouncement({
    required String id,
    required String title,
    required String body,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'announcements_channel',
      'Announcements',
      channelDescription: 'Notifications for new announcements',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _localNotifications.show(
      id.hashCode & 0x7fffffff,
      title.isNotEmpty ? title : 'New Announcement',
      body,
      details,
    );
  }

  Future<void> _removeActivity(int index) async {
    setState(() {
      _activities.removeAt(index);
    });
    final prefs = await SharedPreferences.getInstance();
    final activitiesString =
        _activities.map((e) => Uri(queryParameters: e).query).toList();
    await prefs.setStringList('activities', activitiesString);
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

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: Text(
              'Notifications',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF22215B),
                fontSize: responsive.getFontSize(18),
              ),
            ),
            backgroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Color(0xFF1976D2)),
            elevation: 0,
          ),
          backgroundColor: const Color(0xFFF7F8FA),
          body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream:
                FirebaseFirestore.instance
                    .collection('announcements')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
            builder: (context, snap) {
              final waiting = snap.connectionState == ConnectionState.waiting;
              if ((_loading && waiting) && !snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final announcements = <Map<String, String>>[];
              if (snap.hasData) {
                final docs = snap.data!.docs;
                final previouslyKnown = Set<String>.from(_knownAnnouncementIds);
                final newDocIds = <String>{};
                for (final doc in docs) {
                  if (_dismissedAnnouncementIds.contains(doc.id)) continue;
                  final data = doc.data();
                  final title = (data['title'] ?? 'Announcement').toString();
                  final content =
                      (data['content'] ?? data['message'] ?? '').toString();
                  final raw =
                      data['timestamp'] ??
                      data['createdAt'] ??
                      data['eventDateTime'];
                  DateTime dt;
                  if (raw is Timestamp) {
                    dt = raw.toDate();
                  } else if (raw is String) {
                    dt = DateTime.tryParse(raw) ?? DateTime.now();
                  } else {
                    dt = DateTime.now();
                  }
                  announcements.add({
                    'id': doc.id,
                    'title': title,
                    'content': content,
                    'date': dt.toIso8601String().split('T')[0],
                    'time': TimeOfDay(
                      hour: dt.hour,
                      minute: dt.minute,
                    ).format(context),
                  });
                  if (!previouslyKnown.contains(doc.id)) {
                    newDocIds.add(doc.id);
                  }
                }
                if (_hasAnnouncementsBaseline) {
                  for (final doc in docs) {
                    if (!newDocIds.contains(doc.id)) continue;
                    if (_dismissedAnnouncementIds.contains(doc.id)) continue;
                    final data = doc.data();
                    final title =
                        (data['title'] ?? 'New Announcement').toString();
                    final body =
                        (data['content'] ?? data['message'] ?? '').toString();
                    _notifyNewAnnouncement(
                      id: doc.id,
                      title: title,
                      body: body,
                    );
                  }
                } else {
                  _hasAnnouncementsBaseline = true;
                }
                _knownAnnouncementIds.addAll(docs.map((d) => d.id));
                _persistKnownAnnouncementIds();
              }

              final hasAny = announcements.isNotEmpty || _activities.isNotEmpty;
              if (!hasAny && !waiting && !_loading) {
                return Center(
                  child: Text(
                    'No notifications yet.',
                    style: GoogleFonts.poppins(
                      fontSize: responsive.getFontSize(16),
                      color: Colors.grey,
                    ),
                  ),
                );
              }

              return ListView(
                padding: EdgeInsets.all(responsive.getPadding(16)),
                children: [
                  if (announcements.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: responsive.getSpacing(8.0),
                      ),
                      child: Text(
                        'Announcements',
                        style: GoogleFonts.poppins(
                          fontSize: responsive.getFontSize(16),
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF22215B),
                        ),
                      ),
                    ),
                  ...announcements.map(
                    (ann) => Padding(
                      padding: EdgeInsets.only(
                        bottom: responsive.getSpacing(10.0),
                      ),
                      child: Dismissible(
                        key: Key('ann_${ann['id']}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: EdgeInsets.symmetric(
                            horizontal: responsive.getPadding(24),
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(
                              responsive.getBorderRadius(14),
                            ),
                          ),
                          child: Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: responsive.getIconSize(28),
                          ),
                        ),
                        onDismissed: (_) async {
                          await _dismissAnnouncement(ann['id']!);
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Announcement dismissed',
                                style: GoogleFonts.poppins(),
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.campaign,
                              color: Color(0xFF1976D2),
                            ),
                            title: Text(
                              ann['title'] ?? '',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              ((ann['date'] ?? '') +
                                      (ann['time'] != null
                                          ? ' • ' + ann['time']!
                                          : '')) +
                                  (ann['content'] != null &&
                                          ann['content']!.isNotEmpty
                                      ? '\n' + ann['content']!
                                      : ''),
                              style: GoogleFonts.poppins(fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (_activities.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8.0, bottom: 8.0),
                      child: Text(
                        'Activity reminders',
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF22215B),
                        ),
                      ),
                    ),
                  ..._activities.asMap().entries.map((entry) {
                    final i = entry.key;
                    final activity = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10.0),
                      child: Dismissible(
                        key: Key(
                          'act_' +
                              activity['title'].toString() +
                              (activity['date'] ?? '') +
                              (activity['time'] ?? ''),
                        ),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                        onDismissed: (direction) {
                          _removeActivity(i);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Notification deleted',
                                style: GoogleFonts.poppins(),
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.04),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: ListTile(
                            leading: const Icon(
                              Icons.notifications,
                              color: Color(0xFF1976D2),
                            ),
                            title: Text(
                              activity['title'] ?? '',
                              style: GoogleFonts.poppins(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              ((activity['date'] ?? '') +
                                  (activity['time'] != null
                                      ? ' • ' + activity['time']!
                                      : '')),
                              style: GoogleFonts.poppins(fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  if (waiting && announcements.isEmpty && _activities.isEmpty)
                    const Center(child: CircularProgressIndicator()),
                ],
              );
            },
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }
}
