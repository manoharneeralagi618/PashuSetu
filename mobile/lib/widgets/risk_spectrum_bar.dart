import 'package:flutter/material.dart';
import '../core/labels.dart';
import '../core/theme/app_colors.dart';

class RiskSpectrumBar extends StatelessWidget {
  final int score; // 0 - 100

  const RiskSpectrumBar({
    super.key,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    final clampedScore = score.clamp(0, 100);
    final relativePosition = clampedScore / 100.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.t.riskScore(clampedScore),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Positioned needle above bar
        LayoutBuilder(
          builder: (context, constraints) {
            final barWidth = constraints.maxWidth;
            final indicatorOffset = (barWidth * relativePosition) - 12;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: EdgeInsets.only(left: indicatorOffset.clamp(0.0, barWidth - 24.0)),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$clampedScore',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            fontFamily: 'Plus Jakarta Sans',
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.arrow_drop_down,
                        size: 16,
                        color: AppColors.error,
                      ),
                    ],
                  ),
                ),
                // The 4-Tier Colored Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: SizedBox(
                    height: 12,
                    child: Row(
                      children: [
                        // Safe (0-25)
                        Expanded(
                          flex: 25,
                          child: Container(color: AppColors.primaryContainer),
                        ),
                        const SizedBox(width: 2),
                        // Monitor (26-50)
                        Expanded(
                          flex: 25,
                          child: Container(color: const Color(0xFFEAB308)),
                        ),
                        const SizedBox(width: 2),
                        // Attention (51-75)
                        Expanded(
                          flex: 25,
                          child: Container(color: const Color(0xFFF97316)),
                        ),
                        const SizedBox(width: 2),
                        // Urgent (76-100)
                        Expanded(
                          flex: 25,
                          child: Container(color: AppColors.error),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.t.riskLow,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: AppColors.primaryContainer,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
            Text(
              context.t.riskModerate,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFCA8A04),
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
            Text(
              context.t.riskHigh,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: Color(0xFFC2410C),
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
            Text(
              context.t.riskUrgent,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: AppColors.error,
                fontFamily: 'Plus Jakarta Sans',
              ),
            ),
          ],
        ),
      ],
    );
  }
}
