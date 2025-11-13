import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:tranquil/utils/responsive_utils.dart';

class QuotesPage extends StatefulWidget {
  const QuotesPage({Key? key}) : super(key: key);

  @override
  State<QuotesPage> createState() => _QuotesPageState();
}

class _QuotesPageState extends State<QuotesPage> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _moods = [
    'Stressed',
    'Anxious',
    'Motivated',
    'Burned Out',
    'Lazy',
    'Accomplished',
    'Overwhelmed',
    'Confused',
    'Hopeful',
    'Lonely',
    'Happy',
    'Distracted',
  ];
  String _search = '';
  int? _pressedMoodIndex;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    final filteredMoods =
        _moods
            .where((mood) => mood.toLowerCase().contains(_search.toLowerCase()))
            .toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: Icon(
            HugeIcons.strokeRoundedArrowLeft02,
            color: Color(0xFF1976D2),
            size: responsive.getIconSize(30),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Quotes for your Mood',
          style: GoogleFonts.poppins(
            color: const Color(0xFF22215B),
            fontWeight: FontWeight.bold,
            fontSize: responsive.getFontSize(20),
          ),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.getPadding(20),
          vertical: responsive.getSpacing(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(
                  responsive.getBorderRadius(16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) => setState(() => _search = value),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    HugeIcons.strokeRoundedSearch01,
                    color: Color(0xFF1976D2),
                    size: responsive.getIconSize(24),
                  ),
                  hintText: 'Search moods...',
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.grey[500],
                    fontSize: responsive.getFontSize(14),
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(
                      responsive.getBorderRadius(16),
                    ),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 0,
                    horizontal: 0,
                  ),
                ),
                style: GoogleFonts.poppins(
                  fontSize: responsive.getFontSize(16),
                  color: const Color(0xFF22215B),
                ),
              ),
            ),
            SizedBox(height: responsive.getSpacing(20)),
            Expanded(
              child:
                  filteredMoods.isEmpty
                      ? Center(
                        child: Text(
                          'No moods found.',
                          style: GoogleFonts.poppins(
                            color: Colors.grey,
                            fontSize: 16,
                          ),
                        ),
                      )
                      : ListView.separated(
                        itemCount: filteredMoods.length,
                        separatorBuilder:
                            (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final mood = filteredMoods[index];
                          final isPressed = _pressedMoodIndex == index;
                          return GestureDetector(
                            onTapDown:
                                (_) =>
                                    setState(() => _pressedMoodIndex = index),
                            onTapUp:
                                (_) => setState(() => _pressedMoodIndex = null),
                            onTapCancel:
                                () => setState(() => _pressedMoodIndex = null),
                            child: AnimatedScale(
                              scale: isPressed ? 0.97 : 1.0,
                              duration: const Duration(milliseconds: 120),
                              curve: Curves.easeOut,
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 180),
                                curve: Curves.easeOut,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white,
                                      const Color(0xFFF7F8FA),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(
                                        isPressed ? 0.08 : 0.04,
                                      ),
                                      blurRadius: isPressed ? 16 : 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  splashColor: const Color(
                                    0xFF1976D2,
                                  ).withOpacity(0.08),
                                  highlightColor: const Color(
                                    0xFF1976D2,
                                  ).withOpacity(0.04),
                                  onTap: () {
                                    setState(() => _pressedMoodIndex = null);
                                    if (mood == 'Stressed') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => StressedQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "Almost everything will work again if you unplug it for a few minutes, including you.",
                                                    'author': '- Anne Lamott',
                                                  },
                                                  {
                                                    'text':
                                                        "You don't have to control your thoughts. You just have to stop letting them control you.",
                                                    'author': '- Dan Millman',
                                                  },
                                                  {
                                                    'text':
                                                        "The greatest weapon against stress is our ability to choose one thought over another.",
                                                    'author': '- William James',
                                                  },
                                                  {
                                                    'text':
                                                        "It's not stress that kills us, it is our reaction to it.",
                                                    'author': '- Hans Selye',
                                                  },
                                                  {
                                                    'text':
                                                        "Take rest; a field that has rested gives a bountiful crop.",
                                                    'author': '- Ovid',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Anxious') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => AnxiousQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "Do not anticipate trouble, or worry about what may never happen. Keep in the sunlight.",
                                                    'author':
                                                        '- Benjamin Franklin',
                                                  },
                                                  {
                                                    'text':
                                                        "Worrying is like a rocking chair, it gives you something to do but gets you nowhere.",
                                                    'author': '- Erma Bombeck',
                                                  },
                                                  {
                                                    'text':
                                                        "You don't have to see the whole staircase, just take the first step.",
                                                    'author':
                                                        '- Martin Luther King Jr.',
                                                  },
                                                  {
                                                    'text':
                                                        "Anxiety does not empty tomorrow of its sorrows, but only empties today of its strength.",
                                                    'author':
                                                        '- Charles Spurgeon',
                                                  },
                                                  {
                                                    'text':
                                                        "Nothing diminishes anxiety faster than action.",
                                                    'author':
                                                        '- Walter Anderson',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Motivated') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => MotivatedQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "Success is the sum of small efforts, repeated day in and day out.",
                                                    'author':
                                                        '- Robert Collier',
                                                  },
                                                  {
                                                    'text':
                                                        "The future belongs to those who believe in the beauty of their dreams.",
                                                    'author':
                                                        '- Eleanor Roosevelt',
                                                  },
                                                  {
                                                    'text':
                                                        "Don't watch the clock; do what it does. Keep going.",
                                                    'author': '-Sam Levenson',
                                                  },
                                                  {
                                                    'text':
                                                        "Push yourself, because no one else is going to do it for you.",
                                                    'author': '- Unknown',
                                                  },
                                                  {
                                                    'text':
                                                        "Hard work beats talent when talent doesn't work hard.",
                                                    'author': '- Tim Notke',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Burned Out') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => BurnedOutQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "Rest is not idleness, and to lie sometimes on the grass... is by no means a waste of time.",
                                                    'author': '- John Lubbock',
                                                  },
                                                  {
                                                    'text':
                                                        "Sometimes the most productive thing you can do is relax.",
                                                    'author': '- Mark Black',
                                                  },
                                                  {
                                                    'text':
                                                        "You can't pour from an empty cup. Take care of yourself first.",
                                                    'author': '- Unknown',
                                                  },
                                                  {
                                                    'text':
                                                        "Caring for myself is not self-indulgence, it is self-preservation.",
                                                    'author': '- Audre Lorde',
                                                  },
                                                  {
                                                    'text':
                                                        "It's okay to take a break. Your worth isn't measured by how busy you are.",
                                                    'author': '- Unknown',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Lazy') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => LazyQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "You don't have to be extreme, just consistent.",
                                                    'author': '- Unknown',
                                                  },
                                                  {
                                                    'text':
                                                        "Action may not always bring happiness, but there is no happiness without action.",
                                                    'author':
                                                        '- Benjamin Disraeli',
                                                  },
                                                  {
                                                    'text':
                                                        "Start where you are. Use what you have. Do what you can.",
                                                    'author': '- Arthur Ashe',
                                                  },
                                                  {
                                                    'text':
                                                        "Don't wait. The time will never be just right.",
                                                    'author': '- Napoleon Hill',
                                                  },
                                                  {
                                                    'text':
                                                        "A year from now you may wish you had started today.",
                                                    'author': '- Karen Lamb',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Overwhelmed') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => OverwhelmedQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "You don't have to do it all today. Just breathe.",
                                                    'author': '- Unknown',
                                                  },
                                                  {
                                                    'text':
                                                        "Start where you are. Do what you can. Use what you have.",
                                                    'author': '- Arthur Ashe',
                                                  },
                                                  {
                                                    'text':
                                                        "Feelings are just visitors, let them come and go.",
                                                    'author': '- Mooji',
                                                  },
                                                  {
                                                    'text':
                                                        "The best way out is always through.",
                                                    'author': '- Robert Frost',
                                                  },
                                                  {
                                                    'text':
                                                        "Don't try to calm the storm. Calm yourself—the storm will pass.",
                                                    'author':
                                                        '- Timber Hawkeye',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Accomplished') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => AccomplishedQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "The harder you work for something, the greater you'll feel when you achieve it.",
                                                    'author': '- Unknown',
                                                  },
                                                  {
                                                    'text':
                                                        "Success is not in what you have, but who you have become.",
                                                    'author': '- Bo Bennett',
                                                  },
                                                  {
                                                    'text':
                                                        "Celebrate every tiny victory.",
                                                    'author': '- Unknown',
                                                  },
                                                  {
                                                    'text':
                                                        "What lies behind us and what lies before us are tiny matters compared to what lies within us.",
                                                    'author':
                                                        '- Ralph Waldo Emerson',
                                                  },
                                                  {
                                                    'text':
                                                        "Success is no accident. It is hard work, perseverance, learning, and sacrifice.",
                                                    'author': '- Pelé',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Confused') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => ConfusedQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "If you are sure you understand everything that is going on, you are hopelessly confused.",
                                                    'author':
                                                        '- Walter F. Mondale',
                                                  },
                                                  {
                                                    'text':
                                                        "You have to be confused before you can reach a new level of understanding.",
                                                    'author':
                                                        '- Dudley Field Malone',
                                                  },
                                                  {
                                                    'text':
                                                        "It's okay to not have all the answers. Keep asking questions.",
                                                    'author': '- Unknown',
                                                  },
                                                  {
                                                    'text':
                                                        "Confusion is a word we have invented for an order which is not understood.",
                                                    'author': '- Henry Miller',
                                                  },
                                                  {
                                                    'text':
                                                        "Sometimes the fog in our mind clears after the storm has passed.",
                                                    'author': '- Unknown',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Hopeful') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => HopefulQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "Hope is being able to see that there is light despite all of the darkness.",
                                                    'author': '- Desmond Tutu',
                                                  },
                                                  {
                                                    'text':
                                                        "Learn from yesterday, live for today, hope for tomorrow.",
                                                    'author':
                                                        '- Albert Einstein',
                                                  },
                                                  {
                                                    'text':
                                                        "Once you choose hope, anything's possible.",
                                                    'author':
                                                        '- Christopher Reeve',
                                                  },
                                                  {
                                                    'text':
                                                        "Hope is the only thing stronger than fear.",
                                                    'author':
                                                        '- Suzanne Collins',
                                                  },
                                                  {
                                                    'text':
                                                        "In the middle of difficulty lies opportunity.",
                                                    'author':
                                                        '- Albert Einstein',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Lonely') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => LonelyQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "The eternal quest of the human being is to shatter his loneliness.",
                                                    'author':
                                                        '- Norman Cousins',
                                                  },
                                                  {
                                                    'text':
                                                        "Loneliness adds beauty to life.",
                                                    'author': '- Henry Rollins',
                                                  },
                                                  {
                                                    'text':
                                                        "We're all lonely for something we don't know we're lonely for.",
                                                    'author':
                                                        '- David Foster Wallace',
                                                  },
                                                  {
                                                    'text':
                                                        "The greatest thing in the world is to know how to belong to oneself.",
                                                    'author':
                                                        '- Michel de Montaigne',
                                                  },
                                                  {
                                                    'text':
                                                        "Loneliness is the human condition. Cultivate it.",
                                                    'author': '- Janet Fitch',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Happy') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => HappyQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "For every minute you are angry you lose sixty seconds of happiness.",
                                                    'author':
                                                        '- Ralph Waldo Emerson',
                                                  },
                                                  {
                                                    'text':
                                                        "Happiness is not something ready made. It comes from your own actions.",
                                                    'author': '- Dalai Lama',
                                                  },
                                                  {
                                                    'text':
                                                        "The most important thing is to enjoy your life—to be happy—it's all that matters.",
                                                    'author':
                                                        '- Audrey Hepburn',
                                                  },
                                                  {
                                                    'text':
                                                        "Happiness is a direction, not a place.",
                                                    'author':
                                                        '- Sydney J. Harris',
                                                  },
                                                  {
                                                    'text':
                                                        "Count your age by friends, not years. Count your life by smiles, not tears.",
                                                    'author': '- John Lennon',
                                                  },
                                                ],
                                              ),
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
                                    } else if (mood == 'Distracted') {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          transitionDuration: const Duration(
                                            milliseconds: 500,
                                          ),
                                          pageBuilder:
                                              (
                                                context,
                                                animation,
                                                secondaryAnimation,
                                              ) => DistractedQuotesSliderPage(
                                                quotes: [
                                                  {
                                                    'text':
                                                        "You will never reach your destination if you stop and throw stones at every dog that barks.",
                                                    'author':
                                                        '- Winston Churchill',
                                                  },
                                                  {
                                                    'text':
                                                        "Focus is the art of knowing what to ignore.",
                                                    'author': '- James Clear',
                                                  },
                                                  {
                                                    'text':
                                                        "The successful warrior is the average man, with laser-like focus.",
                                                    'author': '- Bruce Lee',
                                                  },
                                                  {
                                                    'text':
                                                        "Starve your distractions, feed your focus.",
                                                    'author': '- Unknown',
                                                  },
                                                  {
                                                    'text':
                                                        "You can't do big things if you're distracted by small things.",
                                                    'author': '- Unknown',
                                                  },
                                                ],
                                              ),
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
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 2,
                                      horizontal: 2,
                                    ),
                                    child: ListTile(
                                      leading: Icon(
                                        HugeIcons.strokeRoundedQuotes,
                                        color: Color(0xFF1976D2),
                                      ),
                                      title: Text(
                                        mood,
                                        style: GoogleFonts.poppins(
                                          color: const Color(0xFF22215B),
                                          fontWeight: FontWeight.w600,
                                          fontSize: 17,
                                        ),
                                      ),
                                      trailing: const Icon(
                                        HugeIcons.strokeRoundedArrowRight01,
                                        color: Color(0xFF1976D2),
                                        size: 25,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _setupCalmTts(FlutterTts tts) async {
  try {
    await tts.setLanguage('en-US');

 
    await tts.setSpeechRate(0.47);

   
    await tts.setPitch(1.0);

   
    await tts.setVolume(1.0);

    
    try {
      await tts.setSharedInstance(true);
      await tts.awaitSpeakCompletion(true);

    
      await tts.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
          IosTextToSpeechAudioCategoryOptions.duckOthers,
          IosTextToSpeechAudioCategoryOptions.allowBluetooth,
          IosTextToSpeechAudioCategoryOptions.allowBluetoothA2DP,
          IosTextToSpeechAudioCategoryOptions.defaultToSpeaker,
        ],
        IosTextToSpeechAudioMode.spokenAudio,
      );


      await tts.setSilence(0); 
      await tts.awaitSynthCompletion(true);
    } catch (_) {
      
    }

    final voicesDynamic = await tts.getVoices;
    if (voicesDynamic is List) {
      final voices = voicesDynamic
          .whereType<dynamic>()
          .map((v) => Map<String, dynamic>.from(v as Map))
          .toList(growable: false);

    
      final preferredNamePatterns = RegExp(
        r"neural|premium|enhanced|wavenet|studio|"
        r"google|cloud|polyglot|"
        r"samantha|alex|daniel|karen|moira|tessa|siri|"
        r"ava|nicky|fiona|kate|victoria|allison|susan|"
        r"en-us-neural|en-us-wavenet|en-us-journey|en-us-studio|"
        r"en-us-standard|en-gb-neural|"
        r"english.*premium|english.*enhanced|english.*natural",
        caseSensitive: false,
      );

      Map<String, dynamic> selected = {};

    
      selected = voices.firstWhere((v) {
        final name = (v['name'] ?? '').toString().toLowerCase();
        final quality = (v['quality'] ?? '').toString().toLowerCase();
        final locale = (v['locale'] ?? '').toString().toLowerCase();

        final isEnglish =
            locale.startsWith('en-') || locale == 'en_us' || locale == 'en';

        final isNeuralOrWavenet =
            name.contains('neural') ||
            name.contains('wavenet') ||
            name.contains('studio') ||
            name.contains('journey') ||
            quality.contains('neural');

        return isEnglish && isNeuralOrWavenet;
      }, orElse: () => {});

    
      if (selected.isEmpty) {
        selected = voices.firstWhere((v) {
          final name = (v['name'] ?? '').toString().toLowerCase();
          final quality = (v['quality'] ?? '').toString().toLowerCase();
          final locale = (v['locale'] ?? '').toString().toLowerCase();

          final isEnglish =
              locale.startsWith('en-') || locale == 'en_us' || locale == 'en';

          final isPremium =
              name.contains('premium') ||
              name.contains('enhanced') ||
              quality.contains('premium') ||
              quality.contains('enhanced') ||
              quality.contains('high');

          return isEnglish && isPremium;
        }, orElse: () => {});
      }

 
      if (selected.isEmpty) {
        selected = voices.firstWhere((v) {
          final locale = (v['locale'] ?? '').toString().toLowerCase();
          final name = (v['name'] ?? '').toString();

          final isEnglish =
              locale.startsWith('en-') || locale == 'en_us' || locale == 'en';

          return isEnglish && preferredNamePatterns.hasMatch(name);
        }, orElse: () => {});
      }

    
      if (selected.isEmpty) {
        selected = voices.firstWhere((v) {
          final locale = (v['locale'] ?? '').toString().toLowerCase();
          return locale.startsWith('en-') ||
              locale == 'en_us' ||
              locale == 'en';
        }, orElse: () => {});
      }

      if (selected.isNotEmpty) {
        final voicePayload = <String, String>{
          if (selected['name'] != null) 'name': selected['name'].toString(),
          if (selected['locale'] != null)
            'locale': selected['locale'].toString(),
          if (selected['id'] != null) 'id': selected['id'].toString(),
        };
        if (voicePayload.isNotEmpty) {
          await tts.setVoice(voicePayload);
        }
      }
    }
  } catch (_) {}
}

class StressedQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const StressedQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<StressedQuotesSliderPage> createState() =>
      _StressedQuotesSliderPageState();
}

class _StressedQuotesSliderPageState extends State<StressedQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFEDF6FA),
          body: Stack(
            children: [
              Positioned(
                top: -60,
                left: -40,
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB3E5FC).withOpacity(0.45),
                    borderRadius: BorderRadius.circular(90),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB3E5FC).withOpacity(0.25),
                        blurRadius: 60,
                        spreadRadius: 20,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 80,
                right: -60,
                child: Container(
                  width: 140,
                  height: 140,
                  decoration: BoxDecoration(
                    color: const Color(0xFF81D4FA).withOpacity(0.35),
                    borderRadius: BorderRadius.circular(70),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF81D4FA).withOpacity(0.18),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 60,
                left: -30,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB39DDB).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB39DDB).withOpacity(0.12),
                        blurRadius: 30,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.max,
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          mainAxisSize: MainAxisSize.max,
                          children: [
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Quotes',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 26,
                                  letterSpacing: 1.2,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            const SizedBox(width: 8),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Take a deep breath',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnxiousQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const AnxiousQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<AnxiousQuotesSliderPage> createState() =>
      _AnxiousQuotesSliderPageState();
}

class _AnxiousQuotesSliderPageState extends State<AnxiousQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();
    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFE8F5E9),
          body: Stack(
            children: [
              Positioned(
                top: 40,
                left: 30,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB2DFDB).withOpacity(0.38),
                    borderRadius: BorderRadius.circular(60),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB2DFDB).withOpacity(0.18),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 180,
                right: 10,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFF80CBC4).withOpacity(0.32),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF80CBC4).withOpacity(0.14),
                        blurRadius: 30,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                right: 40,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFF90CAF9).withOpacity(0.22),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF90CAF9).withOpacity(0.10),
                        blurRadius: 20,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                left: 60,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB2DFDB).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB2DFDB).withOpacity(0.10),
                        blurRadius: 18,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.4,
                left: MediaQuery.of(context).size.width * 0.35,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF80CBC4).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF80CBC4).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'You are safe right now.',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MotivatedQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const MotivatedQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<MotivatedQuotesSliderPage> createState() =>
      _MotivatedQuotesSliderPageState();
}

class _MotivatedQuotesSliderPageState extends State<MotivatedQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFFFF8E1),
          body: Stack(
            children: [
              Positioned(
                top: 20,
                right: 30,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE082).withOpacity(0.33),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFE082).withOpacity(0.13),
                        blurRadius: 28,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 180,
                left: 40,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC80).withOpacity(0.29),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFCC80).withOpacity(0.12),
                        blurRadius: 22,
                        spreadRadius: 7,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                left: 10,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFAB91).withOpacity(0.21),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFAB91).withOpacity(0.09),
                        blurRadius: 16,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                right: 80,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE082).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFE082).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.6,
                right: MediaQuery.of(context).size.width * 0.18,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC80).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFCC80).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    "Keep going, you're on the right path.",
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BurnedOutQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const BurnedOutQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<BurnedOutQuotesSliderPage> createState() =>
      _BurnedOutQuotesSliderPageState();
}

class _BurnedOutQuotesSliderPageState extends State<BurnedOutQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFF3F0FF),
          body: Stack(
            children: [
              Positioned(
                top: 60,
                left: -50,
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB39DDB).withOpacity(0.32),
                    borderRadius: BorderRadius.circular(60),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB39DDB).withOpacity(0.18),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 200,
                right: -40,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFF90CAF9).withOpacity(0.22),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF90CAF9).withOpacity(0.12),
                        blurRadius: 30,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 100,
                left: 40,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB0BEC5).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB0BEC5).withOpacity(0.10),
                        blurRadius: 18,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                right: 60,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1C4E9).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD1C4E9).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.55,
                left: MediaQuery.of(context).size.width * 0.15,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB0BEC5).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB0BEC5).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'You deserve to rest.',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LazyQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const LazyQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<LazyQuotesSliderPage> createState() => _LazyQuotesSliderPageState();
}

class _LazyQuotesSliderPageState extends State<LazyQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFE3F2FD),
          body: Stack(
            children: [
              Positioned(
                top: 90,
                left: 30,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFF81D4FA).withOpacity(0.30),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF81D4FA).withOpacity(0.15),
                        blurRadius: 30,
                        spreadRadius: 8,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 260,
                right: 50,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB3E5FC).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB3E5FC).withOpacity(0.12),
                        blurRadius: 22,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 160,
                left: 10,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4FC3F7).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF4FC3F7).withOpacity(0.10),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 60,
                left: 100,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB2EBF2).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB2EBF2).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.35,
                left: MediaQuery.of(context).size.width * 0.65,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC80).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFCC80).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Small steps still move you forward.',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class OverwhelmedQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const OverwhelmedQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<OverwhelmedQuotesSliderPage> createState() =>
      _OverwhelmedQuotesSliderPageState();
}

class _OverwhelmedQuotesSliderPageState
    extends State<OverwhelmedQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFE8F5E9),
          body: Stack(
            children: [
              Positioned(
                top: 40,
                right: 40,
                child: Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    color: const Color(0xFFA5D6A7).withOpacity(0.32),
                    borderRadius: BorderRadius.circular(55),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFA5D6A7).withOpacity(0.18),
                        blurRadius: 36,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 220,
                left: 60,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB2EBF2).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB2EBF2).withOpacity(0.12),
                        blurRadius: 22,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 140,
                left: 90,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFF80CBC4).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF80CBC4).withOpacity(0.10),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 60,
                right: 120,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB3E5FC).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB3E5FC).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.55,
                left: MediaQuery.of(context).size.width * 0.12,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFA5D6A7).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFA5D6A7).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'You are doing your best, and that is enough.',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AccomplishedQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const AccomplishedQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<AccomplishedQuotesSliderPage> createState() =>
      _AccomplishedQuotesSliderPageState();
}

class _AccomplishedQuotesSliderPageState
    extends State<AccomplishedQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFFFFDE7),
          body: Stack(
            children: [
              Positioned(
                top: 60,
                left: 60,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9C4).withOpacity(0.32),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFF9C4).withOpacity(0.18),
                        blurRadius: 36,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 200,
                right: 40,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFECB3).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFECB3).withOpacity(0.12),
                        blurRadius: 22,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                right: 80,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF176).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFF176).withOpacity(0.10),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                left: 100,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9C4).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFF9C4).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.5,
                left: MediaQuery.of(context).size.width * 0.18,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDE7).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFFDE7).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'You earned this moment. Enjoy it!',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ConfusedQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const ConfusedQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<ConfusedQuotesSliderPage> createState() =>
      _ConfusedQuotesSliderPageState();
}

class _ConfusedQuotesSliderPageState extends State<ConfusedQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFEDE7F6),
          body: Stack(
            children: [
              Positioned(
                top: 80,
                right: 30,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB39DDB).withOpacity(0.32),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB39DDB).withOpacity(0.18),
                        blurRadius: 36,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 220,
                left: 40,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFF90CAF9).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF90CAF9).withOpacity(0.12),
                        blurRadius: 22,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 140,
                left: 90,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB0BEC5).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB0BEC5).withOpacity(0.10),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 60,
                right: 120,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1C4E9).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFD1C4E9).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.38,
                right: MediaQuery.of(context).size.width * 0.18,
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB39DDB).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB39DDB).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    "It's okay to not have all the answers yet.",
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HopefulQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const HopefulQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<HopefulQuotesSliderPage> createState() =>
      _HopefulQuotesSliderPageState();
}

class _HopefulQuotesSliderPageState extends State<HopefulQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFE3FCEC),
          body: Stack(
            children: [
              Positioned(
                top: 70,
                left: 40,
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB2EBF2).withOpacity(0.32),
                    borderRadius: BorderRadius.circular(50),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB2EBF2).withOpacity(0.18),
                        blurRadius: 36,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 200,
                right: 60,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9C4).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFF9C4).withOpacity(0.12),
                        blurRadius: 22,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                left: 80,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFF81D4FA).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF81D4FA).withOpacity(0.10),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                right: 100,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE1F5FE).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE1F5FE).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.42,
                left: MediaQuery.of(context).size.width * 0.22,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFDE7).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFFDE7).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Hope grows here.',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LonelyQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const LonelyQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<LonelyQuotesSliderPage> createState() => _LonelyQuotesSliderPageState();
}

class _LonelyQuotesSliderPageState extends State<LonelyQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFFCE4EC),
          body: Stack(
            children: [
              Positioned(
                top: 100,
                right: 50,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8BBD0).withOpacity(0.32),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF8BBD0).withOpacity(0.18),
                        blurRadius: 36,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 240,
                left: 60,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFCE93D8).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFCE93D8).withOpacity(0.12),
                        blurRadius: 22,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                right: 80,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB3E5FC).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB3E5FC).withOpacity(0.10),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                left: 100,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8BBD0).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFF8BBD0).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.48,
                right: MediaQuery.of(context).size.width * 0.18,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFCE4EC).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFCE4EC).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'You are not alone.',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class HappyQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const HappyQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<HappyQuotesSliderPage> createState() => _HappyQuotesSliderPageState();
}

class _HappyQuotesSliderPageState extends State<HappyQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFFFF9C4),
          body: Stack(
            children: [
              Positioned(
                top: 60,
                left: 80,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF176).withOpacity(0.32),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFF176).withOpacity(0.18),
                        blurRadius: 36,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 200,
                right: 60,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCC80).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFCC80).withOpacity(0.12),
                        blurRadius: 22,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                left: 100,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9C4).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFF9C4).withOpacity(0.10),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                right: 100,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFCDD2).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFCDD2).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.38,
                right: MediaQuery.of(context).size.width * 0.22,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF9C4).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFFF9C4).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Let your happiness shine.',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DistractedQuotesSliderPage extends StatefulWidget {
  final List<Map<String, String>> quotes;
  const DistractedQuotesSliderPage({Key? key, required this.quotes})
    : super(key: key);

  @override
  State<DistractedQuotesSliderPage> createState() =>
      _DistractedQuotesSliderPageState();
}

class _DistractedQuotesSliderPageState
    extends State<DistractedQuotesSliderPage> {
  int _currentPage = 0;
  late final PageController _controller;
  double _dragOffset = 0.0;
  static const double _dragThreshold = 120.0;
  late FlutterTts _flutterTts;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _flutterTts = FlutterTts();

    _setupCalmTts(_flutterTts);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    setState(() {
      _dragOffset += details.delta.dy;
    });
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_dragOffset > _dragThreshold) {
      Navigator.pop(context);
    } else {
      setState(() {
        _dragOffset = 0.0;
      });
    }
  }

  void _onPageChanged(int i) {
    setState(() {
      _currentPage = i;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onVerticalDragUpdate: _onVerticalDragUpdate,
      onVerticalDragEnd: _onVerticalDragEnd,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        transform: Matrix4.translationValues(0, _dragOffset, 0),
        curve: Curves.easeOut,
        child: Scaffold(
          backgroundColor: const Color(0xFFE3F2FD),
          body: Stack(
            children: [
              Positioned(
                top: 90,
                right: 40,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: const Color(0xFF81D4FA).withOpacity(0.32),
                    borderRadius: BorderRadius.circular(45),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF81D4FA).withOpacity(0.18),
                        blurRadius: 36,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 220,
                left: 80,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB2EBF2).withOpacity(0.25),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB2EBF2).withOpacity(0.12),
                        blurRadius: 22,
                        spreadRadius: 6,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                left: 60,
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: const Color(0xFFB0BEC5).withOpacity(0.20),
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFB0BEC5).withOpacity(0.10),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 40,
                right: 120,
                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    color: const Color(0xFF90CAF9).withOpacity(0.18),
                    borderRadius: BorderRadius.circular(35),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF90CAF9).withOpacity(0.08),
                        blurRadius: 12,
                        spreadRadius: 3,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: MediaQuery.of(context).size.height * 0.44,
                left: MediaQuery.of(context).size.width * 0.18,
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE3F2FD).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFE3F2FD).withOpacity(0.07),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                ),
              ),

              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 16,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Quotes',
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontWeight: FontWeight.bold,
                          fontSize: 26,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              Center(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: widget.quotes.length,
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) {
                    final quote = widget.quotes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 80,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Spacer(),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                quote['text'] ?? '',
                                style: GoogleFonts.poppins(
                                  color: const Color(0xFF22215B),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w400,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              IconButton(
                                icon: Icon(
                                  HugeIcons.strokeRoundedVolumeHigh,
                                  color: Color(0xFF1976D2),
                                ),
                                onPressed: () async {
                                  await _flutterTts.stop();
                                  await _flutterTts.speak(quote['text'] ?? '');
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          if ((quote['author'] ?? '').isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 24.0),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  quote['author']!,
                                  style: GoogleFonts.poppins(
                                    color: const Color(
                                      0xFF1976D2,
                                    ).withOpacity(0.7),
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          const Spacer(),
                        ],
                      ),
                    );
                  },
                ),
              ),

              Positioned(
                bottom: 60,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    widget.quotes.length,
                    (i) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: _currentPage == i ? 18 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color:
                            _currentPage == i
                                ? const Color(0xFF22215B)
                                : const Color(0xFF1976D2).withOpacity(0.25),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),

              Positioned(
                bottom: 24,
                left: 0,
                right: 0,
                child: Center(
                  child: Text(
                    'Focus brings freedom.',
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF1976D2).withOpacity(0.7),
                      fontSize: 15,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
