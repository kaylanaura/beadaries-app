// File: lib/widgets/bracelet_preview.dart
// Author: Kayla Binti Mohamad (102641)
// Requirement: FR-AI-01 (UI-08) visual preview of the AI bead design
// Description: Draws a ring of beads in the AI's colours, with no image download.

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A bracelet drawn from a list of bead colours (cycled around the ring).
class BraceletPreview extends StatelessWidget {
  /// [colours] are the bead colours in stringing order.
  const BraceletPreview({super.key, required this.colours, this.size = 170});

  /// Bead colours. An empty list shows plain sage beads.
  final List<Color> colours;

  /// Width and height of the drawing in logical pixels.
  final double size;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      image: true,
      label: 'Preview of the suggested bracelet with ${colours.length} colours',
      child: CustomPaint(
        size: Size.square(size),
        painter: _BraceletPainter(colours.isEmpty ? [AppSage.colour] : colours),
      ),
    );
  }
}

/// Fallback colour so the preview is never empty.
class AppSage {
  /// Same sage green as the app theme.
  static const colour = Color(0xFF3F5B42);
}

class _BraceletPainter extends CustomPainter {
  _BraceletPainter(this.colours);

  final List<Color> colours;
  static const int _beads = 20;

  @override
  void paint(Canvas canvas, Size size) {
    final centre = size.center(Offset.zero);
    final beadRadius = size.width / 14;
    final ringRadius = size.width / 2 - beadRadius - 4;

    // The thread the beads sit on.
    canvas.drawCircle(
      centre,
      ringRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = const Color(0x44000000),
    );

    for (var i = 0; i < _beads; i++) {
      final angle = 2 * math.pi * i / _beads - math.pi / 2;
      final position =
          centre + Offset(math.cos(angle), math.sin(angle)) * ringRadius;
      canvas.drawCircle(
        position,
        beadRadius,
        Paint()..color = colours[i % colours.length],
      );
      // Small highlight so each bead looks round and glossy.
      canvas.drawCircle(
        position + Offset(-beadRadius / 3, -beadRadius / 3),
        beadRadius / 4,
        Paint()..color = const Color(0x66FFFFFF),
      );
    }
  }

  @override
  bool shouldRepaint(_BraceletPainter old) => old.colours != colours;
}
