import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AnnouncementNotifications {
  AnnouncementNotifications._internal();
  static final AnnouncementNotifications instance =
      AnnouncementNotifications._internal();

  final Set<String> _knownIds = <String>{};
  final Set<String> _dismissedIds = <String>{};
  bool _initialized = false;
  bool _hasBaseline = false;

  String? _userCollegeKey;

  late final FlutterLocalNotificationsPlugin _plugin;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subAnnouncements;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _subAnnoucementsTypo;

  Future<void> start() async {
    if (_initialized) return;
    _initialized = true;

    final prefs = await SharedPreferences.getInstance();
    _knownIds
      ..clear()
      ..addAll(prefs.getStringList('known_announcements') ?? <String>[]);
    _dismissedIds
      ..clear()
      ..addAll(prefs.getStringList('dismissed_announcements') ?? <String>[]);
    _hasBaseline = _knownIds.isNotEmpty;

    _plugin = FlutterLocalNotificationsPlugin();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);

    await _loadUserCollegeKey();

    final firestore = FirebaseFirestore.instance;
    _subAnnouncements = firestore
        .collection('announcements')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen(_onSnapshot, onError: (_) {});

    _subAnnoucementsTypo = firestore
        .collection('annoucements')
        .orderBy('timestamp', descending: true)
        .snapshots()
        .listen(_onSnapshot, onError: (_) {});
  }

  String _normalize(String s) =>
      s.trim().toUpperCase().replaceAll(RegExp(r"\s+"), ' ');

  Future<void> _loadUserCollegeKey() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentNumber = prefs.getString('studentNumber');
      if (studentNumber == null || studentNumber.isEmpty) {
        _userCollegeKey = null;
        return;
      }
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(studentNumber)
          .get(const GetOptions(source: Source.serverAndCache));
      if (!doc.exists) {
        _userCollegeKey = null;
        return;
      }
      final data = doc.data() ?? <String, dynamic>{};
      final col = (data['college'] ?? '').toString();
      _userCollegeKey = col.trim().isEmpty ? null : _normalize(col);
    } catch (_) {
      _userCollegeKey = null;
    }
  }

  bool _matchesUserCollege(Map<String, dynamic> data) {
    final dynamic colField = data['college'];
    if (colField == null) return false;

    bool isAll(dynamic v) {
      if (v is String) return _normalize(v) == 'ALL';
      if (v is Iterable) {
        for (final e in v) {
          if (_normalize(e.toString()) == 'ALL') return true;
        }
      }
      return false;
    }

    if (isAll(colField)) return true;

    if (_userCollegeKey == null || _userCollegeKey!.isEmpty) return false;
    if (colField is String) return _normalize(colField) == _userCollegeKey;
    if (colField is Iterable) {
      for (final e in colField) {
        if (_normalize(e.toString()) == _userCollegeKey) return true;
      }
      return false;
    }
    return false;
  }

  void _onSnapshot(QuerySnapshot<Map<String, dynamic>> snapshot) async {
    final docs = snapshot.docs;
    final eligible = docs.where((d) => _matchesUserCollege(d.data())).toList();

    final newIds = <String>{};
    for (final d in eligible) {
      if (_dismissedIds.contains(d.id)) continue;
      if (!_knownIds.contains(d.id)) newIds.add(d.id);
    }

    if (_hasBaseline) {
      for (final d in eligible) {
        if (!newIds.contains(d.id)) continue;
        final data = d.data();
        final title = (data['title'] ?? 'New Announcement').toString();
        final body = (data['content'] ?? data['message'] ?? '').toString();
        await _show(title: title, body: body, id: d.id);
      }
    } else {
      _hasBaseline = true;
    }

    bool changed = false;
    for (final d in docs) {
      if (_knownIds.add(d.id)) changed = true;
    }
    if (changed) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('known_announcements', _knownIds.toList());
    }
  }

  Future<void> _show({
    required String title,
    required String body,
    required String id,
  }) async {
    const android = AndroidNotificationDetails(
      'announcements_channel',
      'Announcements',
      channelDescription: 'Notifications for new announcements',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: android);
    await _plugin.show(id.hashCode & 0x7fffffff, title, body, details);
  }

  Future<void> dispose() async {
    await _subAnnouncements?.cancel();
    await _subAnnoucementsTypo?.cancel();
    _subAnnouncements = null;
    _subAnnoucementsTypo = null;
    _initialized = false;
  }
}
