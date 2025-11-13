import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:tranquil/utils/responsive_utils.dart';
import '../services/shared_content_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class AddContentPage extends StatefulWidget {
  const AddContentPage({Key? key}) : super(key: key);

  @override
  State<AddContentPage> createState() => _AddContentPageState();
}

class _AddContentPageState extends State<AddContentPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _authorController = TextEditingController();
  final _contentController = TextEditingController();
  String _selectedCategory = 'TIPS';
  File? _selectedImageFile;
  bool _isLoading = false;
  bool _hasInternet = true;
  late final Connectivity _connectivity;
  late final StreamSubscription<List<ConnectivityResult>>
  _connectivitySubscription;

  final List<String> _categories = ['TIPS', 'TECHNIQUES', 'GUIDE', 'HABITS'];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _connectivity = Connectivity();
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      _updateInternetStatus,
    );
    _checkInternet();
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
    _titleController.dispose();
    _authorController.dispose();
    _contentController.dispose();
    _connectivitySubscription.cancel();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _selectedImageFile = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error picking image: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              'Select Image Source',
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.camera_alt,
                    color: Color(0xFF1976D2),
                  ),
                  title: Text('Camera', style: GoogleFonts.poppins()),
                  onTap: () {
                    Navigator.of(context).pop();
                    _pickImage(ImageSource.camera);
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.photo_library,
                    color: Color(0xFF1976D2),
                  ),
                  title: Text('Gallery', style: GoogleFonts.poppins()),
                  onTap: () {
                    Navigator.of(context).pop();
                    _pickImage(ImageSource.gallery);
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _submitContent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      String? imageUrl;
      if (_selectedImageFile != null) {
        imageUrl = _selectedImageFile!.path;
      }

      String authorName = _authorController.text.trim();
      if (authorName.isEmpty) {
        authorName = "Anonymous User";
      }

      await SharedContentService().addSharedContent(
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        category: _selectedCategory,
        imageUrl: imageUrl,
        authorName: authorName,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Content shared successfully!'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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
                HugeIcons.strokeRoundedArrowLeft01,
                color: Color(0xFF1976D2),
                size: responsive.getIconSize(28),
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Share Your Wisdom',
              style: GoogleFonts.poppins(
                color: const Color(0xFF22215B),
                fontSize: responsive.getFontSize(18),
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.all(responsive.getPadding(20)),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  responsive.verticalSpace(20),

                  //category selection
                  Text(
                    'Category',
                    style: GoogleFonts.poppins(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF22215B),
                    ),
                  ),
                  responsive.verticalSpace(12),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: responsive.getPadding(16),
                      vertical: responsive.getPadding(8),
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        responsive.getBorderRadius(12),
                      ),
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        isExpanded: true,
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: Color(0xFF1976D2),
                          size: responsive.getIconSize(24),
                        ),
                        style: GoogleFonts.poppins(
                          fontSize: responsive.getFontSize(16),
                          color: const Color(0xFF22215B),
                        ),
                        items:
                            _categories.map((String category) {
                              return DropdownMenuItem<String>(
                                value: category,
                                child: Text(category),
                              );
                            }).toList(),
                        onChanged: (String? newValue) {
                          setState(() {
                            _selectedCategory = newValue!;
                          });
                        },
                      ),
                    ),
                  ),

                  responsive.verticalSpace(24),

                  //title field
                  Text(
                    'Title',
                    style: GoogleFonts.poppins(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF22215B),
                    ),
                  ),
                  responsive.verticalSpace(12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        responsive.getBorderRadius(12),
                      ),
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    ),
                    child: TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        hintText: 'Enter a compelling title...',
                        hintStyle: GoogleFonts.poppins(
                          color: Colors.grey[500],
                          fontSize: responsive.getFontSize(14),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(
                          responsive.getPadding(16),
                        ),
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: responsive.getFontSize(14),
                        color: const Color(0xFF22215B),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a title';
                        }
                        if (value.trim().length < 5) {
                          return 'Title must be at least 5 characters';
                        }
                        return null;
                      },
                    ),
                  ),

                  responsive.verticalSpace(24),

                  //author Name Field
                  Text(
                    'Author Name (Optional)',
                    style: GoogleFonts.poppins(
                      fontSize: responsive.getFontSize(16),
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF22215B),
                    ),
                  ),
                  responsive.verticalSpace(12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(
                        responsive.getBorderRadius(12),
                      ),
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    ),
                    child: TextFormField(
                      controller: _authorController,
                      decoration: InputDecoration(
                        hintText:
                            'Enter your name (or leave blank for anonymous)',
                        hintStyle: GoogleFonts.poppins(
                          color: Colors.grey[500],
                          fontSize: responsive.getFontSize(14),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(
                          responsive.getPadding(16),
                        ),
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: responsive.getFontSize(14),
                        color: const Color(0xFF22215B),
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  //image selection
                  Text(
                    'Add an Image (Optional)',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF22215B),
                    ),
                  ),
                  const SizedBox(height: 12),

                  //selected image display
                  if (_selectedImageFile != null)
                    Container(
                      width: double.infinity,
                      height: 200,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey.withOpacity(0.3)),
                      ),
                      child: Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(11),
                            child: Image.file(
                              _selectedImageFile!,
                              width: double.infinity,
                              height: 200,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap:
                                  () =>
                                      setState(() => _selectedImageFile = null),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.6),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  //image selection buttons
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onTap: _showImageSourceDialog,
                          child: Container(
                            height: 60,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFF1976D2),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.add_photo_alternate,
                                  color: Color(0xFF1976D2),
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Add Image',
                                  style: GoogleFonts.poppins(
                                    color: const Color(0xFF1976D2),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_selectedImageFile != null) ...[
                        const SizedBox(width: 12),
                        GestureDetector(
                          onTap:
                              () => setState(() => _selectedImageFile = null),
                          child: Container(
                            height: 60,
                            width: 60,
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.red),
                            ),
                            child: const Icon(
                              Icons.delete,
                              color: Colors.red,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),

                  const SizedBox(height: 24),

                  //content field
                  Text(
                    'Content',
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF22215B),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.withOpacity(0.3)),
                    ),
                    child: TextFormField(
                      controller: _contentController,
                      maxLines: 8,
                      decoration: InputDecoration(
                        hintText: 'Share your wisdom, tips, or experiences...',
                        hintStyle: GoogleFonts.poppins(
                          color: Colors.grey[500],
                          fontSize: 14,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.all(16),
                      ),
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: const Color(0xFF22215B),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter content';
                        }
                        if (value.trim().length < 20) {
                          return 'Content must be at least 20 characters';
                        }
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: 32),

                  //submit button
                  SizedBox(
                    width: double.infinity,
                    child: GestureDetector(
                      onTap: _isLoading ? null : _submitContent,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF1976D2).withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            _isLoading ? 'Sharing...' : 'Share Content',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }
}
