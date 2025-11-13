import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'books/meditations_book.dart';
import 'books/prophet_book.dart';
import 'books/walden_book.dart';
import 'books/thinketh.dart';
import 'books/dhammapada.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:tranquil/utils/responsive_utils.dart';

class BooksPage extends StatelessWidget {
  const BooksPage({Key? key}) : super(key: key);

  static const List<Map<String, String>> books = [
    {
      "title": "Meditations",
      "author": "Emperor of Rome Marcus Aurelius",
      "image": "lib/images/books_image/meditations.jpg",
    },
    {
      "title": "The Prophet",
      "author": "Kahlil Gibran",
      "image": "lib/images/books_image/the_prophet.jpg",
    },
    {
      "title": "Walden",
      "author": "Henry David Thoreau",
      "image": "lib/images/books_image/walden.png",
    },
    {
      "title": "As a Man Thinketh",
      "author": "James Allen",
      "image": "lib/images/books_image/thinketh.jpg",
    },
    {
      "title": "Dhammapada",
      "author": "Anonymous",
      "image": "lib/images/books_image/dhammapada.jpg",
    },
  ];

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Scaffold(
      backgroundColor: Colors.white,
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
          'Books',
          style: GoogleFonts.poppins(
            color: const Color(0xFF22215B),
            fontWeight: FontWeight.bold,
            fontSize: responsive.getFontSize(20),
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF7F8FA), Color(0xFFE3E8F0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView.separated(
            padding: EdgeInsets.all(responsive.getPadding(20)),
            itemCount: books.length,
            separatorBuilder:
                (_, __) => SizedBox(height: responsive.getSpacing(16)),
            itemBuilder: (context, index) {
              final item = books[index];
              final title = item['title']!;
              return _BookRowItem(
                imagePath: item['image']!,
                title: title,
                author: item['author']!,
                onTap: () {
                  final Widget target;
                  if (title == 'The Prophet') {
                    target = const ProphetReaderPage();
                  } else if (title == 'Meditations') {
                    target = const MeditationsReaderPage();
                  } else if (title == 'Walden') {
                    target = const WaldenReaderPage();
                  } else if (title == 'As a Man Thinketh') {
                    target = const ThinkethReaderPage();
                  } else if (title == 'Dhammapada') {
                    target = const DhammapadaReaderPage();
                  } else {
                    target = const MeditationsReaderPage();
                  }
                  Navigator.of(context).push(
                    PageRouteBuilder(
                      pageBuilder: (_, __, ___) => target,
                      transitionsBuilder: (
                        context,
                        animation,
                        secondaryAnimation,
                        child,
                      ) {
                        final curve = CurvedAnimation(
                          parent: animation,
                          curve: Curves.easeOutCubic,
                        );
                        return FadeTransition(
                          opacity: curve,
                          child: ScaleTransition(
                            scale: Tween<double>(
                              begin: 0.98,
                              end: 1,
                            ).animate(curve),
                            child: child,
                          ),
                        );
                      },
                      transitionDuration: const Duration(milliseconds: 280),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BookRowItem extends StatelessWidget {
  final String imagePath;
  final String title;
  final String author;
  final VoidCallback? onTap;
  const _BookRowItem({
    required this.imagePath,
    required this.title,
    required this.author,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(responsive.getBorderRadius(14)),
        child: Container(
          padding: EdgeInsets.all(responsive.getPadding(10)),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(responsive.getBorderRadius(14)),
            border: Border.all(
              color: const Color(0xFF1976D2).withOpacity(0.25),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: responsive.getElevation(6),
                offset: Offset(0, responsive.getSpacing(2)),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  responsive.getBorderRadius(8),
                ),
                child: Image.asset(
                  imagePath,
                  width: responsive.scaleWidth(64),
                  height: responsive.scaleHeight(86),
                  fit: BoxFit.cover,
                ),
              ),
              SizedBox(width: responsive.getSpacing(12)),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: responsive.getFontSize(16),
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1976D2),
                        decoration: TextDecoration.underline,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: responsive.getSpacing(4)),
                    Text(
                      author,
                      style: GoogleFonts.poppins(
                        fontSize: responsive.getFontSize(13.5),
                        color: Colors.blueGrey[800],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
