import 'package:flutter/material.dart';
import 'package:tranquil/models/message.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

class ChatBubble extends StatefulWidget {
  final Message message;

  const ChatBubble({super.key, required this.message});

  @override
  State<ChatBubble> createState() => _ChatBubbleState();
}

class _ChatBubbleState extends State<ChatBubble> {
  bool _showTime = false;

  //build chat bubble; tap toggles timestamp visibility
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showTime = !_showTime;
        });
      },
      child: Column(
        crossAxisAlignment:
            widget.message.isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
        children: [
          Align(
            alignment:
                widget.message.isUser
                    ? Alignment.centerRight
                    : Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              decoration: BoxDecoration(
                color:
                    widget.message.isUser
                        ? const Color(0xFF1976D2)
                        : Colors.white,
                borderRadius: BorderRadius.circular(15),
                border:
                    widget.message.isUser
                        ? null
                        : Border.all(
                          color: const Color(0xFF1976D2).withOpacity(0.08),
                          width: 1,
                        ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                widget.message.content,
                style: GoogleFonts.poppins(
                  color:
                      widget.message.isUser
                          ? Colors.white
                          : const Color(0xFF22215B),
                  fontSize: 14,
                ),
              ),
            ),
          ),
          if (_showTime)
            Padding(
              padding: const EdgeInsets.only(top: 2.0, left: 16.0, right: 16.0),
              child: Text(
                DateFormat('hh:mm a').format(widget.message.timestamp),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ),
        ],
      ),
    );
  }
}
