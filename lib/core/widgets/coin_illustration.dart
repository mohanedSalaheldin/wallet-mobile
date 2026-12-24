import 'package:flutter/material.dart';

/// Placeholder glass coin. Replace with a transparent 3D render when available.
class CoinIllustration extends StatelessWidget {
  const CoinIllustration({super.key, required this.icon});

  static const _faceColors = [Colors.white, Color(0xFF9DB8D3)];

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // The edge peeks out behind the face and gives the coin its depth.
          Transform.translate(
            offset: const Offset(12, 4),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF87A5C4),
                boxShadow: [
                  BoxShadow(
                    color: Color(0x40334455),
                    blurRadius: 20,
                    offset: Offset(0, 12),
                  ),
                ],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 1.5),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _faceColors,
              ),
            ),
            child: Container(
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Icon(icon, size: 64, color: const Color(0xFF3F6D9B)),
            ),
          ),
        ],
      ),
    );
  }
}
