import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/labels.dart';
import '../core/theme/app_colors.dart';
import '../data/models.dart';
import '../state/farm.dart';
import '../state/session.dart';
import '../widgets/common.dart';
import 'shell.dart';

class AlertsTab extends StatelessWidget {
  const AlertsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final farm = context.watch<FarmState>();
    final hasLocation = context.watch<SessionState>().profile?.hasLocation ?? false;

    return RefreshIndicator(
      onRefresh: farm.refresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          PashuHeader(subtitle: t.diseaseAlerts),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                if (farm.offline) OfflineBanner(onRetry: farm.refresh),
                if (!hasLocation)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SectionCard(
                      color: AppColors.surfaceLow,
                      onTap: () => AppShell.of(context).goTo(4),
                      child: Row(
                        children: [
                          const Icon(Icons.my_location, color: AppColors.primary),
                          const SizedBox(width: 10),
                          Expanded(child: Text(t.alertsNeedLocation)),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    ),
                  ),
                if (farm.alerts.isEmpty)
                  SectionCard(child: EmptyState(icon: Icons.verified_user_outlined, text: t.noAlerts))
                else
                  for (final a in farm.alerts) ...[_AlertCard(a), const SizedBox(height: 10)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertCard extends StatelessWidget {
  final Alert alert;

  const _AlertCard(this.alert);

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final Color fill, border, content;
    final String severity;
    switch (alert.severity) {
      case 'critical':
        fill = AppColors.errorContainer;
        border = AppColors.error;
        content = AppColors.onErrorContainer;
        severity = t.severityCritical;
        break;
      case 'info':
        fill = AppColors.tertiaryFixed;
        border = AppColors.tertiaryFixedDim;
        content = AppColors.onTertiaryFixed;
        severity = t.severityInfo;
        break;
      default:
        fill = AppColors.urgentFill;
        border = AppColors.urgentBorder;
        content = AppColors.urgentContent;
        severity = t.severityWarning;
    }
    final km = (alert.radiusM / 1000).toStringAsFixed(alert.radiusM % 1000 == 0 ? 0 : 1);

    return SectionCard(
      color: fill,
      borderColor: border,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.campaign, color: content),
              const SizedBox(width: 8),
              Pill(label: severity, fill: Colors.white, border: border, content: content),
              const Spacer(),
              Text(formatDate(context, alert.createdAt), style: TextStyle(fontSize: 12, color: content)),
            ],
          ),
          const SizedBox(height: 10),
          Text(alert.title, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: content)),
          if (alert.diseaseName != null)
            Text(alert.diseaseName!.of(context.lang), style: TextStyle(fontWeight: FontWeight.w700, color: content)),
          const SizedBox(height: 6),
          Text(alert.message, style: const TextStyle(fontSize: 14, height: 1.4)),
          const SizedBox(height: 8),
          Text(
            [t.alertArea(km), if ((alert.createdByName ?? '').isNotEmpty) t.issuedBy(alert.createdByName!)].join(' • '),
            style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
