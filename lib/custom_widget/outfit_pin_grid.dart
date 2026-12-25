import 'dart:math';

import 'package:flutter/material.dart';
import 'package:irish_holiday/utils/motion.dart';
import 'package:irish_holiday/utils/outfit_mood_board.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/view/outfit_pin_screen.dart';

/// Staggered photo columns. Each pin goes to the shortest column so far.
class OutfitPinGrid extends StatelessWidget {
  static const _gap = 10.0;
  static const _captionHeight = 0.3;

  final List<OutfitPin> pins;

  const OutfitPinGrid({super.key, required this.pins});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final count = constraints.maxWidth >= 600 ? 3 : 2;
        final columns = List.generate(count, (_) => <OutfitPin>[]);
        // Heights relative to the column width.
        final heights = List.filled(count, 0.0);
        for (final pin in pins) {
          final shortest = heights.indexOf(heights.reduce(min));
          columns[shortest].add(pin);
          heights[shortest] += 1 / pin.aspectRatio + _captionHeight;
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (index, column) in columns.indexed) ...[
              if (index > 0) const SizedBox(width: _gap),
              Expanded(
                child: Column(
                  children: [for (final pin in column) _PinTile(pin: pin)],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _PinTile extends StatelessWidget {
  final OutfitPin pin;

  const _PinTile({required this.pin});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Semantics(
        button: true,
        child: ScaleTap(
          onTap: () => Navigator.push(
            context,
            AppMotion.route<void>(OutfitPinScreen(pin: pin)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: pin.asset,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AspectRatio(
                    aspectRatio: pin.aspectRatio,
                    child: Container(
                      color: AppColors.softGreen,
                      foregroundDecoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.line),
                      ),
                      child: Image.asset(
                        pin.asset,
                        fit: BoxFit.cover,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  pin.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.25,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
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
