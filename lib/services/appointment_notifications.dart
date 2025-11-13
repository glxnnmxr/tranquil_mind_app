import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppointmentNotifications {
  AppointmentNotifications._internal();
  static final AppointmentNotifications instance =
      AppointmentNotifications._internal();

  bool _initialized = false;
  String? _currentUserId;
  late final FlutterLocalNotificationsPlugin _plugin;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _appointmentsSub;

  Set<String> _notifiedAcceptedDocIds = <String>{};
  Map<String, String> _notifiedRescheduledSignatures = <String, String>{};
  Map<String, String> _notifiedReferredSignatures = <String, String>{};
  SharedPreferences? _prefs;

  Future<void> start() async {
    if (_initialized) return;
    _initialized = true;

    _plugin = FlutterLocalNotificationsPlugin();
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidInit);
    await _plugin.initialize(initSettings);

    _authSub = FirebaseAuth.instance.authStateChanges().listen(
      _handleAuthChange,
      onError: (error, stack) {
        debugPrint('Appointment auth listener error: $error');
      },
    );

    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await _handleAuthChange(user);
    }
  }

  Future<void> dispose() async {
    await _appointmentsSub?.cancel();
    await _authSub?.cancel();
    _appointmentsSub = null;
    _authSub = null;
    _initialized = false;
  }

  Future<void> _handleAuthChange(User? user) async {
    if (_currentUserId == user?.uid && _appointmentsSub != null) {
      return;
    }

    await _appointmentsSub?.cancel();
    _appointmentsSub = null;
    _notifiedAcceptedDocIds = <String>{};
    _notifiedRescheduledSignatures = <String, String>{};
    _notifiedReferredSignatures = <String, String>{};

    if (user == null) {
      _currentUserId = null;
      return;
    }

    _currentUserId = user.uid;
    _notifiedAcceptedDocIds = await _loadAcceptedIds(user.uid);
    _notifiedRescheduledSignatures = await _loadRescheduledSignatures(user.uid);
    _notifiedReferredSignatures = await _loadReferredSignatures(user.uid);

    _appointmentsSub = FirebaseFirestore.instance
        .collection('appointments')
        .where('userId', isEqualTo: user.uid)
        .snapshots()
        .listen(
          (snapshot) async {
            await _processSnapshot(snapshot, user.uid);
          },
          onError: (error, stack) {
            debugPrint('Appointment snapshot error: $error');
          },
        );
  }

  Future<void> _processSnapshot(
    QuerySnapshot<Map<String, dynamic>> snapshot,
    String userId,
  ) async {
    bool shouldPersistAccepted = false;
    bool shouldPersistRescheduled = false;
    bool shouldPersistReferred = false;

    for (final change in snapshot.docChanges) {
      final docId = change.doc.id;

      if (change.type == DocumentChangeType.removed) {
        if (_notifiedAcceptedDocIds.remove(docId)) {
          shouldPersistAccepted = true;
        }
        if (_notifiedRescheduledSignatures.remove(docId) != null) {
          shouldPersistRescheduled = true;
        }
        if (_notifiedReferredSignatures.remove(docId) != null) {
          shouldPersistReferred = true;
        }
        continue;
      }

      final data = change.doc.data();
      if (data == null) {
        continue;
      }

      final statusRaw = (data['status'] ?? '').toString().toLowerCase().trim();
      final isAccepted = statusRaw == 'accepted' || statusRaw == 'approved';
      final studentStatusRaw =
          (data['studentStatus'] ?? '').toString().toLowerCase().trim();
      final isRescheduled = studentStatusRaw == 'rescheduled';
      final isReferred = studentStatusRaw == 'referred';
      final rescheduleSignature = _rescheduleSignature(data);
      final referralSignature = _referralSignature(data);

      if (isAccepted) {
        if (!_notifiedAcceptedDocIds.contains(docId)) {
          _notifiedAcceptedDocIds.add(docId);
          shouldPersistAccepted = true;
          await _showAcceptedNotification(docId, data);
        }
      } else {
        if (_notifiedAcceptedDocIds.remove(docId)) {
          shouldPersistAccepted = true;
        }
      }

      if (isRescheduled) {
        final previousSignature = _notifiedRescheduledSignatures[docId];
        if (previousSignature != rescheduleSignature) {
          _notifiedRescheduledSignatures[docId] = rescheduleSignature;
          shouldPersistRescheduled = true;
          await _showRescheduledNotification(docId, data);
        }
      } else {
        if (_notifiedRescheduledSignatures.remove(docId) != null) {
          shouldPersistRescheduled = true;
        }
      }

      if (isReferred) {
        final previousReferral = _notifiedReferredSignatures[docId];
        if (previousReferral != referralSignature) {
          _notifiedReferredSignatures[docId] = referralSignature;
          shouldPersistReferred = true;
          await _showReferredNotification(docId, data);
        }
      } else {
        if (_notifiedReferredSignatures.remove(docId) != null) {
          shouldPersistReferred = true;
        }
      }
    }

    if (shouldPersistAccepted) {
      await _persistAcceptedIds(userId);
    }
    if (shouldPersistRescheduled) {
      await _persistRescheduledSignatures(userId);
    }
    if (shouldPersistReferred) {
      await _persistReferredSignatures(userId);
    }
  }

  Future<void> _showAcceptedNotification(
    String docId,
    Map<String, dynamic> data,
  ) async {
    final date = (data['date'] ?? '').toString().trim();
    final time = (data['time'] ?? '').toString().trim();
    final reason = (data['reason'] ?? '').toString().trim();

    String when;
    if (date.isNotEmpty && time.isNotEmpty) {
      when = '$date at $time';
    } else if (date.isNotEmpty) {
      when = date;
    } else if (time.isNotEmpty) {
      when = time;
    } else {
      when = 'your appointment';
    }

    final reasonPart = reason.isNotEmpty ? '\nReason: $reason' : '';
    final body = 'Your appointment $when has been accepted.$reasonPart';

    const androidDetails = AndroidNotificationDetails(
      'appointments_channel',
      'Appointments',
      channelDescription: 'Updates for appointment approvals',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      docId.hashCode & 0x7fffffff,
      'Appointment Accepted',
      body,
      details,
    );
  }

  Future<SharedPreferences> _prefsInstance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<Set<String>> _loadAcceptedIds(String userId) async {
    final prefs = await _prefsInstance();
    final saved = prefs.getStringList(_acceptedKey(userId)) ?? <String>[];
    return saved.toSet();
  }

  Future<Map<String, String>> _loadRescheduledSignatures(String userId) async {
    final prefs = await _prefsInstance();
    final entries = prefs.getStringList(_rescheduledKey(userId)) ?? <String>[];
    final map = <String, String>{};
    for (final entry in entries) {
      final separatorIndex = entry.indexOf('::');
      if (separatorIndex <= 0) continue;
      final docId = entry.substring(0, separatorIndex);
      final signature = entry.substring(separatorIndex + 2);
      if (docId.isEmpty) continue;
      map[docId] = signature;
    }
    return map;
  }

  Future<Map<String, String>> _loadReferredSignatures(String userId) async {
    final prefs = await _prefsInstance();
    final entries = prefs.getStringList(_referredKey(userId)) ?? <String>[];
    final map = <String, String>{};
    for (final entry in entries) {
      final separatorIndex = entry.indexOf('::');
      if (separatorIndex <= 0) continue;
      final docId = entry.substring(0, separatorIndex);
      final signature = entry.substring(separatorIndex + 2);
      if (docId.isEmpty) continue;
      map[docId] = signature;
    }
    return map;
  }

  Future<void> _persistAcceptedIds(String userId) async {
    final prefs = await _prefsInstance();
    await prefs.setStringList(
      _acceptedKey(userId),
      _notifiedAcceptedDocIds.toList(),
    );
  }

  Future<void> _persistRescheduledSignatures(String userId) async {
    final prefs = await _prefsInstance();
    final encoded =
        _notifiedRescheduledSignatures.entries
            .map((e) => '${e.key}::${e.value}')
            .toList();
    await prefs.setStringList(_rescheduledKey(userId), encoded);
  }

  Future<void> _persistReferredSignatures(String userId) async {
    final prefs = await _prefsInstance();
    final encoded =
        _notifiedReferredSignatures.entries
            .map((e) => '${e.key}::${e.value}')
            .toList();
    await prefs.setStringList(_referredKey(userId), encoded);
  }

  String _acceptedKey(String userId) =>
      'notified_accepted_appointments_$userId';

  String _rescheduledKey(String userId) =>
      'notified_rescheduled_appointments_$userId';

  String _referredKey(String userId) =>
      'notified_referred_appointments_$userId';

  String _rescheduleSignature(Map<String, dynamic> data) {
    final date = (data['date'] ?? '').toString().trim();
    final time = (data['time'] ?? '').toString().trim();
    final rescheduledAt = _stringifyForSignature(data['rescheduledAt']);
    return '$date|$time|$rescheduledAt';
  }

  String _referralSignature(Map<String, dynamic> data) {
    final date = (data['date'] ?? '').toString().trim();
    final time = (data['time'] ?? '').toString().trim();
    final referredAt = _stringifyForSignature(data['referredAt']);
    final doctor = (data['referredDoctor'] ?? '').toString().trim();
    return '$date|$time|$referredAt|$doctor';
  }

  String _stringifyForSignature(dynamic value) {
    if (value == null) return '';
    if (value is Timestamp) {
      return value.millisecondsSinceEpoch.toString();
    }
    return value.toString().trim();
  }

  Future<void> _showRescheduledNotification(
    String docId,
    Map<String, dynamic> data,
  ) async {
    final date = (data['date'] ?? '').toString().trim();
    final time = (data['time'] ?? '').toString().trim();
    final reason = (data['reason'] ?? '').toString().trim();

    String schedule;
    if (date.isNotEmpty && time.isNotEmpty) {
      schedule = '$date at $time';
    } else if (date.isNotEmpty) {
      schedule = date;
    } else if (time.isNotEmpty) {
      schedule = time;
    } else {
      schedule = 'a new time';
    }

    final reasonPart = reason.isNotEmpty ? '\nReason: $reason' : '';
    final body =
        'Your appointment has been rescheduled to $schedule.$reasonPart';

    const androidDetails = AndroidNotificationDetails(
      'appointments_channel',
      'Appointments',
      channelDescription: 'Updates for appointment approvals',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      (docId.hashCode ^ schedule.hashCode) & 0x7fffffff,
      'Appointment Rescheduled',
      body,
      details,
    );
  }

  Future<void> _showReferredNotification(
    String docId,
    Map<String, dynamic> data,
  ) async {
    final date = (data['date'] ?? '').toString().trim();
    final time = (data['time'] ?? '').toString().trim();
    final doctor = (data['referredDoctor'] ?? '').toString().trim();

    String schedule;
    if (date.isNotEmpty && time.isNotEmpty) {
      schedule = '$date at $time';
    } else if (date.isNotEmpty) {
      schedule = date;
    } else if (time.isNotEmpty) {
      schedule = time;
    } else {
      schedule = 'your appointment schedule';
    }

    final doctorPart = doctor.isNotEmpty ? '\nDoctor: $doctor' : '';
    final body =
        'Your appointment on $schedule has been referred to another doctor.$doctorPart';

    const androidDetails = AndroidNotificationDetails(
      'appointments_channel',
      'Appointments',
      channelDescription: 'Updates for appointment approvals',
      importance: Importance.max,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);

    await _plugin.show(
      (docId.hashCode ^ schedule.hashCode ^ doctor.hashCode) & 0x7fffffff,
      'Appointment Referred',
      body,
      details,
    );
  }
}
