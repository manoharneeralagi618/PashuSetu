import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/labels.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_decorations.dart';
import '../data/models.dart';
import '../state/farm.dart';
import '../state/session.dart';
import '../widgets/common.dart';
import 'case_screen.dart';
import 'shell.dart';

const _font = 'Plus Jakarta Sans';

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final session = context.watch<SessionState>();
    final farm = context.watch<FarmState>();
    final profile = session.profile!;
    final location = [profile.village, profile.district].where((e) => (e ?? '').isNotEmpty).join(' • ');

    return RefreshIndicator(
      onRefresh: farm.refresh,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          PashuHeader(location: location),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 8),
                if (farm.offline) OfflineBanner(onRetry: farm.refresh),
                _GreetingCard(name: profile.fullName),
                const SizedBox(height: 14),
                if (farm.pending.isNotEmpty) _PendingCard(count: farm.pending.length),
                if (farm.alerts.isNotEmpty) _AlertStrip(count: farm.alerts.length),
                _HerdCard(animals: farm.animals, loading: farm.loading && !farm.loaded),
                const SizedBox(height: 14),
                _CheckButton(onTap: () => AppShell.of(context).startCheck()),
                SectionTitle(
                  t.recentChecks,
                  trailing: farm.cases.length > 3
                      ? TextButton(onPressed: () => AppShell.of(context).goTo(2), child: Text(t.seeAll))
                      : null,
                ),
                if (farm.cases.isEmpty)
                  SectionCard(child: EmptyState(icon: Icons.medical_services_outlined, text: t.noChecks))
                else
                  for (final c in farm.cases.take(3)) ...[CaseTile(c), const SizedBox(height: 10)],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GreetingCard extends StatelessWidget {
  final String name;

  const _GreetingCard({required this.name});

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionState>();
    const order = ['en', 'kn', 'hi'];
    const names = {'en': 'English', 'kn': 'ಕನ್ನಡ', 'hi': 'हिन्दी'};
    final first = name.trim().split(' ').first;

    return SectionCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: AppColors.primaryFixed,
            child: Text(
              first.isEmpty ? '?' : first[0].toUpperCase(),
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.primary),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              context.t.namaste(first),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.onSurface, fontFamily: _font),
            ),
          ),
          const SizedBox(width: 8),
          InkWell(
            onTap: () {
              final next = order[(order.indexOf(session.language) + 1) % order.length];
              session.changeLanguage(next);
            },
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(color: AppColors.surfaceHigh, borderRadius: BorderRadius.circular(10)),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.translate, size: 14, color: AppColors.primary),
                  const SizedBox(width: 4),
                  Text(
                    names[session.language]!,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, fontFamily: _font),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HerdCard extends StatelessWidget {
  final List<Animal> animals;
  final bool loading;

  const _HerdCard({required this.animals, required this.loading});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    int count(String s) => animals.where((a) => a.herdStatus == s).length;
    final ok = count('ok'), watch = count('watch'), vet = count('vet'), isolate = count('isolate');

    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.shield_outlined, color: AppColors.primary, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t.myHerd.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                        color: AppColors.onSurfaceVariant,
                        fontFamily: _font,
                      ),
                    ),
                    Text(
                      loading ? t.loading : t.animalsRegistered(animals.length),
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, fontFamily: _font),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _StatTile(ok, t.statusNoConcern, Icons.check_circle, AppColors.healthyContent, AppColors.surfaceLow)),
              const SizedBox(width: 10),
              Expanded(child: _StatTile(watch, t.statusWatch, Icons.visibility, AppColors.monitorContent, AppColors.monitorFill)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _StatTile(vet, t.statusWithVet, Icons.medical_services_outlined, AppColors.tertiary, AppColors.tertiaryFixed)),
              const SizedBox(width: 10),
              Expanded(child: _StatTile(isolate, t.statusIsolate, Icons.notifications_active, AppColors.error, AppColors.urgentFill)),
            ],
          ),
          if (animals.isNotEmpty) ...[
            const SizedBox(height: 14),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 10,
                child: Row(
                  children: [
                    if (ok > 0) Expanded(flex: ok, child: Container(color: AppColors.primary)),
                    if (watch > 0) Expanded(flex: watch, child: Container(color: const Color(0xFFEAB308))),
                    if (vet > 0) Expanded(flex: vet, child: Container(color: AppColors.tertiary)),
                    if (isolate > 0) Expanded(flex: isolate, child: Container(color: AppColors.error)),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color color;
  final Color fill;

  const _StatTile(this.value, this.label, this.icon, this.color, this.fill);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$value', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color, fontFamily: _font)),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.onSurface, fontFamily: _font),
                ),
              ],
            ),
          ),
          Icon(icon, color: color, size: 20),
        ],
      ),
    );
  }
}

class _CheckButton extends StatelessWidget {
  final VoidCallback onTap;

  const _CheckButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primaryContainer,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), boxShadow: AppDecorations.emeraldGlow),
          child: Row(
            children: [
              const Icon(Icons.photo_camera, color: Colors.white, size: 30),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.t.checkMyAnimal.toUpperCase(),
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Colors.white, fontFamily: _font),
                    ),
                    Text(
                      context.t.checkMyAnimalSub,
                      style: const TextStyle(fontSize: 13, color: AppColors.onPrimaryContainer, fontFamily: _font),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class _PendingCard extends StatefulWidget {
  final int count;

  const _PendingCard({required this.count});

  @override
  State<_PendingCard> createState() => _PendingCardState();
}

class _PendingCardState extends State<_PendingCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SectionCard(
        color: AppColors.monitorFill,
        borderColor: AppColors.monitorBorder,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: [
            const Icon(Icons.cloud_upload_outlined, color: AppColors.monitorContent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.t.pendingUploads(widget.count),
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.monitorContent, fontFamily: _font),
              ),
            ),
            _busy
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : TextButton(
                    onPressed: () async {
                      final t = context.t;
                      final farm = context.read<FarmState>();
                      setState(() => _busy = true);
                      final n = await farm.syncPending();
                      if (!mounted) return;
                      setState(() => _busy = false);
                      showMessage(this.context, n > 0 ? t.uploadedPending(n) : t.serverUnreachable);
                    },
                    child: Text(context.t.uploadNow),
                  ),
          ],
        ),
      ),
    );
  }
}

class _AlertStrip extends StatelessWidget {
  final int count;

  const _AlertStrip({required this.count});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SectionCard(
        color: AppColors.urgentFill,
        borderColor: AppColors.urgentBorder,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => AppShell.of(context).goTo(3),
        child: Row(
          children: [
            const Icon(Icons.campaign, color: AppColors.urgentContent),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                context.t.activeAlerts(count),
                style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.urgentContent, fontFamily: _font),
              ),
            ),
            const Icon(Icons.chevron_right, color: AppColors.urgentContent),
          ],
        ),
      ),
    );
  }
}

/// One health check in a list.
class CaseTile extends StatelessWidget {
  final CaseSummary c;

  const CaseTile(this.c, {super.key});

  @override
  Widget build(BuildContext context) {
    final farm = context.read<FarmState>();
    final style = riskStyle(c.riskLevel);
    final disease = c.confirmedDisease ?? (c.suspected.isNotEmpty ? c.suspected.first.disease : null);

    return SectionCard(
      padding: const EdgeInsets.all(12),
      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CaseScreen(caseId: c.id))),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: style.fill, borderRadius: BorderRadius.circular(12)),
            child: Icon(style.icon, color: style.content),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.animalLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, fontFamily: _font),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    formatDate(context, c.createdAt),
                    if (disease != null) farm.diseaseName(disease, context.lang),
                  ].join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant, fontFamily: _font),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: [
                    if (c.riskLevel != null) Pill.risk(context, c.riskLevel),
                    Pill.status(context, c.status),
                  ],
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.outline),
        ],
      ),
    );
  }
}
