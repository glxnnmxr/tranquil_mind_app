import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class NotePage extends StatefulWidget {
  const NotePage({Key? key}) : super(key: key);

  @override
  State<NotePage> createState() => _NotePageState();
}

class _NotePageState extends State<NotePage> {
  List<Map<String, String>> _notes = [];
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String? _studentNumber;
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
    _loadStudentNumber();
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

  Future<void> _loadStudentNumber() async {
    final prefs = await SharedPreferences.getInstance();
    _studentNumber = prefs.getString('studentNumber');
    if (_studentNumber != null) {
      _loadNotes();
    }
  }

  Future<void> _loadNotes() async {
    if (_studentNumber == null) return;

    try {
      final snapshot =
          await _firestore
              .collection('users')
              .doc(_studentNumber)
              .collection('notes')
              .orderBy('createdAt', descending: true)
              .get();

      if (mounted) {
        setState(() {
          _notes =
              snapshot.docs.map((doc) {
                final data = doc.data();
                return <String, String>{
                  'id': doc.id,
                  'title': (data['title'] ?? '').toString(),
                  'content': (data['content'] ?? '').toString(),
                };
              }).toList();
        });
      }
    } catch (e) {
      print('Error loading notes: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading notes: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveNote(Map<String, String> note, {String? noteId}) async {
    if (_studentNumber == null) return;

    try {
      final noteData = {
        'title': note['title'] ?? '',
        'content': note['content'] ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (noteId != null) {
        await _firestore
            .collection('users')
            .doc(_studentNumber)
            .collection('notes')
            .doc(noteId)
            .update({
              'title': note['title'] ?? '',
              'content': note['content'] ?? '',
              'updatedAt': FieldValue.serverTimestamp(),
            });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Note updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        await _firestore
            .collection('users')
            .doc(_studentNumber)
            .collection('notes')
            .add(noteData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Note created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      print('Error saving note: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving note: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _deleteNoteFromFirestore(String noteId) async {
    if (_studentNumber == null) return;

    try {
      await _firestore
          .collection('users')
          .doc(_studentNumber)
          .collection('notes')
          .doc(noteId)
          .delete();
    } catch (e) {
      print('Error deleting note: $e');
    }
  }

  void _addOrEditNote({Map<String, String>? note, int? index}) async {
    final titleController = TextEditingController(text: note?['title'] ?? '');
    final contentController = TextEditingController(
      text: note?['content'] ?? '',
    );
    final isEditing = note != null && index != null;
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 8,
            title: Center(
              child: Text(
                isEditing ? 'Edit Note' : 'New Note',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF22215B),
                  fontSize: 22,
                ),
              ),
            ),
            content: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: titleController,
                      decoration: InputDecoration(
                        labelText: 'Title',
                        labelStyle: GoogleFonts.poppins(
                          color: Color(0xFF22215B),
                        ),
                        filled: true,
                        fillColor: Color(0xFFF7F8FA),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Color(0xFF1976D2)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Color(0xFF1976D2).withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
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
                      style: GoogleFonts.poppins(color: Color(0xFF22215B)),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: contentController,
                      decoration: InputDecoration(
                        labelText: 'Content',
                        labelStyle: GoogleFonts.poppins(
                          color: Color(0xFF22215B),
                        ),
                        filled: true,
                        fillColor: Color(0xFFF7F8FA),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: Color(0xFF1976D2)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(
                            color: Color(0xFF1976D2).withOpacity(0.2),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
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
                      style: GoogleFonts.poppins(color: Color(0xFF22215B)),
                      minLines: 3,
                      maxLines: 8,
                    ),
                  ],
                ),
              ),
            ),
            actionsPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            actionsAlignment: MainAxisAlignment.spaceBetween,
            actions: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Color(0xFF22215B),
                        side: BorderSide(color: Color(0xFF1976D2)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF1976D2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      onPressed: () {
                        if (titleController.text.trim().isNotEmpty) {
                          Navigator.pop(context, {
                            'title': titleController.text.trim(),
                            'content': contentController.text.trim(),
                          });
                        }
                      },
                      child: Text(
                        isEditing ? 'Update' : 'Create',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
    );
    if (result != null) {
      if (isEditing) {
        final noteId = note['id'];
        await _saveNote(result, noteId: noteId);
        setState(() {
          _notes[index] = {...result, 'id': noteId!};
        });
      } else {
        await _saveNote(result);
        await _loadNotes();
      }
    }
  }

  void _showNote(Map<String, String> note, int index) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 8,
            title: Center(
              child: Text(
                note['title'] ?? '',
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF22215B),
                  fontSize: 22,
                ),
              ),
            ),
            content: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                note['content'] ?? '',
                style: GoogleFonts.poppins(
                  color: Color(0xFF22215B),
                  fontSize: 16,
                ),
              ),
            ),
            actionsPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 10,
            ),
            actionsAlignment: MainAxisAlignment.spaceBetween,
            actions: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Color(0xFF22215B),
                        side: BorderSide(color: Color(0xFF1976D2)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        'Close',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF1976D2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        elevation: 0,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _addOrEditNote(note: note, index: index);
                      },
                      child: Text(
                        'Edit',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
    );
  }

  void _deleteNote(int index) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: Colors.white,
            title: Text(
              'Delete Note',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: Color(0xFF22215B),
              ),
            ),
            content: Text(
              'Are you sure you want to delete this note?',
              style: GoogleFonts.poppins(color: Color(0xFF22215B)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: GoogleFonts.poppins(color: Color(0xFF22215B)),
                ),
              ),
              TextButton(
                onPressed: () async {
                  final noteId = _notes[index]['id'];
                  if (noteId != null) {
                    await _deleteNoteFromFirestore(noteId);
                  }
                  setState(() {
                    _notes.removeAt(index);
                  });
                  Navigator.pop(context);
                },
                child: Text(
                  'Delete',
                  style: GoogleFonts.poppins(color: Colors.red),
                ),
              ),
            ],
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Stack(
      children: [
        Scaffold(
          backgroundColor: Color(0xFFF7F8FA),
          appBar: AppBar(
            title: Text(
              'Notes',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF22215B),
                fontSize: responsive.getFontSize(18),
              ),
            ),
            backgroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Color(0xFF1976D2)),
            elevation: 0,
            centerTitle: false,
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
            automaticallyImplyLeading: false,
          ),
          body:
              _notes.isEmpty
                  ? Center(
                    child: Text(
                      'No notes yet. Tap + to add a note.',
                      style: GoogleFonts.poppins(
                        color: Color(0xFF22215B),
                        fontSize: responsive.getFontSize(16),
                      ),
                    ),
                  )
                  : ListView.builder(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.getPadding(16),
                      vertical: responsive.getSpacing(24),
                    ),
                    itemCount: _notes.length,
                    itemBuilder: (context, index) {
                      final note = _notes[index];
                      return Card(
                        elevation: responsive.getElevation(1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            responsive.getBorderRadius(12),
                          ),
                        ),
                        color: Colors.white,
                        margin: EdgeInsets.only(
                          bottom: responsive.getSpacing(16),
                        ),
                        child: ListTile(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: responsive.getPadding(20),
                            vertical: responsive.getSpacing(12),
                          ),
                          title: Text(
                            note['title'] ?? '',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w600,
                              fontSize: responsive.getFontSize(15),
                              color: Color(0xFF22215B),
                            ),
                          ),
                          subtitle: Text(
                            (note['content'] ?? '').isEmpty
                                ? ''
                                : (note['content']!.length > 50
                                    ? note['content']!.substring(0, 50) + '...'
                                    : note['content']!),
                            style: GoogleFonts.poppins(
                              fontSize: responsive.getFontSize(13),
                              color: Color(0xFF22215B),
                            ),
                          ),
                          onTap: () => _showNote(note, index),
                          trailing: IconButton(
                            icon: const Icon(
                              HugeIcons.strokeRoundedDelete02,
                              color: Colors.red,
                            ),
                            onPressed: () => _deleteNote(index),
                          ),
                        ),
                      );
                    },
                  ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _addOrEditNote(),
            backgroundColor: Colors.white,
            child: const Icon(
              HugeIcons.strokeRoundedAdd01,
              color: const Color(0xFF1976D2),
            ),
            elevation: 2,
          ),
          floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }
}
