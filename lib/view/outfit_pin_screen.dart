import 'package:flutter/material.dart';
import 'package:irish_holiday/custom_widget/main_appbar.dart';
import 'package:irish_holiday/custom_widget/main_bg_img.dart';
import 'package:irish_holiday/utils/outfit_mood_board.dart';
import 'package:irish_holiday/values/colors.dart';
import 'package:irish_holiday/values/text_styles.dart';

/// One outfit photo in full, with the pieces to pack for it.
class OutfitPinScreen extends StatelessWidget {
  final OutfitPin pin;

  const OutfitPinScreen({super.key, required this.pin});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: MainImage(
        child: Column(
          children: [
            MainAppbar(title: 'Outfit idea'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Hero(
                      tag: pin.asset,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: AspectRatio(
                          aspectRatio: pin.aspectRatio,
                          child: Image.asset(
                            pin.asset,
                            fit: BoxFit.cover,
                            excludeFromSemantics: true,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(pin.title, style: AppTextStyles.textLBoldGreen()),
                    const SizedBox(height: 12),
                    Text('What to pack', style: AppTextStyles.textMbold()),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final piece in pin.pieces)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: AppColors.line),
                            ),
                            child: Text(piece, style: AppTextStyles.textS()),
                          ),
                      ],
                    ),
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
