import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/outfit_pin_grid.dart';
import 'package:irish_holiday/utils/motion.dart';
import 'package:irish_holiday/utils/outfit_mood_board.dart';
import 'package:irish_holiday/utils/smart_checklist_engine.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';
import 'package:irish_holiday/view/outfit_board_screen.dart';

/// First few outfit photos for a destination, with a link to the full board.
class OutfitMoodBoardCard extends StatelessWidget {
  static const _previewCount = 6;

  final String destination;
  final String gender;
  final int age;

  const OutfitMoodBoardCard({
    super.key,
    required this.destination,
    required this.gender,
    required this.age,
  });

  @override
  Widget build(BuildContext context) {
    final board = OutfitMoodBoard.forTrip(
      destination: destination,
      gender: gender,
      age: age,
    );
    final summary = SmartChecklistEngine.profileSummary(
      destination: destination,
      gender: gender,
      age: age,
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Outfit ideas', style: AppTextStyles.textMbold()),
          const SizedBox(height: 2),
          Text(summary, style: AppTextStyles.textSGrey()),
          const SizedBox(height: 12),
          OutfitPinGrid(pins: board.pins.take(_previewCount).toList()),
          if (board.pins.length > _previewCount) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => Navigator.push(
                  context,
                  AppMotion.route<void>(
                    OutfitBoardScreen(
                      title: '$destination outfits',
                      summary: summary,
                      board: board,
                    ),
                  ),
                ),
                child: Text('See all ${board.pins.length} ideas'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
