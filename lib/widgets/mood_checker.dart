import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';

class MoodChecker extends StatefulWidget {
  const MoodChecker({Key? key}) : super(key: key);

  @override
  State<MoodChecker> createState() => _MoodCheckerState();
}

class _MoodCheckerState extends State<MoodChecker> {
  String? selectedMood;
  bool _isDropdownActive = false;

  final List<Map<String, dynamic>> moods = [
    {'emoji': '😊', 'text': 'Happy'},
    {'emoji': '😔', 'text': 'Sad'},
    {'emoji': '😴', 'text': 'Tired'},
    {'emoji': '😃', 'text': 'Excited'},
    {'emoji': '😌', 'text': 'Calm'},
    {'emoji': '😢', 'text': 'Stressed'},
  ];

  @override
  Widget build(BuildContext context) {
    // App-aligned color palette
    const primaryBlue = Color(0xFF1976D2);
    const lightBlue = Color(0xFF64B5F6);
    const textDark = Color(0xFF22215B);
    const surface = Colors.white;
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 140,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(18),
                child: Lottie.network(
                  'https://lottie.host/62e32d18-9aa6-44cb-aa33-f09497437098/p21kmaaPbK.json',
                  fit: BoxFit.contain,
                  repeat: true,
                  animate: true,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Hello, how are you feeling today?',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            AnimatedScale(
              duration: const Duration(milliseconds: 120),
              curve: Curves.easeOut,
              scale: _isDropdownActive ? 0.98 : 1.0,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Colors.white, Color(0xFFF3F8FE)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  border: Border.all(
                    color:
                        _isDropdownActive
                            ? primaryBlue
                            : primaryBlue.withOpacity(0.25),
                    width: _isDropdownActive ? 2 : 1,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color:
                          _isDropdownActive
                              ? primaryBlue.withOpacity(0.16)
                              : primaryBlue.withOpacity(0.08),
                      blurRadius: _isDropdownActive ? 12 : 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: DropdownButton<String>(
                  isExpanded: true,
                  value: selectedMood,
                  hint: Text(
                    'Select your mood',
                    style: GoogleFonts.poppins(color: Colors.grey[600]),
                  ),
                  underline: const SizedBox(),
                  icon: AnimatedRotation(
                    turns: _isDropdownActive ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    child: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: primaryBlue,
                    ),
                  ),
                  style: GoogleFonts.poppins(color: textDark),
                  items:
                      moods.map((mood) {
                        return DropdownMenuItem<String>(
                          value: mood['text'],
                          child: Row(
                            children: [
                              Text(
                                mood['emoji'],
                                style: const TextStyle(fontSize: 24),
                              ),
                              const SizedBox(width: 12),
                              Text(
                                mood['text'],
                                style: GoogleFonts.poppins(color: textDark),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                  onTap: () {
                    setState(() => _isDropdownActive = true);
                    Future.delayed(const Duration(milliseconds: 350), () {
                      if (mounted) {
                        setState(() => _isDropdownActive = false);
                      }
                    });
                  },
                  onChanged: (value) {
                    setState(() {
                      selectedMood = value;
                      _isDropdownActive = false;
                    });
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Save button
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [lightBlue, primaryBlue],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: primaryBlue.withOpacity(0.18),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                        shadowColor: Colors.transparent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed:
                          selectedMood == null
                              ? null
                              : () => Navigator.pop(context, selectedMood),
                      child: Text(
                        'Save',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.bold,
                          color: surface,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
