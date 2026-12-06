import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/labels.dart';
import '../state/farm.dart';
import '../widgets/common.dart';
import 'home_tab.dart';
import 'shell.dart';

/// All health checks, newest first.
class CasesTab extends StatelessWidget {
  const CasesTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final farm = context.watch<FarmState>();

    return RefreshIndicator(
      onRefresh: farm.refresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          PashuHeader(subtitle: t.healthChecks),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                if (farm.offline) OfflineBanner(onRetry: farm.refresh),
                PrimaryButton(
                  label: t.checkMyAnimal,
                  icon: Icons.photo_camera,
                  onPressed: () => AppShell.of(context).startCheck(),
                ),
                const SizedBox(height: 16),
                if (farm.cases.isEmpty)
                  SectionCard(child: EmptyState(icon: Icons.medical_services_outlined, text: t.noChecks))
                else
                  for (final c in farm.cases) ...[CaseTile(c), const SizedBox(height: 10)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
