import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:tranquil/widgets/mood_checker.dart';
import 'package:tranquil/pages/profile_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:tranquil/components/draggable_chat_head.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:tranquil/pages/note_page.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tranquil/pages/quotes_page.dart';
import 'package:tranquil/pages/resources_page.dart';
import 'package:tranquil/pages/guided_page.dart';
import 'package:tranquil/pages/games_page.dart';
import 'package:tranquil/services/mood_quotes.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'dart:async';
import 'package:tranquil/pages/appointment_page.dart';
import 'package:tranquil/chat/presentation/chat_page.dart';
import 'package:tranquil/pages/notifications_page.dart';
import 'package:tranquil/pages/settings_page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  List<Map<String, String>> _activities = [];
  final TextEditingController _activityTitleController =
      TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  String? _localTimezone;
  String? _dailyQuote;
  String? _firstName;
  String? _userCollege;
  DateTime? _lastAnnouncementNotifiedAt;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _announcementsSub;

  late FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin;

  bool _moodChecked = false;
  bool _quotesPressed = false;
  bool _meditationPressed = false;
  bool _minigamesPressed = false;
  bool _wellnessPressed = false;
  bool _hasInternet = true;
  late final Connectivity _connectivity;
  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;

  Future<void> _initializeTimezone() async {
    tz.initializeTimeZones();
    final String localTimeZone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTimeZone));
    _localTimezone = localTimeZone;
    setState(() {});
  }

  Future<void> _loadActivities() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentNumber = prefs.getString('studentNumber');
      if (studentNumber != null && studentNumber.isNotEmpty) {
        final snapshot = await FirebaseFirestore.instance
            .collection('users')
            .doc(studentNumber)
            .collection('activities')
            .orderBy('dateTime')
            .get(const GetOptions(source: Source.serverAndCache));

        final loaded =
            snapshot.docs.map((doc) {
              final data = doc.data();
              DateTime dt;
              final raw = data['dateTime'];
              if (raw is Timestamp) {
                dt = raw.toDate();
              } else if (raw is String) {
                dt = DateTime.tryParse(raw) ?? DateTime.now();
              } else {
                dt = DateTime.now();
              }
              return <String, String>{
                'id': doc.id,
                'title': (data['title'] ?? '').toString(),
                'date': dt.toIso8601String().split('T')[0],
                'time': TimeOfDay(
                  hour: dt.hour,
                  minute: dt.minute,
                ).format(context),
                'dateTime': dt.toIso8601String(),
                'timezone': (data['timezone'] ?? '').toString(),
              };
            }).toList();

        if (mounted) {
          setState(() => _activities = loaded);
        }
      } else {
        final activitiesString =
            prefs.getStringList('activities') ?? <String>[];
        if (mounted) {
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
          });
        }
      }
    } catch (e) {}
  }

  Future<void> _saveActivities() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentNumber = prefs.getString('studentNumber');
      final key =
          (studentNumber != null && studentNumber.isNotEmpty)
              ? 'activities_' + studentNumber
              : 'activities';
      final activitiesString =
          _activities.map((e) => Uri(queryParameters: e).query).toList();
      await prefs.setStringList(key, activitiesString);
    } catch (_) {}
  }

  void _addActivity(String title, DateTime dateTime) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentNumber = prefs.getString('studentNumber');
      String? docId;
      if (studentNumber != null && studentNumber.isNotEmpty) {
        final ref = await FirebaseFirestore.instance
            .collection('users')
            .doc(studentNumber)
            .collection('activities')
            .add({
              'title': title,
              'dateTime': Timestamp.fromDate(dateTime),
              'timezone': _localTimezone ?? '',
              'createdAt': FieldValue.serverTimestamp(),
            });
        docId = ref.id;
      }

      if (mounted) {
        setState(() {
          _activities.add({
            'id': docId ?? DateTime.now().millisecondsSinceEpoch.toString(),
            'title': title,
            'date': dateTime.toIso8601String().split('T')[0],
            'time': TimeOfDay(
              hour: dateTime.hour,
              minute: dateTime.minute,
            ).format(context),
            'dateTime': dateTime.toIso8601String(),
            'timezone': _localTimezone ?? '',
          });
        });
      }
      _saveActivities();

      // Notifications
      final tz.TZDateTime scheduledDate = tz.TZDateTime.from(
        dateTime,
        tz.local,
      );
      flutterLocalNotificationsPlugin.zonedSchedule(
        dateTime.millisecondsSinceEpoch ~/ 1000,
        'Activity Reminder',
        'You have "$title" today!',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'activity_channel',
            'Activity Notifications',
            channelDescription: 'Reminders for your activities',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            visibility: NotificationVisibility.public,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dateAndTime,
      );

      final now = DateTime.now();
      final List<Duration> reminderOffsets = [
        const Duration(hours: 1),
        const Duration(minutes: 15),
        const Duration(minutes: 5),
      ];
      final List<String> reminderLabels = [
        'in 1 hour',
        'in 15 minutes',
        'in 5 minutes',
      ];
      for (int i = 0; i < reminderOffsets.length; i++) {
        final reminderTime = dateTime.subtract(reminderOffsets[i]);
        if (reminderTime.isAfter(now)) {
          final tz.TZDateTime reminderDate = tz.TZDateTime.from(
            reminderTime,
            tz.local,
          );
          flutterLocalNotificationsPlugin.zonedSchedule(
            (dateTime.millisecondsSinceEpoch ~/ 1000) + (i + 1),
            'Activity Reminder',
            'Your activity "$title" starts ${reminderLabels[i]}!',
            reminderDate,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'activity_channel',
                'Activity Notifications',
                channelDescription: 'Reminders for your activities',
                importance: Importance.max,
                priority: Priority.high,
                playSound: true,
                enableVibration: true,
                visibility: NotificationVisibility.public,
              ),
            ),
            androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
            matchDateTimeComponents: DateTimeComponents.dateAndTime,
          );
        }
      }
    } catch (_) {}
  }

  void _deleteActivity(Map<String, String> activity) async {
    setState(() {
      _activities.remove(activity);
    });
    _saveActivities();
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentNumber = prefs.getString('studentNumber');
      final id = activity['id'];
      if (studentNumber != null && studentNumber.isNotEmpty && id != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(studentNumber)
            .collection('activities')
            .doc(id)
            .delete();
      }
    } catch (_) {}
  }

  void _showBottomSheet() {
    final responsive = context.responsive;
    final AnimationController sheetAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(responsive.getBorderRadius(32)),
          topRight: Radius.circular(responsive.getBorderRadius(32)),
        ),
      ),
      transitionAnimationController: sheetAnimationController,
      builder: (context) {
        final Animation<double> animation = ModalRoute.of(context)!.animation!;
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          ),
          child: FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeIn),
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.7,
              minChildSize: 0.3,
              maxChildSize: 0.95,
              builder:
                  (context, scrollController) => StatefulBuilder(
                    builder:
                        (context, setSheetState) => SafeArea(
                          child: Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(32),
                                topRight: Radius.circular(32),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0x22000000),
                                  blurRadius: 16,
                                  offset: Offset(0, -4),
                                ),
                              ],
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              child: ListView(
                                controller: scrollController,
                                shrinkWrap: true,
                                children: [
                                  Center(
                                    child: Container(
                                      width: 60,
                                      height: 6,
                                      margin: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.7),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                  ),
                                  //text
                                  Center(
                                    child: Text(
                                      'Calendar',
                                      style: GoogleFonts.poppins(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF22215B),
                                        letterSpacing: 1.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  // Calendar card
                                  Container(
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.95),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Color(
                                          0xFF64B5F6,
                                        ).withOpacity(0.18),
                                        width: 2,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Color(0x22000000),
                                          blurRadius: 8,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: TableCalendar(
                                        firstDay: DateTime.now().subtract(
                                          const Duration(days: 0),
                                        ),
                                        lastDay: DateTime.utc(2030, 12, 31),
                                        focusedDay:
                                            _selectedDate ?? DateTime.now(),
                                        enabledDayPredicate: (day) {
                                          final today = DateTime.now();
                                          return !day.isBefore(
                                            DateTime(
                                              today.year,
                                              today.month,
                                              today.day,
                                            ),
                                          );
                                        },
                                        selectedDayPredicate:
                                            (day) =>
                                                _selectedDate != null &&
                                                day.year ==
                                                    _selectedDate!.year &&
                                                day.month ==
                                                    _selectedDate!.month &&
                                                day.day == _selectedDate!.day,
                                        onDaySelected: (
                                          selectedDay,
                                          focusedDay,
                                        ) {
                                          final today = DateTime.now();
                                          final dateOnlyToday = DateTime(
                                            today.year,
                                            today.month,
                                            today.day,
                                          );
                                          if (selectedDay.isBefore(
                                            dateOnlyToday,
                                          )) {
                                            return;
                                          }
                                          setSheetState(() {
                                            _selectedDate = selectedDay;
                                          });
                                        },
                                        calendarFormat: CalendarFormat.month,
                                        headerStyle: HeaderStyle(
                                          formatButtonVisible: false,
                                          titleCentered: true,
                                          titleTextStyle: GoogleFonts.poppins(
                                            fontSize: responsive.getFontSize(
                                              18,
                                            ),
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF22215B),
                                          ),
                                          leftChevronIcon: Icon(
                                            Icons.chevron_left,
                                            color: Color(0xFF22215B),
                                            size: responsive.getIconSize(24),
                                          ),
                                          rightChevronIcon: Icon(
                                            Icons.chevron_right,
                                            color: Color(0xFF22215B),
                                            size: responsive.getIconSize(24),
                                          ),
                                        ),
                                        daysOfWeekStyle: DaysOfWeekStyle(
                                          weekdayStyle: GoogleFonts.poppins(
                                            color: Color(0xFF22215B),
                                            fontWeight: FontWeight.w500,
                                            fontSize: responsive.getFontSize(
                                              14,
                                            ),
                                          ),
                                          weekendStyle: GoogleFonts.poppins(
                                            color: Colors.redAccent,
                                            fontWeight: FontWeight.w500,
                                            fontSize: responsive.getFontSize(
                                              14,
                                            ),
                                          ),
                                        ),
                                        calendarStyle: CalendarStyle(
                                          todayDecoration: BoxDecoration(
                                            color: Colors.blue.shade200,
                                            shape: BoxShape.circle,
                                          ),
                                          selectedDecoration: BoxDecoration(
                                            color: Color(0xFF1976D2),
                                            shape: BoxShape.circle,
                                          ),
                                          markerDecoration: BoxDecoration(
                                            color: Colors.blue.shade700,
                                            shape: BoxShape.circle,
                                          ),
                                          defaultTextStyle: GoogleFonts.poppins(
                                            fontSize: responsive.getFontSize(
                                              14,
                                            ),
                                          ),
                                          weekendTextStyle: GoogleFonts.poppins(
                                            fontSize: responsive.getFontSize(
                                              14,
                                            ),
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                        calendarBuilders: CalendarBuilders(
                                          markerBuilder: (
                                            context,
                                            date,
                                            events,
                                          ) {
                                            final hasActivity = _activities.any(
                                              (activity) =>
                                                  activity['date'] ==
                                                  date.toIso8601String().split(
                                                    'T',
                                                  )[0],
                                            );
                                            if (hasActivity) {
                                              return Align(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                child: Container(
                                                  width: 6,
                                                  height: 6,
                                                  margin: const EdgeInsets.only(
                                                    bottom: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: Colors.blue.shade700,
                                                    shape: BoxShape.circle,
                                                  ),
                                                ),
                                              );
                                            }
                                            return null;
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                  // Add Activity textfield
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: GestureDetector(
                                            onTap: () async {
                                              final result = await showDialog<
                                                String
                                              >(
                                                context: context,
                                                builder: (context) {
                                                  final tempController =
                                                      TextEditingController(
                                                        text:
                                                            _activityTitleController
                                                                .text,
                                                      );
                                                  return AlertDialog(
                                                    backgroundColor:
                                                        Colors.white,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            24,
                                                          ),
                                                    ),
                                                    elevation: 8,
                                                    title: Center(
                                                      child: Text(
                                                        'Edit Activity Title',
                                                        style:
                                                            GoogleFonts.poppins(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color: Color(
                                                                0xFF22215B,
                                                              ),
                                                              fontSize: 22,
                                                            ),
                                                      ),
                                                    ),
                                                    content: Padding(
                                                      padding:
                                                          const EdgeInsets.symmetric(
                                                            horizontal: 4,
                                                            vertical: 4,
                                                          ),
                                                      child: TextField(
                                                        controller:
                                                            tempController,
                                                        autofocus: true,
                                                        minLines: 1,
                                                        maxLines: 5,
                                                        decoration: InputDecoration(
                                                          hintText:
                                                              'Activity title',
                                                          hintStyle:
                                                              GoogleFonts.poppins(
                                                                color:
                                                                    Colors.grey,
                                                              ),
                                                          filled: true,
                                                          fillColor: Color(
                                                            0xFFF7F8FA,
                                                          ),
                                                          border: OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  16,
                                                                ),
                                                            borderSide:
                                                                BorderSide(
                                                                  color: Color(
                                                                    0xFF1976D2,
                                                                  ),
                                                                ),
                                                          ),
                                                          enabledBorder: OutlineInputBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  16,
                                                                ),
                                                            borderSide:
                                                                BorderSide(
                                                                  color: Color(
                                                                    0xFF1976D2,
                                                                  ).withOpacity(
                                                                    0.2,
                                                                  ),
                                                                ),
                                                          ),
                                                          focusedBorder:
                                                              OutlineInputBorder(
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      16,
                                                                    ),
                                                                borderSide:
                                                                    BorderSide(
                                                                      color: Color(
                                                                        0xFF1976D2,
                                                                      ),
                                                                      width: 2,
                                                                    ),
                                                              ),
                                                          contentPadding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 16,
                                                                vertical: 14,
                                                              ),
                                                        ),
                                                        style:
                                                            GoogleFonts.poppins(
                                                              color: Color(
                                                                0xFF22215B,
                                                              ),
                                                            ),
                                                      ),
                                                    ),
                                                    actionsPadding:
                                                        const EdgeInsets.symmetric(
                                                          horizontal: 16,
                                                          vertical: 10,
                                                        ),
                                                    actionsAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    actions: [
                                                      Row(
                                                        children: [
                                                          Expanded(
                                                            child: OutlinedButton(
                                                              style: OutlinedButton.styleFrom(
                                                                foregroundColor:
                                                                    Color(
                                                                      0xFF22215B,
                                                                    ),
                                                                side: BorderSide(
                                                                  color: Color(
                                                                    0xFF1976D2,
                                                                  ),
                                                                ),
                                                                shape: RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        12,
                                                                      ),
                                                                ),
                                                                padding:
                                                                    const EdgeInsets.symmetric(
                                                                      vertical:
                                                                          12,
                                                                    ),
                                                              ),
                                                              onPressed:
                                                                  () =>
                                                                      Navigator.pop(
                                                                        context,
                                                                      ),
                                                              child: Text(
                                                                'Cancel',
                                                                style: GoogleFonts.poppins(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                            width: 12,
                                                          ),
                                                          Expanded(
                                                            child: ElevatedButton(
                                                              style: ElevatedButton.styleFrom(
                                                                backgroundColor:
                                                                    Color(
                                                                      0xFF1976D2,
                                                                    ),
                                                                foregroundColor:
                                                                    Colors
                                                                        .white,
                                                                shape: RoundedRectangleBorder(
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        12,
                                                                      ),
                                                                ),
                                                                padding:
                                                                    const EdgeInsets.symmetric(
                                                                      vertical:
                                                                          12,
                                                                    ),
                                                                elevation: 0,
                                                              ),
                                                              onPressed:
                                                                  () => Navigator.pop(
                                                                    context,
                                                                    tempController
                                                                        .text,
                                                                  ),
                                                              child: Text(
                                                                'OK',
                                                                style: GoogleFonts.poppins(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  );
                                                },
                                              );
                                              if (result != null) {
                                                _activityTitleController.text =
                                                    result;
                                              }
                                            },
                                            child: AbsorbPointer(
                                              child: TextField(
                                                controller:
                                                    _activityTitleController,
                                                decoration: InputDecoration(
                                                  hintText: 'Activity title',
                                                  filled: true,
                                                  fillColor: Colors.white,
                                                  border: OutlineInputBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                    borderSide: BorderSide(
                                                      color: Color(0xFF1976D2),
                                                    ),
                                                  ),
                                                  enabledBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                        borderSide: BorderSide(
                                                          color: Color(
                                                            0xFF1976D2,
                                                          ),
                                                        ),
                                                      ),
                                                  focusedBorder:
                                                      OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              8,
                                                            ),
                                                        borderSide: BorderSide(
                                                          color: Color(
                                                            0xFF1976D2,
                                                          ),
                                                          width: 2,
                                                        ),
                                                      ),
                                                  contentPadding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 12,
                                                      ),
                                                ),
                                                style: GoogleFonts.poppins(
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        // Time picker button
                                        ElevatedButton.icon(
                                          icon: Icon(
                                            Icons.access_time,
                                            size: 18,
                                          ),
                                          label: Text(
                                            _selectedTime == null
                                                ? 'Pick Time'
                                                : _selectedTime!.format(
                                                  context,
                                                ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Color(0xFF1976D2),
                                            foregroundColor: Colors.white,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          onPressed: () async {
                                            final picked = await showTimePicker(
                                              context: context,
                                              initialTime: TimeOfDay.now(),
                                              builder: (context, child) {
                                                return Theme(
                                                  data: Theme.of(
                                                    context,
                                                  ).copyWith(
                                                    dialogBackgroundColor:
                                                        const Color(0xFFF7F8FA),
                                                  ),
                                                  child: child!,
                                                );
                                              },
                                            );
                                            if (picked != null) {
                                              setSheetState(
                                                () => _selectedTime = picked,
                                              );
                                            }
                                          },
                                        ),
                                        const SizedBox(width: 8),
                                        ElevatedButton(
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Color(0xFF1976D2),
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),
                                          onPressed: () {
                                            if (_activityTitleController
                                                    .text
                                                    .isNotEmpty &&
                                                _selectedDate != null &&
                                                _selectedTime != null) {
                                              final date = _selectedDate!;
                                              final time = _selectedTime!;
                                              final dateTime = DateTime(
                                                date.year,
                                                date.month,
                                                date.day,
                                                time.hour,
                                                time.minute,
                                              );
                                              _addActivity(
                                                _activityTitleController.text,
                                                dateTime,
                                              );
                                              setSheetState(() {
                                                _selectedTime = null;
                                              });
                                              _activityTitleController.clear();
                                            }
                                          },
                                          child: const Text(
                                            'Add',
                                            style: TextStyle(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Activities list
                                  Card(
                                    elevation: 1,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    color: const Color(0xFFF7F8FA),
                                    child: Column(
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8.0,
                                          ),
                                          child: Center(
                                            child: Text(
                                              'Upcoming Activities',
                                              style: GoogleFonts.poppins(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF22215B),
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (_activities.isEmpty)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 24,
                                            ),
                                            child: Center(
                                              child: Text(
                                                'No activities yet.',
                                                style: GoogleFonts.poppins(
                                                  color: Colors.grey,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ..._activities.map(
                                          (activity) => ListTile(
                                            leading: const HugeIcon(
                                              icon:
                                                  HugeIcons
                                                      .strokeRoundedCalendar02,
                                              color: Color(0xFF1976D2),
                                            ),
                                            title: Text(
                                              activity['title'] ?? '',
                                              style: GoogleFonts.poppins(),
                                            ),
                                            subtitle: Text(
                                              (activity['date'] ?? '') +
                                                  (activity['time'] != null
                                                      ? ' • ' +
                                                          activity['time']!
                                                      : ''),
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                              ),
                                            ),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (activity['dateTime'] !=
                                                        null &&
                                                    DateTime.tryParse(
                                                          activity['dateTime']!,
                                                        ) !=
                                                        null &&
                                                    DateTime.now().isAfter(
                                                      DateTime.parse(
                                                        activity['dateTime']!,
                                                      ),
                                                    ))
                                                  IconButton(
                                                    icon: const Icon(
                                                      Icons.check_circle,
                                                      color: Colors.green,
                                                    ),
                                                    tooltip: 'Mark as Done',
                                                    onPressed: () {
                                                      _deleteActivity(activity);
                                                      setSheetState(() {});
                                                    },
                                                  ),
                                                IconButton(
                                                  icon: const Icon(
                                                    HugeIcons
                                                        .strokeRoundedDelete02,
                                                    color: Colors.red,
                                                  ),
                                                  onPressed: () async {
                                                    final confirm = await showDialog<
                                                      bool
                                                    >(
                                                      context: context,
                                                      builder:
                                                          (
                                                            context,
                                                          ) => AlertDialog(
                                                            shape: RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    20,
                                                                  ),
                                                            ),
                                                            backgroundColor:
                                                                const Color(
                                                                  0xFFF7F8FA,
                                                                ),
                                                            title: Row(
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .warning_amber_rounded,
                                                                  color:
                                                                      Colors
                                                                          .red,
                                                                  size: 28,
                                                                ),
                                                                const SizedBox(
                                                                  width: 8,
                                                                ),
                                                                Text(
                                                                  'Delete Activity',
                                                                  style: GoogleFonts.poppins(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                    color: const Color(
                                                                      0xFF22215B,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            content: Text(
                                                              'Are you sure you want to delete this activity?',
                                                              style: GoogleFonts.poppins(
                                                                color:
                                                                    const Color(
                                                                      0xFF22215B,
                                                                    ),
                                                              ),
                                                            ),
                                                            actionsPadding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      12,
                                                                  vertical: 8,
                                                                ),
                                                            actions: [
                                                              TextButton(
                                                                onPressed:
                                                                    () => Navigator.pop(
                                                                      context,
                                                                      false,
                                                                    ),
                                                                style: TextButton.styleFrom(
                                                                  foregroundColor:
                                                                      Colors
                                                                          .blueGrey[700],
                                                                  textStyle:
                                                                      GoogleFonts.poppins(),
                                                                ),
                                                                child:
                                                                    const Text(
                                                                      'Cancel',
                                                                    ),
                                                              ),
                                                              ElevatedButton(
                                                                onPressed:
                                                                    () => Navigator.pop(
                                                                      context,
                                                                      true,
                                                                    ),
                                                                style: ElevatedButton.styleFrom(
                                                                  backgroundColor:
                                                                      Colors
                                                                          .red,
                                                                  foregroundColor:
                                                                      Colors
                                                                          .white,
                                                                  shape: RoundedRectangleBorder(
                                                                    borderRadius:
                                                                        BorderRadius.circular(
                                                                          12,
                                                                        ),
                                                                  ),
                                                                  textStyle: GoogleFonts.poppins(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .bold,
                                                                  ),
                                                                ),
                                                                child:
                                                                    const Text(
                                                                      'Delete',
                                                                    ),
                                                              ),
                                                            ],
                                                          ),
                                                    );
                                                    if (confirm == true) {
                                                      _deleteActivity(activity);
                                                      setSheetState(() {});
                                                    }
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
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
        );
      },
    );
  }

  Future<bool> _shouldShowMoodChecker() async {
    final prefs = await SharedPreferences.getInstance();
    final studentNumber = prefs.getString('studentNumber');
    final key =
        (studentNumber != null && studentNumber.isNotEmpty)
            ? 'lastMoodSelectionDate_' + studentNumber
            : 'lastMoodSelectionDate';
    final lastSelectionDate = prefs.getString(key);
    final today = DateTime.now().toIso8601String().split('T')[0];

    return lastSelectionDate != today;
  }

  Future<String?> _showMoodChecker({bool blocking = false}) async {
    final selectedMood = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      isDismissible: !blocking,
      enableDrag: !blocking,
      backgroundColor: Colors.transparent,
      transitionAnimationController: AnimationController(
        vsync: Navigator.of(context),
        duration: const Duration(milliseconds: 400),
      ),
      barrierColor: Colors.black.withOpacity(0.5),
      builder:
          (context) => WillPopScope(
            onWillPop: () async => !blocking,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 1),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(
                    parent: ModalRoute.of(context)!.animation!,
                    curve: Curves.easeOut,
                  ),
                ),
                child: const MoodChecker(),
              ),
            ),
          ),
    );

    if (selectedMood != null && mounted) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('lastMoodSelection', selectedMood);
      final studentNumber = prefs.getString('studentNumber');
      final key =
          (studentNumber != null && studentNumber.isNotEmpty)
              ? 'lastMoodSelectionDate_' + studentNumber
              : 'lastMoodSelectionDate';
      final today = DateTime.now().toIso8601String().split('T')[0];
      await prefs.setString(key, today);

      final moodQuote = pickRandomQuoteForMood(selectedMood);
      await prefs.setString('lastQuote', moodQuote);
      setState(() {
        _dailyQuote = moodQuote;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Mood saved: $selectedMood',
            style: GoogleFonts.poppins(),
          ),
          backgroundColor: Colors.green,
        ),
      );
    }

    return selectedMood;
  }

  Future<void> _loadDailyQuote() async {
    final prefs = await SharedPreferences.getInstance();
    final lastMood = prefs.getString('lastMoodSelection');
    String newQuote;
    if (lastMood != null && moodQuotes.containsKey(lastMood)) {
      newQuote = pickRandomQuoteForMood(lastMood);
    } else {
      final allQuotes = moodQuotes.values.expand((e) => e).toList();
      allQuotes.shuffle();
      newQuote = allQuotes.isNotEmpty ? allQuotes.first : '';
    }
    await prefs.setString('lastQuote', newQuote);
    if (mounted) {
      setState(() => _dailyQuote = newQuote);
    }
  }

  Future<void> _checkInternet() async {
    final results = await _connectivity.checkConnectivity();
    _updateInternetStatus(results);
  }

  Future<void> _loadFirstName() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentNumber = prefs.getString('studentNumber');
      if (studentNumber == null) return;
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(studentNumber)
          .get(const GetOptions(source: Source.server));
      if (doc.exists) {
        final data = doc.data() ?? {};
        String first = (data['firstName'] ?? '').toString().trim();
        if (first.isEmpty) {
          final full = (data['fullName'] ?? '').toString().trim();
          if (full.isNotEmpty) {
            final parts = full.split(' ');
            if (parts.isNotEmpty) {
              first = parts.first;
            }
          }
        }
        final college = (data['college'] ?? '').toString().trim();
        if (mounted) {
          setState(() {
            _firstName = first;
            _userCollege = college;
          });
        }

        _maybeStartAnnouncementsListener();
      }
    } catch (_) {}
  }

  void _maybeStartAnnouncementsListener() {
    if (_announcementsSub != null) return;
    if (_userCollege == null || _userCollege!.isEmpty) return;
    _startAnnouncementsListener();
  }

  Future<void> _startAnnouncementsListener() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentNumber = prefs.getString('studentNumber') ?? '';
      final key =
          'lastAnnouncementNotifiedAt_' + studentNumber + '_' + _userCollege!;
      final saved = prefs.getString(key);
      if (saved != null) {
        _lastAnnouncementNotifiedAt = DateTime.tryParse(saved);
      }

      _lastAnnouncementNotifiedAt ??= DateTime.now();
      await prefs.setString(
        key,
        _lastAnnouncementNotifiedAt!.toIso8601String(),
      );

      final query = FirebaseFirestore.instance.collection('announcements');

      _announcementsSub = query.snapshots().listen((snapshot) async {
        DateTime latestSeen = _lastAnnouncementNotifiedAt ?? DateTime.now();
        String normalize(String s) =>
            s.trim().toUpperCase().replaceAll(RegExp(r"\s+"), ' ');
        final String userColNorm = normalize((_userCollege ?? ''));

        for (final change in snapshot.docChanges) {
          if (change.type != DocumentChangeType.added) continue;
          final data = change.doc.data();
          if (data == null) continue;

          final dynamic colField = data['college'];
          List<String> annColleges = [];
          if (colField is String) {
            annColleges = [normalize(colField)];
          } else if (colField is Iterable) {
            annColleges = colField.map((e) => normalize(e.toString())).toList();
          }
          if (userColNorm.isEmpty || annColleges.isEmpty) continue;
          if (!annColleges.contains(userColNorm)) continue;

          DateTime? createdAt;
          final rawTs =
              data['timestamp'] ?? data['createdAt'] ?? data['eventDateTime'];
          if (rawTs is Timestamp) {
            createdAt = rawTs.toDate();
          } else if (rawTs is String) {
            createdAt = DateTime.tryParse(rawTs);
          }

          if (createdAt != null &&
              createdAt.isAfter(_lastAnnouncementNotifiedAt!)) {
            final title = (data['title'] ?? 'New Announcement').toString();
            final message =
                (data['content'] ?? data['message'] ?? '').toString();
            _showAnnouncementNotification(title: title, body: message);
            if (createdAt.isAfter(latestSeen)) {
              latestSeen = createdAt;
            }
          }
        }

        if (latestSeen.isAfter(_lastAnnouncementNotifiedAt!)) {
          _lastAnnouncementNotifiedAt = latestSeen;
          final prefs = await SharedPreferences.getInstance();
          final studentNumber = prefs.getString('studentNumber') ?? '';
          final key =
              'lastAnnouncementNotifiedAt_' +
              studentNumber +
              '_' +
              _userCollege!;
          await prefs.setString(
            key,
            _lastAnnouncementNotifiedAt!.toIso8601String(),
          );
        }
      });
    } catch (_) {}
  }

  void _showAnnouncementNotification({
    required String title,
    required String body,
  }) {
    try {
      flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        'New Announcement: ' + title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'announcements_channel',
            'Announcements',
            channelDescription:
                'Notifications for new announcements matching your college',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
            enableVibration: true,
            visibility: NotificationVisibility.public,
          ),
        ),
      );
    } catch (_) {}
  }

  void _updateInternetStatus(List<ConnectivityResult> results) {
    final hasInternet = results.any((r) => r != ConnectivityResult.none);
    if (mounted) {
      setState(() {
        _hasInternet = hasInternet;
      });
      if (!hasInternet) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'No internet connection, please try again.',
              style: GoogleFonts.poppins(),
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _trackFeatureClick(String featureKey) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final studentNumber = prefs.getString('studentNumber');
      if (studentNumber == null || studentNumber.isEmpty) return;

      final latestSnap =
          await FirebaseFirestore.instance
              .collection('semester')
              .orderBy('createdAt', descending: true)
              .limit(1)
              .get();

      if (latestSnap.docs.isEmpty) return;

      final latestDoc = latestSnap.docs.first;
      final latestSemesterId = latestDoc.id;

      final lastSemesterKey = 'lastFeatureClickSemester_$studentNumber';
      final savedLastSemester = prefs.getString(lastSemesterKey);

      if (savedLastSemester != null && savedLastSemester != latestSemesterId) {
        await _initializeNewSemester(studentNumber, latestSemesterId);
      }

      await prefs.setString(lastSemesterKey, latestSemesterId);

      final semesterDocRef = FirebaseFirestore.instance
          .collection('semester')
          .doc(latestSemesterId)
          .collection('users')
          .doc(studentNumber);

      await semesterDocRef.set({
        'featureClicks': {featureKey: FieldValue.increment(1)},
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  Future<void> _initializeNewSemester(
    String studentNumber,
    String newSemester,
  ) async {
    try {
      final newSemesterDocRef = FirebaseFirestore.instance
          .collection('semester')
          .doc(newSemester)
          .collection('users')
          .doc(studentNumber);

      await newSemesterDocRef.set({
        'featureClicks': <String, dynamic>{},
        'semesterStartedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (_) {}
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      return 'Good morning,!';
    } else if (hour >= 12 && hour < 13) {
      return 'Good noon,!';
    } else if (hour >= 13 && hour < 18) {
      return 'Good afternoon,!';
    } else {
      return 'Good evening,!';
    }
  }

  String _greetingWithName() {
    final base = _getGreeting();
    if (_firstName != null && _firstName!.isNotEmpty) {
      final trimmed =
          base.endsWith('!') ? base.substring(0, base.length - 1) : base;
      return '$trimmed ${_firstName!}!';
    }
    return base;
  }

  @override
  void initState() {
    super.initState();

    flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
    const AndroidInitializationSettings androidInit =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    final InitializationSettings initSettings = InitializationSettings(
      android: androidInit,
    );
    flutterLocalNotificationsPlugin.initialize(initSettings);

    _initializeTimezone();
    _connectivity = Connectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateInternetStatus,
    );
    _checkInternet();

    _loadActivities();
    _loadFirstName();
    _loadDailyQuote();

    _shouldShowMoodChecker().then((shouldShow) async {
      if (shouldShow) {
        await _showMoodChecker();
      }
      if (mounted) {
        setState(() {
          _moodChecked = true;
        });
      }
    });
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    _announcementsSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    if (!_moodChecked) {
      return Scaffold(
        backgroundColor: const Color(0xFFF7F8FA),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFF1976D2)),
        ),
      );
    }
    return Stack(
      children: [
        Scaffold(
          key: _scaffoldKey,
          backgroundColor: const Color(0xFFF7F8FA),
          drawer: Drawer(
            child: Container(
              color: Color(0xFFF7F8FA),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        DrawerHeader(
                          margin: EdgeInsets.zero,
                          padding: EdgeInsets.zero,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Align(
                            alignment: Alignment.centerLeft,
                            child: Padding(
                              padding: const EdgeInsets.only(left: 10.0),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(
                                    'lib/images/logos/pacclogo.png',
                                    height: 42,
                                    errorBuilder:
                                        (context, error, stack) =>
                                            const SizedBox.shrink(),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    'Menu',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF22215B),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              highlightColor: Colors.blue.withOpacity(0.1),
                              splashColor: Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                              onTap: () async {
                                await HapticFeedback.lightImpact();
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    transitionDuration: const Duration(
                                      milliseconds: 600,
                                    ),
                                    pageBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                        ) => const NotePage(),
                                    transitionsBuilder: (
                                      context,
                                      animation,
                                      secondaryAnimation,
                                      child,
                                    ) {
                                      return FadeTransition(
                                        opacity: CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeInOutCubic,
                                        ),
                                        child: child,
                                      );
                                    },
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  leading: Icon(
                                    HugeIcons.strokeRoundedNoteEdit,
                                    color: Color(0xFF1976D2),
                                  ),
                                  title: Text(
                                    'Notes',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF22215B),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              highlightColor: Colors.blue.withOpacity(0.1),
                              splashColor: Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    transitionDuration: const Duration(
                                      milliseconds: 600,
                                    ),
                                    pageBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                        ) => AppointmentPage(),
                                    transitionsBuilder: (
                                      context,
                                      animation,
                                      secondaryAnimation,
                                      child,
                                    ) {
                                      return ScaleTransition(
                                        scale: CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOutBack,
                                        ),
                                        child: child,
                                      );
                                    },
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  leading: Icon(
                                    HugeIcons.strokeRoundedCalendar01,
                                    color: Color(0xFF1976D2),
                                  ),
                                  title: Text(
                                    'Appointment',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF22215B),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              highlightColor: Colors.blue.withOpacity(0.1),
                              splashColor: Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    transitionDuration: const Duration(
                                      milliseconds: 600,
                                    ),
                                    pageBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                        ) => NotificationsPage(),
                                    transitionsBuilder: (
                                      context,
                                      animation,
                                      secondaryAnimation,
                                      child,
                                    ) {
                                      return ScaleTransition(
                                        scale: CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOutBack,
                                        ),
                                        child: child,
                                      );
                                    },
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  leading: Icon(
                                    HugeIcons.strokeRoundedNotification01,
                                    color: Color(0xFF1976D2),
                                  ),
                                  title: Text(
                                    'Notifications',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF22215B),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              highlightColor: Colors.blue.withOpacity(0.1),
                              splashColor: Colors.transparent,
                              borderRadius: BorderRadius.circular(18),
                              onTap: () {
                                Navigator.pop(context);
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    transitionDuration: const Duration(
                                      milliseconds: 600,
                                    ),
                                    pageBuilder:
                                        (
                                          context,
                                          animation,
                                          secondaryAnimation,
                                        ) => const SettingsPage(),
                                    transitionsBuilder: (
                                      context,
                                      animation,
                                      secondaryAnimation,
                                      child,
                                    ) {
                                      return ScaleTransition(
                                        scale: CurvedAnimation(
                                          parent: animation,
                                          curve: Curves.easeOutBack,
                                        ),
                                        child: child,
                                      );
                                    },
                                  ),
                                );
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 8,
                                      offset: Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: ListTile(
                                  leading: Icon(
                                    HugeIcons.strokeRoundedSettings03,
                                    color: Color(0xFF1976D2),
                                  ),
                                  title: Text(
                                    'Settings',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF22215B),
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
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SizedBox(
                      width: double.infinity,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ElevatedButton.icon(
                          icon: Icon(
                            HugeIcons.strokeRoundedLogout02,
                            color: Colors.white,
                          ),
                          label: Text(
                            'Sign Out',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () async {
                            Navigator.pop(context);
                            showDialog(
                              context: context,
                              builder: (BuildContext context) {
                                return AlertDialog(
                                  backgroundColor: const Color(0xFFF7F8FA),
                                  title: Text(
                                    'Confirmation',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  content: Text(
                                    'Are you sure you want to sign out?',
                                    style: GoogleFonts.poppins(),
                                  ),
                                  actions: [
                                    TextButton(
                                      child: Text(
                                        'Cancel',
                                        style: GoogleFonts.poppins(
                                          color: Colors.black,
                                        ),
                                      ),
                                      onPressed: () => Navigator.pop(context),
                                    ),
                                    TextButton(
                                      child: Text(
                                        'Confirm',
                                        style: GoogleFonts.poppins(
                                          color: Colors.red,
                                        ),
                                      ),
                                      onPressed: () async {
                                        try {
                                          final prefs =
                                              await SharedPreferences.getInstance();
                                          final studentNumber = prefs.getString(
                                            'studentNumber',
                                          );
                                          if (studentNumber != null) {
                                            final firestore =
                                                FirebaseFirestore.instance;
                                            await firestore
                                                .collection('users')
                                                .doc(studentNumber)
                                                .update({
                                                  'isOnline': false,
                                                  'lastActive':
                                                      FieldValue.serverTimestamp(),
                                                });
                                          }
                                        } catch (e) {}
                                        final prefs =
                                            await SharedPreferences.getInstance();
                                        await prefs.setBool(
                                          'isLoggedIn',
                                          false,
                                        );

                                        if (!context.mounted) return;
                                        Navigator.of(
                                          context,
                                        ).pushNamedAndRemoveUntil(
                                          '/login',
                                          (route) => false,
                                        );
                                      },
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          appBar: AppBar(
            elevation: 0,
            backgroundColor: const Color(0xFFF7F8FA),
            leading: Padding(
              padding: const EdgeInsets.only(left: 16.0),
              child: IconButton(
                icon: Icon(
                  HugeIcons.strokeRoundedMenuTwoLine,
                  color: const Color(0xFF1976D2),
                  size: 28,
                ),
                onPressed: () {
                  _scaffoldKey.currentState?.openDrawer();
                },
              ),
            ),
            title: const SizedBox.shrink(),
            centerTitle: false,
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16.0),
                child: IconButton(
                  icon: Icon(
                    HugeIcons.strokeRoundedUserCircle02,
                    color: const Color(0xFF1976D2),
                    size: 28,
                  ),
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const ProfilePage(),
                      ),
                    );
                    if (mounted) {
                      await _loadDailyQuote();
                    }
                  },
                ),
              ),
            ],
          ),
          body: Stack(
            children: [
              SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: responsive.getSpacing(8)),
                      Text(
                        _greetingWithName(),
                        style: GoogleFonts.poppins(
                          fontSize: responsive.getFontSize(30),
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF22215B),
                        ),
                      ),
                      SizedBox(height: responsive.getSpacing(6)),
                      Text(
                        _dailyQuote ?? '',
                        style: GoogleFonts.poppins(
                          fontSize: responsive.getFontSize(16),
                          color: Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                        key: const Key('daily_quote'),
                      ),
                      SizedBox(height: responsive.getSpacing(20)),
                      GridView(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: responsive.getSpacing(16),
                          crossAxisSpacing: responsive.getSpacing(16),
                          childAspectRatio: 0.95,
                        ),
                        children: [
                          GestureDetector(
                            onTapDown:
                                (_) =>
                                    setState(() => _meditationPressed = true),
                            onTapUp:
                                (_) =>
                                    setState(() => _meditationPressed = false),
                            onTapCancel:
                                () =>
                                    setState(() => _meditationPressed = false),
                            onTap: () {
                              setState(() => _meditationPressed = false);
                              _trackFeatureClick('guidedMeditation');
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  transitionDuration: const Duration(
                                    milliseconds: 600,
                                  ),
                                  pageBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) => const GuidedPage(),
                                  transitionsBuilder: (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return ScaleTransition(
                                      scale: CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOutBack,
                                      ),
                                      child: child,
                                    );
                                  },
                                ),
                              );
                            },
                            child: _AbstractFeatureCard(
                              icon: Icons.self_improvement,
                              label: 'Guided Meditation',
                              gradientColors: const [
                                Color(0xFFBBDEFB),
                                Color(0xFF90CAF9),
                              ],
                              isPressed: _meditationPressed,
                              iconColor: Color(0xFF90CAF9),
                            ),
                          ),
                          GestureDetector(
                            onTapDown:
                                (_) => setState(() => _minigamesPressed = true),
                            onTapUp:
                                (_) =>
                                    setState(() => _minigamesPressed = false),
                            onTapCancel:
                                () => setState(() => _minigamesPressed = false),
                            onTap: () {
                              setState(() => _minigamesPressed = false);
                              _trackFeatureClick('miniGames');
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  transitionDuration: const Duration(
                                    milliseconds: 600,
                                  ),
                                  pageBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) => const GamesPage(),
                                  transitionsBuilder: (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return ScaleTransition(
                                      scale: CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOutBack,
                                      ),
                                      child: child,
                                    );
                                  },
                                ),
                              );
                            },
                            child: _AbstractFeatureCard(
                              icon: Icons.bubble_chart,
                              label: 'Mini-games',
                              gradientColors: const [
                                Color(0xFFFFA726),
                                Color(0xFFF57C00),
                              ],
                              isPressed: _minigamesPressed,
                              iconColor: const Color(0xFFF57C00),
                            ),
                          ),
                          GestureDetector(
                            onTapDown:
                                (_) => setState(() => _wellnessPressed = true),
                            onTapUp:
                                (_) => setState(() => _wellnessPressed = false),
                            onTapCancel:
                                () => setState(() => _wellnessPressed = false),
                            onTap: () {
                              setState(() => _wellnessPressed = false);
                              _trackFeatureClick('wellnessResources');
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  transitionDuration: const Duration(
                                    milliseconds: 600,
                                  ),
                                  pageBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) => const ResourcesPage(),
                                  transitionsBuilder: (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return ScaleTransition(
                                      scale: CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOutBack,
                                      ),
                                      child: child,
                                    );
                                  },
                                ),
                              );
                            },
                            child: _AbstractFeatureCard(
                              icon: Icons.spa,
                              label: 'Wellness Resources',
                              gradientColors: const [
                                Color(0xFFA5D6A7),
                                Color(0xFF2E7D32),
                              ],
                              isPressed: _wellnessPressed,
                              // Wellness
                              iconColor: const Color(0xFF2E7D32),
                            ),
                          ),
                          GestureDetector(
                            onTapDown:
                                (_) => setState(() => _quotesPressed = true),
                            onTapUp:
                                (_) => setState(() => _quotesPressed = false),
                            onTap: () {
                              setState(() => _quotesPressed = false);
                              _trackFeatureClick('quotes');
                              Navigator.of(context).push(
                                PageRouteBuilder(
                                  transitionDuration: const Duration(
                                    milliseconds: 600,
                                  ),
                                  pageBuilder:
                                      (
                                        context,
                                        animation,
                                        secondaryAnimation,
                                      ) => QuotesPage(),
                                  transitionsBuilder: (
                                    context,
                                    animation,
                                    secondaryAnimation,
                                    child,
                                  ) {
                                    return ScaleTransition(
                                      scale: CurvedAnimation(
                                        parent: animation,
                                        curve: Curves.easeOutBack,
                                      ),
                                      child: child,
                                    );
                                  },
                                ),
                              );
                            },
                            child: _AbstractFeatureCard(
                              icon: Icons.favorite,
                              label: 'Quotes',
                              gradientColors: const [
                                Color(0xFFE1BEE7),
                                Color(0xFF7E57C2),
                              ],
                              isPressed: _quotesPressed,
                              //quotes
                              iconColor: const Color(0xFF7E57C2),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _AnnouncementsSection(userCollege: _userCollege),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: SafeArea(
            child: GestureDetector(
              onTap: _showBottomSheet,
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                padding: const EdgeInsets.symmetric(
                  horizontal: 0,
                  vertical: 20,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(32),
                    topRight: Radius.circular(32),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.white,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(HugeIcons.strokeRoundedIdea01, color: Colors.white),
                    const SizedBox(width: 12),
                    Text(
                      'Activities',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.keyboard_arrow_up, color: Colors.white),
                  ],
                ),
              ),
            ),
          ),
        ),
        DraggableChatHead(
          onTap: () {
            showGeneralDialog(
              context: context,
              barrierDismissible: true,
              barrierLabel: 'Chat',
              transitionDuration: const Duration(milliseconds: 400),
              pageBuilder: (context, animation, secondaryAnimation) {
                return const SizedBox.shrink();
              },
              transitionBuilder: (
                context,
                animation,
                secondaryAnimation,
                child,
              ) {
                final curved = CurvedAnimation(
                  parent: animation,
                  curve: Curves.easeOutBack,
                );
                return ScaleTransition(
                  scale: curved,
                  child: FadeTransition(
                    opacity: curved,
                    child: Dialog(
                      insetPadding: EdgeInsets.zero,
                      backgroundColor: Colors.transparent,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(0),
                        child: Material(
                          color: Colors.white,
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.height,
                            child: ChatPage(),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
        if (!_hasInternet)
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'No internet connection, please try again.',
                      style: GoogleFonts.poppins(),
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              child: Container(
                color: Colors.black.withOpacity(0.4),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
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
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final screenWidth =
                                MediaQuery.of(context).size.width;
                            final double boxWidth = screenWidth * 0.95;
                            final double boxHeight = boxWidth * 0.8;
                            return SizedBox(
                              width: boxWidth,
                              height: boxHeight,
                              child: Lottie.asset(
                                'lib/animations/No internet connection.json',
                                repeat: true,
                                animate: true,
                                fit: BoxFit.contain,
                                alignment: Alignment.center,
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            'No Internet Connection\nPlease Try Again!',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF22215B),
                              decoration: TextDecoration.none,
                              decorationColor: Colors.transparent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _AbstractFeatureCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final List<Color>? gradientColors;
  final bool isPressed;
  final Color? iconColor;
  const _AbstractFeatureCard({
    required this.icon,
    required this.label,
    this.gradientColors,
    this.isPressed = false,
    this.iconColor,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: isPressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: gradientColors == null ? const Color(0xFF1976D2) : null,
          gradient:
              (gradientColors != null && gradientColors!.length >= 2)
                  ? LinearGradient(
                    colors: gradientColors!,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                  : null,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isPressed ? 0.10 : 0.04),
              blurRadius: isPressed ? 16 : 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 64,
              width: 64,
              decoration: const BoxDecoration(
                color: Color(0xB3FFFFFF),
                shape: BoxShape.circle,
              ),
              child: Center(child: Icon(icon, color: iconColor, size: 38)),
            ),
            const SizedBox(height: 18),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontSize: 16,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AnnouncementsSection extends StatelessWidget {
  final String? userCollege;
  const _AnnouncementsSection({Key? key, this.userCollege}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Query<Map<String, dynamic>> query = FirebaseFirestore.instance.collection(
      'announcements',
    );

    query = query.orderBy('timestamp', descending: true).limit(5);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: query.snapshots(),
      builder: (context, snapshot) {
        List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
            snapshot.hasData
                ? snapshot.data!.docs
                : <QueryDocumentSnapshot<Map<String, dynamic>>>[];

        String normalize(String s) =>
            s.trim().toUpperCase().replaceAll(RegExp(r"\s+"), ' ');
        final String userColNorm = normalize((userCollege ?? ''));
        if (userColNorm.isNotEmpty) {
          docs =
              docs.where((d) {
                final data = d.data();
                final dynamic colField = data['college'];
                if (colField == null) return false;
                if (colField is String)
                  return normalize(colField) == userColNorm;
                if (colField is Iterable) {
                  return colField
                      .map((e) => normalize(e.toString()))
                      .contains(userColNorm);
                }
                return false;
              }).toList();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Announcements',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF22215B),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(
                  color: const Color(0xFF1976D2).withOpacity(0.12),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: SizedBox(
                height: 130,
                child:
                    docs.isEmpty
                        ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              height: 40,
                              width: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFF1976D2).withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(
                                  HugeIcons.strokeRoundedPromotion,
                                  color: Color(0xFF1976D2),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'No announcements yet',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: const Color(0xFF22215B),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Check back later for updates and events.',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                        : PageView.builder(
                          itemCount: docs.length,
                          controller: PageController(viewportFraction: 1),
                          itemBuilder: (context, index) {
                            final data = docs[index].data();
                            final title =
                                (data['title'] ?? 'Announcement').toString();
                            final message =
                                (data['content'] ?? data['message'] ?? '')
                                    .toString();
                            DateTime? createdAt;
                            final raw =
                                data['timestamp'] ??
                                data['createdAt'] ??
                                data['eventDateTime'];
                            if (raw is Timestamp) {
                              createdAt = raw.toDate();
                            } else if (raw is String) {
                              createdAt = DateTime.tryParse(raw);
                            }
                            final dateLabel =
                                createdAt != null
                                    ? '${createdAt.year}-${createdAt.month.toString().padLeft(2, '0')}-${createdAt.day.toString().padLeft(2, '0')}'
                                    : '';

                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 40,
                                  width: 40,
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Center(
                                    child: Icon(
                                      HugeIcons.strokeRoundedPromotion,
                                      color: Color(0xFF1976D2),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: GoogleFonts.poppins(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF22215B),
                                              ),
                                            ),
                                          ),
                                          if (dateLabel.isNotEmpty) ...[
                                            const SizedBox(width: 8),
                                            Text(
                                              dateLabel,
                                              style: GoogleFonts.poppins(
                                                fontSize: 11,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        message,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          color: const Color(0xFF22215B),
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: Alignment.centerRight,
                                        child: FutureBuilder<SharedPreferences>(
                                          future:
                                              SharedPreferences.getInstance(),
                                          builder: (context, prefsSnap) {
                                            final prefs = prefsSnap.data;
                                            final studentNumber = prefs
                                                ?.getString('studentNumber');

                                            if (studentNumber == null ||
                                                studentNumber.isEmpty) {
                                              return ElevatedButton.icon(
                                                style: ElevatedButton.styleFrom(
                                                  backgroundColor: const Color(
                                                    0xFF1976D2,
                                                  ),
                                                  foregroundColor: Colors.white,
                                                  elevation: 0,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                  ),
                                                ),
                                                icon: const Icon(
                                                  Icons.favorite_border,
                                                  size: 18,
                                                ),
                                                label: Text(
                                                  'Interested',
                                                  style: GoogleFonts.poppins(
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                onPressed: () {
                                                  ScaffoldMessenger.of(
                                                    context,
                                                  ).showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Please sign in to express interest.',
                                                        style:
                                                            GoogleFonts.poppins(),
                                                      ),
                                                      backgroundColor:
                                                          Colors.red,
                                                    ),
                                                  );
                                                },
                                              );
                                            }

                                            final docRef = FirebaseFirestore
                                                .instance
                                                .collection('announcements')
                                                .doc(docs[index].id)
                                                .collection('interestedUsers')
                                                .doc(studentNumber);

                                            return StreamBuilder<
                                              DocumentSnapshot<
                                                Map<String, dynamic>
                                              >
                                            >(
                                              stream: docRef.snapshots(),
                                              builder: (context, snap) {
                                                final isInterested =
                                                    snap.data?.exists == true;

                                                return ElevatedButton.icon(
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        const Color(0xFF1976D2),
                                                    foregroundColor:
                                                        Colors.white,
                                                    elevation: 0,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                  ),
                                                  icon: Icon(
                                                    isInterested
                                                        ? Icons.favorite
                                                        : Icons.favorite_border,
                                                    size: 18,
                                                    color:
                                                        isInterested
                                                            ? Colors.red
                                                            : Colors.white,
                                                  ),
                                                  label: Text(
                                                    'Interested',
                                                    style: GoogleFonts.poppins(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  onPressed: () async {
                                                    if (isInterested) {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'You already marked this as interested.',
                                                            style:
                                                                GoogleFonts.poppins(),
                                                          ),
                                                          backgroundColor:
                                                              Colors.blueGrey,
                                                        ),
                                                      );
                                                      return;
                                                    }
                                                    try {
                                                      final userDoc =
                                                          await FirebaseFirestore
                                                              .instance
                                                              .collection(
                                                                'users',
                                                              )
                                                              .doc(
                                                                studentNumber,
                                                              )
                                                              .get(
                                                                const GetOptions(
                                                                  source:
                                                                      Source
                                                                          .serverAndCache,
                                                                ),
                                                              );
                                                      if (!userDoc.exists) {
                                                        ScaffoldMessenger.of(
                                                          context,
                                                        ).showSnackBar(
                                                          SnackBar(
                                                            content: Text(
                                                              'User profile not found.',
                                                              style:
                                                                  GoogleFonts.poppins(),
                                                            ),
                                                            backgroundColor:
                                                                Colors.red,
                                                          ),
                                                        );
                                                        return;
                                                      }
                                                      final u =
                                                          userDoc.data() ?? {};
                                                      final interestedData = {
                                                        'studentNumber':
                                                            studentNumber,
                                                        'fullName':
                                                            (u['fullName'] ??
                                                                    '')
                                                                .toString(),
                                                        'course':
                                                            (u['course'] ?? '')
                                                                .toString(),
                                                        'houseNumber':
                                                            (u['houseNumber'] ??
                                                                    '')
                                                                .toString(),
                                                        'street':
                                                            (u['street'] ?? '')
                                                                .toString(),
                                                        'barangay':
                                                            (u['barangay'] ??
                                                                    '')
                                                                .toString(),
                                                        'city':
                                                            (u['city'] ?? '')
                                                                .toString(),
                                                        'announcementId':
                                                            docs[index].id,
                                                        'announcementTitle':
                                                            title,
                                                        'createdAt':
                                                            FieldValue.serverTimestamp(),
                                                      };
                                                      await docRef.set(
                                                        interestedData,
                                                        SetOptions(merge: true),
                                                      );
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'Interest recorded. Thank you!',
                                                            style:
                                                                GoogleFonts.poppins(),
                                                          ),
                                                          backgroundColor:
                                                              Colors.green,
                                                        ),
                                                      );
                                                    } catch (_) {
                                                      ScaffoldMessenger.of(
                                                        context,
                                                      ).showSnackBar(
                                                        SnackBar(
                                                          content: Text(
                                                            'Failed to record interest. Please try again.',
                                                            style:
                                                                GoogleFonts.poppins(),
                                                          ),
                                                          backgroundColor:
                                                              Colors.red,
                                                        ),
                                                      );
                                                    }
                                                  },
                                                );
                                              },
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
              ),
            ),
          ],
        );
      },
    );
  }
}
