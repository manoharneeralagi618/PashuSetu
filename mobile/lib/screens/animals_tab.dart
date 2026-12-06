import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/labels.dart';
import '../core/theme/app_colors.dart';
import '../data/models.dart';
import '../state/farm.dart';
import '../widgets/common.dart';
import 'animal_form_screen.dart';
import 'animal_record_screen.dart';

class AnimalsTab extends StatelessWidget {
  const AnimalsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final farm = context.watch<FarmState>();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'add-animal',
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const AnimalFormScreen())),
        backgroundColor: AppColors.primaryContainer,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text(t.addAnimal),
      ),
      body: RefreshIndicator(
        onRefresh: farm.refresh,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            PashuHeader(subtitle: t.animalsRegistered(farm.animals.length)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  if (farm.offline) OfflineBanner(onRetry: farm.refresh),
                  if (farm.animals.isEmpty && farm.loaded)
                    SectionCard(child: EmptyState(icon: Icons.pets, text: t.noAnimals))
                  else
                    for (final a in farm.animals) ...[AnimalTile(a), const SizedBox(height: 10)],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AnimalTile extends StatelessWidget {
  final Animal animal;
  final VoidCallback? onTap;
  final bool selected;

  const AnimalTile(this.animal, {super.key, this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final details = [
      speciesLabel(t, animal.species),
      if ((animal.breed ?? '').isNotEmpty) animal.breed!,
      if (animal.sex != null) animal.sex == 'female' ? t.female : t.male,
      if (animal.ageYears != null) t.ageYears(animal.ageYears!),
    ].join(' • ');

    return SectionCard(
      padding: const EdgeInsets.all(12),
      borderColor: selected ? AppColors.primary : null,
      color: selected ? AppColors.surfaceLow : null,
      onTap: onTap ??
          () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => AnimalRecordScreen(animalId: animal.id))),
      child: Row(
        children: [
          AnimalAvatar(url: animal.photoUrl),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        animal.displayName,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _StatusPill(animal.herdStatus),
                  ],
                ),
                const SizedBox(height: 2),
                Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                const SizedBox(height: 2),
                Text(
                  [
                    if ((animal.tagNumber ?? '').isNotEmpty) animal.tagNumber!,
                    animal.lastCheckedAt == null ? t.neverChecked : t.lastChecked(formatDate(context, animal.lastCheckedAt!)),
                  ].join(' • '),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primary),
                ),
              ],
            ),
          ),
          Icon(selected ? Icons.check_circle : Icons.chevron_right, color: selected ? AppColors.primary : AppColors.outline),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String status;

  const _StatusPill(this.status);

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    switch (status) {
      case 'isolate':
        return Pill(label: t.statusIsolate, fill: AppColors.urgentFill, border: AppColors.urgentBorder, content: AppColors.urgentContent);
      case 'vet':
        return Pill(label: t.statusWithVet, fill: AppColors.tertiaryFixed, border: AppColors.tertiaryFixedDim, content: AppColors.onTertiaryFixed);
      case 'watch':
        return Pill(label: t.statusWatch, fill: AppColors.monitorFill, border: AppColors.monitorBorder, content: AppColors.monitorContent);
      default:
        return Pill(label: t.statusNoConcern, fill: AppColors.healthyFill, border: AppColors.healthyBorder, content: AppColors.healthyContent);
    }
  }
}
