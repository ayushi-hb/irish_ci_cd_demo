import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/custom_widget/outfit_pin_grid.dart';
import 'package:irish_holiday/utils/outfit_mood_board.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';

/// The full mood board for one trip.
class OutfitBoardScreen extends StatelessWidget {
  final String title;
  final String summary;
  final OutfitMoodBoard board;

  const OutfitBoardScreen({
    super.key,
    required this.title,
    required this.summary,
    required this.board,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MainImage(
        child: Column(
          children: [
            MainAppbar(title: title),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(summary, style: AppTextStyles.textSGrey()),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final color in board.palette.colors)
                          Container(
                            width: 24,
                            height: 24,
                            margin: const EdgeInsets.only(right: 6),
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(color: AppColors.line),
                            ),
                          ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            board.palette.name,
                            style: AppTextStyles.textS(),
                          ),
                        ),
                      ],
                    ),
                    for (final style in board.localStyles)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text.rich(
                          TextSpan(
                            text: 'Local style: ${style.title}. ',
                            style: AppTextStyles.textSBold(),
                            children: [
                              TextSpan(
                                text: style.reason,
                                style: AppTextStyles.textSGrey(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 16),
                    OutfitPinGrid(pins: board.pins),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
