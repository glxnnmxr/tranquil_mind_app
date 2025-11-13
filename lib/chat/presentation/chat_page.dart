import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tranquil/chat/presentation/chat_bubble.dart';
import 'package:tranquil/chat/presentation/chat_provider.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:tranquil/widgets/no_internet_overlay.dart';
import 'dart:async';

class ChatPage extends StatefulWidget {
  const ChatPage({super.key});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _controller = TextEditingController();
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
    _controller.dispose();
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
    return Stack(
      children: [
        Scaffold(
          backgroundColor: const Color(0xFFF7F8FA),
          body: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
                  child: Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          HugeIcons.strokeRoundedArrowLeft02,
                          color: const Color(0xFF1976D2),
                          size: 30,
                        ),
                        onPressed: () {
                          Navigator.of(context).maybePop();
                        },
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Chatbot',
                            style: GoogleFonts.poppins(
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                              color: const Color(0xFF22215B),
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          HugeIcons.strokeRoundedBubbleChatEdit,
                          color: const Color(0xFF1976D2),
                          size: 30,
                        ),
                        onPressed: () {
                          Provider.of<ChatProvider>(
                            context,
                            listen: false,
                          ).clearConversation();
                        },
                      ),
                    ],
                  ),
                ),
                //top part chat message
                Expanded(
                  child: Consumer<ChatProvider>(
                    builder: (context, chatProvider, child) {
                      if (chatProvider.messages.isEmpty) {
                        return Center(
                          child: Text(
                            "Start Chat...",
                            style: GoogleFonts.poppins(fontSize: 20),
                          ),
                        );
                      }

                      //chats
                      return ListView.builder(
                        itemCount: chatProvider.messages.length,
                        itemBuilder: (context, index) {
                          //get all message
                          final message = chatProvider.messages[index];

                          //return message
                          return ChatBubble(message: message);
                        },
                      );
                    },
                  ),
                ),
                //textfield box
                Padding(
                  padding: const EdgeInsets.only(bottom: 20.0, top: 8.0),
                  child: Row(
                    children: [
                      //left side text field
                      Flexible(
                        flex: 7,
                        child: Padding(
                          padding: const EdgeInsets.only(left: 8.0, right: 4.0),
                          child: TextField(
                            controller: _controller,
                            style: GoogleFonts.poppins(),
                            decoration: InputDecoration(
                              hintText: 'Type a message...',
                              hintStyle: GoogleFonts.poppins(
                                color: Colors.grey,
                              ),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey,
                                  width: 1,
                                ),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.grey,
                                  width: 1,
                                ),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(
                                  color: Colors.blue,
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 2),
                      //right side send button
                      Consumer<ChatProvider>(
                        builder:
                            (context, chatProvider, child) => IconButton(
                              onPressed: () async {
                                if (_controller.text.isNotEmpty) {
                                  final query = _controller.text;
                                  _controller.clear();
                                  await chatProvider.sendMessage(query);
                                }
                              },
                              icon: Icon(HugeIcons.strokeRoundedSent),
                              color: const Color(0xFF1976D2),
                              iconSize: 30,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        NoInternetOverlay(show: !_hasInternet),
      ],
    );
  }
}
