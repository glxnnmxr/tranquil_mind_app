import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import '../models/shared_content.dart';
import '../services/shared_content_service.dart';
import '../widgets/shared_content_card.dart';
import 'add_content_page.dart';
import 'package:tranquil/utils/responsive_utils.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class ResourcesPage extends StatefulWidget {
  const ResourcesPage({Key? key}) : super(key: key);

  @override
  State<ResourcesPage> createState() => _ResourcesPageState();
}

class _ResourcesPageState extends State<ResourcesPage> {
  String _selectedCategory = 'ALL';
  final List<String> _categories = [
    'ALL',
    'TIPS',
    'TECHNIQUES',
    'GUIDE',
    'HABITS',
  ];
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

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF7F8FA),
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                HugeIcons.strokeRoundedArrowLeft02,
                color: Color(0xFF1976D2),
                size: responsive.getIconSize(30),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Wellness Resources',
              style: GoogleFonts.poppins(
                color: const Color(0xFF22215B),
                fontWeight: FontWeight.bold,
                fontSize: responsive.getFontSize(18),
              ),
            ),
            centerTitle: true,
          ),

          body: Column(
            children: [
              //category Filter
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: responsive.getPadding(20),
                  vertical: responsive.getSpacing(16),
                ),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children:
                        _categories.map((category) {
                          final isSelected = _selectedCategory == category;
                          return GestureDetector(
                            onTap:
                                () => setState(
                                  () => _selectedCategory = category,
                                ),
                            child: Container(
                              margin: EdgeInsets.only(
                                right: responsive.getSpacing(12),
                              ),
                              padding: EdgeInsets.symmetric(
                                horizontal: responsive.getPadding(16),
                                vertical: responsive.getSpacing(8),
                              ),
                              decoration: BoxDecoration(
                                color:
                                    isSelected
                                        ? const Color(0xFF1976D2)
                                        : Colors.white,
                                borderRadius: BorderRadius.circular(
                                  responsive.getBorderRadius(20),
                                ),
                                border: Border.all(
                                  color:
                                      isSelected
                                          ? const Color(0xFF1976D2)
                                          : Colors.grey.withOpacity(0.3),
                                ),
                              ),
                              child: Text(
                                category,
                                style: GoogleFonts.poppins(
                                  color:
                                      isSelected
                                          ? Colors.white
                                          : const Color(0xFF22215B),
                                  fontWeight: FontWeight.w600,
                                  fontSize: responsive.getFontSize(12),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                  ),
                ),
              ),

              //content
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.getPadding(20),
                  ),
                  child:
                      _selectedCategory == 'ALL'
                          ? _buildSharedContentList()
                          : _buildCategoryContent(),
                ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed:
                () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AddContentPage(),
                  ),
                ),
            backgroundColor: const Color(0xFF1976D2),
            child: Icon(
              Icons.add,
              color: Colors.white,
              size: responsive.getIconSize(28),
            ),
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }

  void _showMentalHealthTipsModal(BuildContext context) {
    final responsive = context.responsive;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.85,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder:
                (context, scrollController) => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(responsive.getBorderRadius(24)),
                      topRight: Radius.circular(responsive.getBorderRadius(24)),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: responsive.getElevation(16),
                        offset: Offset(0, -responsive.getSpacing(4)),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: EdgeInsets.all(responsive.getPadding(24)),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: responsive.scaleWidth(60),
                            height: responsive.scaleHeight(6),
                            margin: EdgeInsets.only(
                              bottom: responsive.getSpacing(18),
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(
                                responsive.getBorderRadius(8),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: responsive.getSpacing(8)),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            responsive.getBorderRadius(18),
                          ),
                          child: Image.asset(
                            'lib/images/meditate.png',
                            height: responsive.scaleHeight(250),
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        SizedBox(height: responsive.getSpacing(20)),
                        Text(
                          '6 mental health tips psychologists use',
                          style: GoogleFonts.poppins(
                            fontSize: responsive.getFontSize(22),
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF22215B),
                          ),
                        ),
                        SizedBox(height: responsive.getSpacing(4)),
                        Text(
                          'Research shows the importance of having a routine, exercising, and meditation.',
                          style: GoogleFonts.poppins(
                            fontSize: responsive.getFontSize(15),
                            color: Colors.black87,
                          ),
                        ),
                        SizedBox(height: responsive.getSpacing(2)),
                        Text(
                          'Date created: November 14, 2022',
                          style: GoogleFonts.poppins(
                            fontSize: responsive.getFontSize(12),
                            color: Colors.grey,
                          ),
                        ),
                        SizedBox(height: responsive.getSpacing(18)),
                        Text(
                          "We all know that self-care is important. When we practice self-care it sends back the message that we are worth the time and effort. Yet somehow, it's still hard to carve out time for ourselves. If you could fit just one self-care activity into your schedule, what would it be? We asked 6 psychologists to share the self-care strategies they use themselves in good times and bad. Here are the tips psychologists recommend you use to look after your mental health: ",
                          style: GoogleFonts.poppins(
                            fontSize: responsive.getFontSize(15),
                            color: const Color(0xFF22215B),
                          ),
                        ),
                        SizedBox(height: responsive.getSpacing(18)),
                        Text(
                          '1. Check in with yourself',
                          style: GoogleFonts.poppins(
                            fontSize: responsive.getFontSize(17),
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        SizedBox(height: responsive.getSpacing(6)),
                        Text(
                          'Ana M. Rodriguez, PhD\nThe Self-Care Practice, New York, New York',
                          style: GoogleFonts.poppins(
                            fontSize: responsive.getFontSize(13),
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        SizedBox(height: responsive.getSpacing(12)),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: responsive.getFontSize(15),
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'What: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsive.getFontSize(15),
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'One simple self-care strategy I turn to daily is checking in with myself. I like to pause at different points in my day and practice mindfulness.',
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: responsive.getSpacing(10)),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: responsive.getFontSize(15),
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Why: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: responsive.getFontSize(15),
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "I think it's important to cultivate practices that we can easily sustain in our daily lives. It is so easy to get wrapped up with everything that we have going on in our lives and finding time for self-care can feel like another item to add to our to-do list.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'How: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'I take time to slow down, take a few deep breaths, and bring awareness to my emotions, physical sensations, and thoughts. Based on what I notice, I respond accordingly. I also ask myself, "What can I do in this moment to support myself?" This can involve moving my body and stretching for several minutes, spending 5 minutes in meditation, or reaching out to a friend for support.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "2. Set time to exercise you can't back out of",
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Natalie Christine Dattilo, PhD\nFounder, Priority Wellness Group; Instructor, Harvard Medical School',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 12),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'What: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'Exercise is my non-negotiable self-care activity. I exercise not only for my physical health, but for my mental health, too. It helps me regulate my emotions better and reminds me that I am strong and capable. Exercise tells us we can push ourselves and do hard things.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Why: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'Decades of research has shown exercise can be one of the most effective behavioral antidepressants out there. We used to attribute this to the release of endorphins, but it turns out that regular exercise also releases endocannabinoids, which enhances our sense of social connection and our sensitivity to pleasure.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'How: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'Working out in the morning boosts my energy and I start the day with a feeling of accomplishment. A benefit of group fitness classes is that I have to book them in advance and block the time in my calendar.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "3. Spend more time in nature",
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Mary Karapetian Alvord, PhD\nDirector, Alvord, Baker & Associates, Rockville and Chevy Chase, Maryland',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 12),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'What: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'I get outside to walk 3 to 4 miles almost every day, rain or shine. During the week, I fit in short walks whenever and wherever I can. On Sundays, I schedule a longer walk with a friend.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Why: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "There's a lot of literature on the benefits of spending time in nature. In addition to the physical benefits of walking, I get so much relaxation from being outdoors. Noticing the sounds, the movements, the textures, all the different shades of green around me. Being outside clears my mind, helps relieve stress, and gives me a break from technology.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'How: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "I have a busy schedule, and it's just not realistic to walk for an hour at a time. I make sure to squeeze in lots of little walks during the day. Even if I just walk for 15 minutes at a time, it all adds up. I also pair it with enjoyable things, like listening to an audio book or talking to a friend.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "4. Lean on your friendships",
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Thema Bryant, PhD\n2023 APA president, professor of psychology at Pepperdine University, and ordained minister in the African Methodist Episcopal Church',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 12),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'What: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'Social support is an important part of my daily self-care routine. As psychologists we are often acting in service to others, so it is vital for me to be intentional about creating mutual, reciprocal caring friendships.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Why: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'Researchers have found that social support—positive friendships—can be a protective factor for psychological distress, including anxiety, depression, and symptoms of post-traumatic stress.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'How: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "I create boundaries with work to protect time to nourish my personal relationships. It's so enjoyable to talk with good friends who love and care about me. We don\'t want to neglect or take for granted those who are close to our hearts. I would encourage everyone to make it a priority to build and nourish their friendships.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "5. Understand how you fit into the bigger picture",
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Laura Boxley, PhD, ABPP\nDirector of Clinical Neuropsychology Training & Assistant Professor of Clinical Psychiatry, The Ohio State University',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 12),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'What: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "I try to be mindful of the culture I'm participating in and contributing to. Self-care strategies that ignore systems of power tend to have minimal effectiveness long-term. Use your professional capital to be vocal against pressures that reward and promote unhealthy boundaries.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Why: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'Get yourself a seat at the table. The benefit of addressing larger barriers to well-being is that you can have a powerful, multi-generational impact. For example, the boundaries I keep and fight for are the norms that my students observe and can expect for themselves.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'How: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'Look for opportunities to advocate for each other. The benefits you have today were once hard-fought by someone who preceded you. If you can, pay it forward.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '6. "Righting the pyramid"',
                          style: GoogleFonts.poppins(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Thomas Doherty, PsyD\nSustainable Self, Portland, Oregon',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 12),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'What: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'I like to use an exercise I call righting the pyramid. Over the last couple of years, so many of my patients have come in to see me feeling really overwhelmed. Social justice, the economy, politics, climate change, weight of the world—it all felt like a big upside-down pyramid looming over them. All of that was balanced on this little triangle of resources at the base.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Why: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "The reframe is to flip the pyramid so it's steady at the base. Life is long, there's a lot to work on. If you take care to have a secure base over time, you'll be able to tackle the big things at the apex of the pyramid.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 10),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'How: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "Imagine key bricks in the foundation: healthy behaviors you do to be your best self. Some are things everyone should do: Sleeping, eating, exercising, social support. Some are unique to you: Making art, practicing your spirituality. Some happen everyday, some occasionally. At the end of every day, draw your pyramid and think about whether you've hit on most of your bricks.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reference',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1976D2),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'https://www.apa.org/topics/mental-health/tips-psychologists-use',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: const Color(0xFF1976D2),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
          ),
    );
  }

  void _showStressReliefTechniquesModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder:
                (context, scrollController) => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 60,
                            height: 6,
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            'lib/images/relief.png',
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "11 healthy ways to handle life's stressors",
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF22215B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'When stress becomes unmanageable, try these evidence-based tools to tackle it in healthy ways',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Last updated: October 22, 2024',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        Text(
                          'Date created: November 1, 2019',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          "Stressful experiences are a normal part of life, and the stress response is a survival mechanism that primes us to respond to threats. Some stress is positive: Imagine standing in front of a crowd to give a speech and hitting it out of the park. Stressful? Certainly. But also challenging and satisfying.\n\nBut when a stressor is negative and can't be fought off or avoided—such as layoffs at work or a loved one's medical crisis—or when the experience of stress becomes chronic, our biological responses to stress can impair our physical and mental health.\n\nFortunately, there are many evidence-based tools to help combat the negative effects of stress in healthy ways. They recommend that you:",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Color(0xFF22215B),
                          ),
                        ),
                        const SizedBox(height: 18),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Try to eliminate the stressors: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "Whether or not you experience an intolerable level of psychological stress depends on the intensity of the situation and also the person experiencing it. How you perceive and think about a stressor can also make a big impact on how you respond. It's not always possible to escape a stressful situation or avoid a problem, but you can try to reduce the stress you are feeling. Evaluate whether you can change the situation that is causing you stress, perhaps by dropping some responsibility, relaxing your standards, or asking for help.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Cultivate social support: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'Strong social support can improve resilience to stress. Reach out strategically. Some friends or family members may be good at listening and sympathizing. Others might excel at practical help, like bringing over a home-cooked meal or covering an hour of child care. Giving support can also increase positive emotions and decrease negative emotions. Just make sure your relationships stay in balance. A friend who requires support but never gives it may increase your stress level.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Seek good nutrition: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'When confronted with a stressor, the central nervous system releases adrenaline and cortisol, which affects the digestive tract among other physiological changes. Acute stress can kill the appetite, but the release of the hormone cortisol during chronic stress can cause fat and sugar cravings. Research also suggests that high cortisol combined with high sugar consumption may prompt the deposition of fat around our internal organs—visceral fat that is associated with cardiovascular and metabolic diseases. A diet high in a variety of nutrients can both protect health and provide more physical energy to deal with challenges. No need to go vegan or swear off cookies—just aim to consume a rainbow of fruits and vegetables as part of your daily diet. Avoid using substances such as alcohol to dampen the stress response since substances do not solve the root of the problem and can have serious health effects.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Relax your muscles: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    'Because stress causes muscles to tense, being stressed out can create tension headaches, backaches, and general fatigue. Combat stress and these symptoms with stretches, massage, or warm baths. Or try progressive muscle relaxation, a method that has been shown to reduce anxiety and improve overall mental health. To practice progressive muscle relaxation, get in a comfortable position and choose a muscle group, like your lower leg muscles (most practitioners recommend starting with the lower body and working your way up). Inhale and contract the muscles for five to 10 seconds, then exhale and release the muscles suddenly. Relax for 10 or more seconds and then move on to the next muscle group. Another option is passive progressive muscle relaxation. This technique is similar to progressive muscle relaxation but skips the tensing step. Instead, simply picture each muscle group one at a time and focus on relaxing that portion of the body.',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Meditate: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "A strong body of research shows that mindful meditation can reduce psychological stress and anxiety—even short-term mindfulness meditation programs work. To get started, set aside five minutes in a quiet place to sit and breathe. Focus on the present moment; if stray thoughts intrude, acknowledge them and then let them go. Don't judge yourself for any mental wavering. Gently refocus and bring the attention back to the present moment.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Protect your sleep: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "Daytime stress affects nighttime sleep. Making matters worse, losing shuteye can affect both cognition and mood. How to sleep better? Try to have a consistent sleep routine that allows time to wind down before lights out. Meditation and relaxation can help with insomnia. Also, avoid caffeine and alcohol in the late afternoon and evening. Put down your screens, as blue light can suppress the sleepy hormone melatonin (and checking social media may ramp up your emotions.) Finally, move your body during the day: A large body of research suggests that physical activity can improve sleep, especially for middle-aged and older adults.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Get physical: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "Brisk movement can not only improve sleep, it can directly combat stress. In one study, working adults who participated in moderate physical activity had half the perceived stress as working adults who did not participate. Physical activity may also cancel out some of the negative effects of stress, including the impact of stress on the immune system. Adding physical activity needn't be expensive or complex: A brisk 30-minute walk or a dance session in the living room can do the trick.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Take a moment in nature: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "Studies conducted in multiple countries have found that green space improves mood. Even nature videos can speed the recovery from stress compared with videos of urban scenes. Taking a moment to notice nature—even in the form of a bustling city park—can refocus and calm your mind.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Keep your pleasurable activities: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "When life gets overwhelming, people often drop their leisure activities first. But cutting yourself off from pleasure can be counterproductive. Even when time is tight, look for opportunities to do something for yourself, whether that means reading a novel, singing along to your favorite tunes, or streaming your favorite comedy on Netflix. Humor and laughter can benefit both mental and physical health.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Reframe your thinking: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "One of the most research-supported treatments for stress and anxiety is cognitive behavioral therapy, or CBT. At the root of this therapy approach is the understanding that our thoughts influence our emotions, which in turn influence our behaviors. Reframing your thoughts around a stressor can help manage your emotions, reducing feelings of stress. Some tips: If you feel yourself spiraling into imagining worst-case scenarios, stop and put your mind elsewhere. Set realistic expectations for yourself. Strive for acceptance of situations outside of your control.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Seek help: ',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "If you feel overwhelmed and self-help isn't helping, look for a psychologist or other mental health provider who can help you learn how to manage your stress effectively. He or she can help you identify situations or behaviors that contribute to your stress and then develop an action plan to change the stressors, change your environment, and change your responses.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          'Acute versus chronic stress',
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: Colors.blue,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "The experience of stress can be either acute or chronic. Acute stress usually occurs in response to a short-term stressor, like a car accident or an argument with your spouse. Acute stress can be very distressing, but it passes quickly and typically responds well to coping techniques like calming breathing or brisk physical activity.\n\nChronic stress occurs when stressors don't let up. The roots of chronic stress can vary widely, from situations people can control or avoid (such as having a toxic friendship) to difficulties that are hard to escape (poverty, racism, or other discrimination). Because people respond differently to stressful circumstances, a situation that one person might find tolerable can become a source of chronic stress for another.\n\nChronic stress can damage both mental and physical health. Being chronically stressed may leave you feeling fatigued, sap your ability to concentrate, and cause headaches and digestive difficulties. People prone to irritable bowel syndrome often find that their symptoms spike with psychological stress. Though acute stress can heighten certain immune responses, the wear-and-tear of chronic stress is bad for the immune system. Chronic stress can also affect cardiac health, with multiple studies finding a link between chronic stress and the development of coronary artery disease.",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.black,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reference',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1976D2),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'https://www.apa.org/topics/stress/tips',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: const Color(0xFF1976D2),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
          ),
    );
  }

  void _showSleepingGuidesModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder:
                (context, scrollController) => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 60,
                            height: 6,
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            'lib/images/sleeping.png',
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          "Seven types of rest to help restore your body's energy",
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF22215B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Sleep is just one part of replenishing energy levels. Try diversifying and personalizing your rest to feel more restored.',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'By Ashley Abramson',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        Text(
                          'Date created: May 6, 2025',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 18),
                        Text(
                          "Feeling exhausted despite getting enough sleep? You may be neglecting other, equally important forms of rest. While sleep is an important component of well-being, a multi-faceted approach to rest is key to restoring energy levels and improving your ability to function.\n\nSaundra Dalton-Smith, MD, author of Sacred Rest: Recover Your Life, Renew Your Energy, Restore Your Sanity, explained the importance of a holistic approach to rest in a 2021 TED Talk. 'We've incorrectly combined the concepts of sleep and rest and in doing so, we have dumbed down rest to the point it appears ineffective,' Dalton-Smith explains. 'The result is a culture of high-achieving, high-producing, chronically tired, burned-out individuals.'\n\nDalton-Smith describes seven essential types of rest required to address the 'rest deficit' that pervades American culture. Along with preventing fatigue and burnout, rest can play a role in improving resilience to everyday challenges. 'Without rest, we are like elastic bands stretched almost all the way to capacity,' says Natalie Dattilo-Ryan, PhD, an instructor at Harvard Medical School and owner of Priority Wellness Therapy. 'Rest is a form of self-care that decreases the tension, so when that stressful phone call or email comes, you won't snap.'\n\nWhile rest sometimes means taking a break from draining activities, it can also be active, says Marianna Strongin, PsyD, a clinical psychologist and owner of Strong In Therapy in New York City. For example, spending time with supportive people, taking your favorite workout class, or going on a nature walk can all be restful. The key is to identify where you use the most energy and focus on finding what restores you in those particular areas.",
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Color(0xFF22215B),
                          ),
                        ),
                        const SizedBox(height: 18),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Physical rest\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "Physical rest is just what it sounds like: restoring your body's energy. This may include prioritizing sleep or taking a nap when you need one. But physical rest, Strongin says, doesn't always mean being still—maybe you get a massage to address tense muscles after a stressful week or stretch instead of doing a hard workout.\n\nRather than simply increasing the duration of nightly sleep, you can also take active steps to improve its quality, says Laurie Santos, PhD, professor of psychology at Yale University and host of The Happiness Lab podcast. For example, you could keep your phone outside your bedroom to avoid bedtime scrolling that can interfere with your body's ability to wind down. Or, you could add black-out curtains and turn on white noise to block out distractions.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Mental rest\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "When your brain is active for long periods, you may begin to feel mentally drained. Mental rest means finding ways to quiet your thoughts, to give your brain a chance to refuel. At work or school, giving your brain a break may look like scheduling breaks from mentally taxing work—or swapping draining tasks for low-stakes, mindless ones, like folding laundry or working on a puzzle.\n\nStrongin often encourages journaling for patients with racing thoughts. 'Offloading your thoughts into a notebook externalizes them, giving your mind a chance to slow down,' she says. Practicing mindfulness or meditation can also help by redirecting focus on physical sensations rather than your mental to-do list.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Emotional rest\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "Emotional labor can also be a depleting experience. Emotional rest, Strongin says, involves finding practical ways to authentically express your feelings, freeing you of the exhausting pressure of 'holding it together.' Resting emotionally could look like processing your emotions with a friend or your therapist rather than pushing them aside or saying 'no' to emotionally intense activities. You may also set limits and boundaries with emotionally draining people and roles, or turn your phone on 'do not disturb' mode to distance yourself from emotionally stressful demands or conversations.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Social rest\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "Not only introverts need social rest. Being around people all the time means being 'on,' which can be draining for anyone. Social rest may mean scheduling fewer activities during the week or spending more time alone to recharge. As with emotional rest, you may even want to set boundaries or limit time with people who are difficult to be around. Alternatively, increasing the right kinds of social connection can also be restorative, explains Santos. 'It's important to focus on relationships that feel supportive and meaningful,' she says.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Sensory rest\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "The world can be loud, and constant exposure to technology only increases the noise, potentially overwhelming your senses. 'Try to occasionally take breaks from anything you rely on your senses to register, whether background noise in your environment or screens that strain your eyes,' says Dattilo-Ryan. If you take a tech break, Santos recommends replacing screen time with restorative activities, such as connecting with a loved one or spending time outdoors.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Creative rest\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "If you have a job that requires creativity, brainstorming, or problem-solving, you may need some creative rest. Along with giving your brain the occasional break from those demands, find ways to engage in creative hobbies—whether knitting, writing, baking, or painting—for fun. Santos says participating in activities that inspire a sense of awe and wonder, like visiting an art museum or taking in a beautiful lakeside or ocean view, can also restore your creative reserves.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Spiritual rest\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "If you have a religious or spiritual practice, rest may mean stepping back from rigid ways of thinking that cause stress or pressure in your life, says Ayanna Abrams, PsyD, a clinical psychologist and founder of Ascension Behavioral Health in Atlanta. But spiritual rest can also mean taking steps toward what feels nourishing to you, says Santos—refilling your tank by connecting to a cause that's meaningful to you or simply taking time to enjoy the beauty of nature.",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Reframing rest\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: Colors.black,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "If you find yourself resistant to rest, it may be helpful to reframe the idea of rest altogether. Rather than a passive act that hinders your progress or productivity, think of rest as an investment in your energy store. 'I think about energy like a bank account,' says Dattilo-Ryan. 'When you're busy, you're making withdrawals and not many deposits. When you rest, you're building a diversified portfolio of investments into your account.'\n\nBut keep in mind that the focus on productivity, or thinking about what taking a break can help you achieve, can make the experience counterproductive. 'When you tie rest to an outcome, you create pressure that makes rest less restful,' says Abrams. True rest requires being present in the moment, even when it's uncomfortable. If you notice yourself feeling bored or even agitated when you disconnect from productivity, give yourself permission to experience uncomfortable feelings. Tell yourself rest feels hard not because you're doing it wrong, but because you're not used to doing it.\n\nAnd remember: How you rest should be as unique as you are. 'We all vary in terms of capacity and needs but also within ourselves day-to-day,' says Dattilo-Ryan. 'It's a matter of asking yourself habitually, 'How am I doing and what do I need?'",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reference',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1976D2),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'https://www.apa.org/topics/mental-health/seven-rest-types',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: const Color(0xFF1976D2),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
          ),
    );
  }

  void _showHealthyHabitsModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (context) => DraggableScrollableSheet(
            initialChildSize: 0.7,
            minChildSize: 0.5,
            maxChildSize: 0.95,
            expand: false,
            builder:
                (context, scrollController) => Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 16,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 60,
                            height: 6,
                            margin: const EdgeInsets.only(bottom: 18),
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(18),
                          child: Image.asset(
                            'lib/images/workout.png',
                            height: 250,
                            width: double.infinity,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Exercise and cognition, active learning benefits, ideal leader qualities, and more research',
                          style: GoogleFonts.poppins(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF22215B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Summaries of research from psychology and related fields',
                          style: GoogleFonts.poppins(
                            fontSize: 15,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'By Chris Palmer, PhD',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: Colors.grey[700],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        Text(
                          'Date created: June 1, 2025',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 18),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'The cognitive boost of exercise\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.blue,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "For most people, any kind of exercise has immediate benefits for cognitive functioning, suggests a large meta-analysis in Psychological Bulletin. Researchers identified 30 systematic reviews of previous meta-analyses (covering 383 unique studies with 18,347 participants). Their investigation revealed that even one-time workouts improved cognitive function to a moderate degree. The cognitive processes that benefited from one-off exercise sessions were attention, executive function, memory, and information processing. The timing of cognitive assessment mattered; the largest benefits were observed immediately after exercise. The age and cognitive status of the participants, as well as the type, intensity, and duration of exercise, had no significant impact.\n",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 18),
                        RichText(
                          text: TextSpan(
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              color: Colors.black,
                            ),
                            children: [
                              TextSpan(
                                text: 'Active learning better for some\n',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Colors.blue,
                                ),
                              ),
                              TextSpan(
                                text:
                                    "Students can learn faster about a topic when tasked with actively solving practice problems supplemented by feedback than when taught exclusively with classroom lectures, according to research in the Journal of Applied Research in Memory and Cognition. But they may lose motivation to deepen that knowledge. Across three experiments, researchers determined that 870 online participants in the United States learned 15% faster when engaging in practice sessions and receiving feedback than when instructed exclusively with lectures. However, they also found that this teaching method diminished interest in course content for students who are less confident and may struggle when challenged to solve problems and learn from their mistakes without detailed prior instruction.\n",
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.blue.withOpacity(0.3),
                              width: 1,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Reference',
                                style: GoogleFonts.poppins(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: const Color(0xFF1976D2),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'https://www.apa.org/monitor/2025/06/exercise-active-learning-ideal-leaders',
                                style: GoogleFonts.poppins(
                                  fontSize: 13,
                                  color: const Color(0xFF1976D2),
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),
          ),
    );
  }

  Widget _buildAllResourceBoxes() {
    return Column(
      children: [
        _ResourceBox(
          resource: _ResourceBoxData(
            label: 'TIPS',
            title: 'Mental Health Tips',
            subtitle: 'Practical advice for your mind',
            icon: Icons.psychology_alt_rounded,
            iconBg: const Color(0xFF1976D2),
          ),
          onTap: () => _showMentalHealthTipsModal(context),
        ),
        const SizedBox(height: 16),
        _ResourceBox(
          resource: _ResourceBoxData(
            label: 'TECHNIQUES',
            title: 'Stress Relief Techniques',
            subtitle: 'Quick ways to relax and unwind',
            icon: Icons.self_improvement_rounded,
            iconBg: const Color(0xFF1976D2),
          ),
          onTap: () => _showStressReliefTechniquesModal(context),
        ),
        const SizedBox(height: 16),
        _ResourceBox(
          resource: _ResourceBoxData(
            label: 'GUIDE',
            title: 'Sleeping Guides',
            subtitle: 'Tips for restful nights',
            icon: Icons.nightlight_round,
            iconBg: const Color(0xFF1976D2),
          ),
          onTap: () => _showSleepingGuidesModal(context),
        ),
        const SizedBox(height: 16),
        _ResourceBox(
          resource: _ResourceBoxData(
            label: 'HABITS',
            title: 'Healthy Habits',
            subtitle: 'Build routines for wellness',
            icon: Icons.favorite_rounded,
            iconBg: const Color(0xFF1976D2),
          ),
          onTap: () => _showHealthyHabitsModal(context),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildSharedContentList() {
    return StreamBuilder<List<SharedContent>>(
      stream: SharedContentService().getSharedContent(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Text(
              'Error: ${snapshot.error}',
              style: GoogleFonts.poppins(color: Colors.red),
            ),
          );
        }

        final contentList = snapshot.data ?? [];

        return ListView(
          children: [
            _buildAllResourceBoxes(),
            if (contentList.isNotEmpty) ...[
              Text(
                'Community Content',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF22215B),
                ),
              ),
              const SizedBox(height: 16),
              ...contentList.map(
                (content) => SharedContentCard(
                  content: content,
                  onDelete: () => setState(() {}),
                ),
              ),
            ] else ...[
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No shared content yet',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Be the first to share your wisdom!',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildCategoryContent() {
    _ResourceBoxData? selectedResource;
    VoidCallback? onTap;

    switch (_selectedCategory) {
      case 'TIPS':
        selectedResource = _ResourceBoxData(
          label: 'TIPS',
          title: 'Mental Health Tips',
          subtitle: 'Practical advice for your mind',
          icon: Icons.psychology_alt_rounded,
          iconBg: const Color(0xFF1976D2),
        );
        onTap = () => _showMentalHealthTipsModal(context);
        break;
      case 'TECHNIQUES':
        selectedResource = _ResourceBoxData(
          label: 'TECHNIQUES',
          title: 'Stress Relief Techniques',
          subtitle: 'Quick ways to relax and unwind',
          icon: Icons.self_improvement_rounded,
          iconBg: const Color(0xFF1976D2),
        );
        onTap = () => _showStressReliefTechniquesModal(context);
        break;
      case 'GUIDE':
        selectedResource = _ResourceBoxData(
          label: 'GUIDE',
          title: 'Sleeping Guides',
          subtitle: 'Tips for restful nights',
          icon: Icons.nightlight_round,
          iconBg: const Color(0xFF1976D2),
        );
        onTap = () => _showSleepingGuidesModal(context);
        break;
      case 'HABITS':
        selectedResource = _ResourceBoxData(
          label: 'HABITS',
          title: 'Healthy Habits',
          subtitle: 'Build routines for wellness',
          icon: Icons.favorite_rounded,
          iconBg: const Color(0xFF1976D2),
        );
        onTap = () => _showHealthyHabitsModal(context);
        break;
    }

    return StreamBuilder<List<SharedContent>>(
      stream: SharedContentService().getSharedContentByCategory(
        _selectedCategory,
      ),
      builder: (context, snapshot) {
        final sharedContent = snapshot.data ?? [];

        return ListView(
          children: [
            if (selectedResource != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 22),
                child: _ResourceBox(resource: selectedResource, onTap: onTap),
              ),

            if (sharedContent.isNotEmpty) ...[
              const SizedBox(height: 24),
              Text(
                'Community Content',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF22215B),
                ),
              ),
              const SizedBox(height: 16),
              ...sharedContent
                  .map(
                    (content) => SharedContentCard(
                      content: content,
                      onDelete: () => setState(() {}),
                    ),
                  )
                  .toList(),
            ] else ...[
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.grey.withOpacity(0.2)),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 48,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'No community content yet',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Be the first to share your wisdom in this category!',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _ResourceBox extends StatefulWidget {
  final _ResourceBoxData resource;
  final VoidCallback? onTap;
  const _ResourceBox({required this.resource, this.onTap, Key? key})
    : super(key: key);

  @override
  State<_ResourceBox> createState() => _ResourceBoxState();
}

class _ResourceBoxState extends State<_ResourceBox> {
  bool _isPressed = false;

  void _handleTapDown(TapDownDetails details) {
    setState(() => _isPressed = true);
  }

  void _handleTapUp(TapUpDetails details) {
    setState(() => _isPressed = false);
  }

  void _handleTapCancel() {
    setState(() => _isPressed = false);
  }

  @override
  Widget build(BuildContext context) {
    final resource = widget.resource;
    return GestureDetector(
      onTap: widget.onTap,
      onTapDown: _handleTapDown,
      onTapUp: _handleTapUp,
      onTapCancel: _handleTapCancel,
      child: AnimatedScale(
        scale: _isPressed ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(_isPressed ? 0.12 : 0.06),
                blurRadius: _isPressed ? 16 : 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: resource.iconBg.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Center(
                    child: Icon(
                      resource.icon,
                      color: resource.iconBg,
                      size: 32,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 18.0,
                    horizontal: 0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        resource.label,
                        style: GoogleFonts.poppins(
                          color: resource.iconBg,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        resource.title,
                        style: GoogleFonts.poppins(
                          color: const Color(0xFF22215B),
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        resource.subtitle,
                        style: GoogleFonts.poppins(
                          color: Colors.grey[700],
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResourceBoxData {
  final String label;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconBg;
  const _ResourceBoxData({
    required this.label,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconBg,
  });
}
