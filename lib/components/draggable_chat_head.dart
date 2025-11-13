import 'package:flutter/material.dart';
import 'package:hugeicons/hugeicons.dart';

class DraggableChatHead extends StatefulWidget {
  final VoidCallback onTap;
  const DraggableChatHead({Key? key, required this.onTap}) : super(key: key);

  @override
  State<DraggableChatHead> createState() => _DraggableChatHeadState();
}

class _DraggableChatHeadState extends State<DraggableChatHead> {
  late double top;
  late double left;
  final double chatHeadSize = 60.0;

  @override
  void initState() {
    super.initState();
    top = 400;
    left = 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    final minTop = 0.0;
    final maxTop = screenHeight - chatHeadSize - 24;

    return Positioned(
      top: top.clamp(minTop, maxTop),
      left: left,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            top += details.delta.dy;
            left += details.delta.dx;
            top = top.clamp(minTop, maxTop);
            left = left.clamp(0.0, screenWidth - chatHeadSize);
          });
        },
        onPanEnd: (details) {
          final middle = (screenWidth - chatHeadSize) / 2;
          setState(() {
            //snap to nearest edge
            if (left < middle) {
              left = 0.0;
            } else {
              left = screenWidth - chatHeadSize;
            }
          });
        },
        onTap: widget.onTap,
        child: _buildChatHead(),
      ),
    );
  }

  Widget _buildChatHead() {
    return Material(
      elevation: 10,
      shape: const CircleBorder(),
      child: Container(
        width: chatHeadSize,
        height: chatHeadSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: const LinearGradient(
            colors: [Color(0xFF64B5F6), Color(0xFF1976D2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: Colors.white, width: 4),
          boxShadow: [
            BoxShadow(
              color: Colors.blue.withOpacity(0.15),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: const Center(
          child: HugeIcon(icon: HugeIcons.strokeRoundedChatBot, color: Colors.white, size: 32),
        ),
      ),
    );
  }
}
