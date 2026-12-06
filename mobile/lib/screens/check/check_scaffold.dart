import 'package:flutter/material.dart';

import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';

const checkSteps = 3;

/// Common layout for the check flow: step indicator, title, scrolling content, fixed bottom button.
class CheckScaffold extends StatelessWidget {
  final int step;
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final Widget bottom;

  const CheckScaffold({
    super.key,
    required this.step,
    required this.title,
    required this.children,
    required this.bottom,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(context.t.checkMyAnimal),
        actions: [
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      for (var i = 1; i <= checkSteps; i++)
                        Expanded(
                          child: Container(
                            height: 6,
                            margin: EdgeInsets.only(right: i < checkSteps ? 6 : 0),
                            decoration: BoxDecoration(
                              color: i <= step ? AppColors.primaryContainer : AppColors.surfaceHighest,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    context.t.stepOf(step, checkSteps).toUpperCase(),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant)),
                  ],
                ],
              ),
            ),
            Expanded(
              child: ListView(padding: const EdgeInsets.all(16), children: children),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLowest,
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 8, offset: const Offset(0, -2))],
              ),
              child: bottom,
            ),
          ],
        ),
      ),
    );
  }
}
