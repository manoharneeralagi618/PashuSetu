import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/labels.dart';
import '../core/theme/app_colors.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../state/farm.dart';
import '../widgets/common.dart';
import 'animal_form_screen.dart';
import 'case_screen.dart';
import 'shell.dart';

/// Digital health passport for one animal.
class AnimalRecordScreen extends StatefulWidget {
  final String animalId;

  const AnimalRecordScreen({super.key, required this.animalId});

  @override
  State<AnimalRecordScreen> createState() => _AnimalRecordScreenState();
}

class _AnimalRecordScreenState extends State<AnimalRecordScreen> {
  late Future<HealthRecord> _future = Api.instance.healthRecord(widget.animalId);

  void _reload() => setState(() => _future = Api.instance.healthRecord(widget.animalId));

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(title: Text(t.healthRecord)),
      body: FutureBuilder<HealthRecord>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return EmptyState(
              icon: Icons.cloud_off,
              text: snap.error is OfflineException ? t.serverUnreachable : t.errorGeneric,
              action: OutlinedButton(onPressed: _reload, child: Text(t.retry)),
            );
          }
          final r = snap.data!;
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _AnimalHeader(animal: r.animal, onChanged: _reload),
                const SizedBox(height: 12),
                PrimaryButton(
                  label: t.checkMyAnimal,
                  icon: Icons.photo_camera,
                  onPressed: () {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    AppShell.of(context).startCheck(r.animal.id);
                  },
                ),
                SectionTitle(
                  t.vaccinations,
                  trailing: TextButton.icon(
                    onPressed: () async {
                      final added = await showModalBottomSheet<bool>(
                        context: context,
                        isScrollControlled: true,
                        builder: (_) => _VaccinationSheet(animalId: r.animal.id),
                      );
                      if (added == true) _reload();
                    },
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(t.addVaccination),
                  ),
                ),
                if (r.vaccinations.isEmpty) _Nothing(),
                for (final v in r.vaccinations)
                  _RecordTile(
                    icon: Icons.vaccines,
                    title: v.vaccine,
                    lines: [
                      '${t.givenOn}: ${formatDate(context, v.givenOn)}',
                      if (v.nextDue != null) t.nextDueOn(formatDate(context, v.nextDue!)),
                      if ((v.givenBy ?? '').isNotEmpty) v.givenBy!,
                    ],
                    highlight: v.nextDue != null && v.nextDue!.isBefore(DateTime.now().add(const Duration(days: 14))),
                  ),
                SectionTitle(t.consultations),
                if (r.consultations.isEmpty) _Nothing(),
                for (final c in r.consultations)
                  _RecordTile(
                    icon: Icons.medical_services_outlined,
                    title: c.diagnosis ?? c.observations,
                    lines: [
                      '${c.vetName} • ${formatDate(context, c.createdAt)}',
                      if (c.diagnosis != null) c.observations,
                      if ((c.advice ?? '').isNotEmpty) '${t.advice}: ${c.advice}',
                    ],
                  ),
                SectionTitle(t.treatments),
                if (r.treatments.isEmpty) _Nothing(),
                for (final tr in r.treatments)
                  _RecordTile(
                    icon: Icons.medication_outlined,
                    title: tr.medicine,
                    lines: [
                      if ((tr.dosage ?? '').isNotEmpty) tr.dosage!,
                      [
                        if (tr.startDate != null) formatDate(context, tr.startDate!),
                        if (tr.endDate != null) formatDate(context, tr.endDate!),
                      ].join(' – '),
                      if ((tr.prescribedBy ?? '').isNotEmpty) t.prescribedBy(tr.prescribedBy!),
                    ],
                  ),
                SectionTitle(t.labResults),
                if (r.labResults.isEmpty) _Nothing(),
                for (final l in r.labResults)
                  _RecordTile(
                    icon: Icons.biotech_outlined,
                    title: '${l.testType} • ${l.sampleType}',
                    lines: [
                      labStatusLabel(t, l.status),
                      if (l.outcome != null)
                        [
                          outcomeLabel(t, l.outcome!),
                          if (l.resultDisease != null) context.read<FarmState>().diseaseName(l.resultDisease!, context.lang),
                        ].join(' • '),
                      formatDate(context, l.reportedAt ?? l.createdAt),
                    ],
                    highlight: l.outcome == 'positive',
                  ),
                SectionTitle(t.healthChecks),
                if (r.screenings.isEmpty) _Nothing(),
                for (final s in r.screenings)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SectionCard(
                      padding: const EdgeInsets.all(12),
                      onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => CaseScreen(caseId: s.id))),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(formatDate(context, s.createdAt), style: const TextStyle(fontWeight: FontWeight.w700)),
                                const SizedBox(height: 6),
                                Wrap(spacing: 6, runSpacing: 4, children: [
                                  if (s.riskLevel != null) Pill.risk(context, s.riskLevel),
                                  Pill.status(context, s.status),
                                ]),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: AppColors.outline),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 24),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _AnimalHeader extends StatelessWidget {
  final Animal animal;
  final VoidCallback onChanged;

  const _AnimalHeader({required this.animal, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return SectionCard(
      child: Row(
        children: [
          AnimalAvatar(url: animal.photoUrl, size: 80),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(animal.displayName, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                Text(
                  [
                    speciesLabel(t, animal.species),
                    if ((animal.breed ?? '').isNotEmpty) animal.breed!,
                    if (animal.sex != null) animal.sex == 'female' ? t.female : t.male,
                    if (animal.ageYears != null) t.ageYears(animal.ageYears!),
                  ].join(' • '),
                  style: const TextStyle(fontSize: 13, color: AppColors.onSurfaceVariant),
                ),
                if ((animal.tagNumber ?? '').isNotEmpty)
                  Text(animal.tagNumber!, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: t.editAnimal,
            onPressed: () async {
              final saved = await Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => AnimalFormScreen(animal: animal)));
              if (saved != null) onChanged();
            },
          ),
        ],
      ),
    );
  }
}

class _RecordTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<String> lines;
  final bool highlight;

  const _RecordTile({required this.icon, required this.title, required this.lines, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SectionCard(
        padding: const EdgeInsets.all(12),
        borderColor: highlight ? AppColors.urgentBorder : null,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: highlight ? AppColors.urgentContent : AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
                  for (final l in lines.where((l) => l.isNotEmpty))
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(l, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Nothing extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Text(context.t.nothingRecorded, style: const TextStyle(color: AppColors.onSurfaceVariant)),
      );
}

class _VaccinationSheet extends StatefulWidget {
  final String animalId;

  const _VaccinationSheet({required this.animalId});

  @override
  State<_VaccinationSheet> createState() => _VaccinationSheetState();
}

class _VaccinationSheetState extends State<_VaccinationSheet> {
  final _vaccine = TextEditingController();
  final _by = TextEditingController();
  DateTime _given = DateTime.now();
  DateTime? _next;
  bool _busy = false;

  @override
  void dispose() {
    _vaccine.dispose();
    _by.dispose();
    super.dispose();
  }

  Future<DateTime?> _pick(DateTime initial, DateTime first, DateTime last) =>
      showDatePicker(context: context, initialDate: initial, firstDate: first, lastDate: last);

  Future<void> _save() async {
    if (_vaccine.text.trim().isEmpty) return;
    setState(() => _busy = true);
    final f = DateFormat('yyyy-MM-dd');
    try {
      await Api.instance.addVaccination(widget.animalId, {
        'vaccine': _vaccine.text.trim(),
        'given_on': f.format(_given),
        if (_next != null) 'next_due': f.format(_next!),
        if (_by.text.trim().isNotEmpty) 'given_by': _by.text.trim(),
      });
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showMessage(context, context.t.errorGeneric);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final now = DateTime.now();
    return Padding(
      padding: EdgeInsets.only(left: 16, right: 16, top: 16, bottom: MediaQuery.of(context).viewInsets.bottom + 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.addVaccination, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              for (final v in const ['FMD', 'Lumpy Skin', 'HS', 'BQ', 'Brucellosis'])
                ActionChip(label: Text(v), onPressed: () => setState(() => _vaccine.text = v)),
            ],
          ),
          const SizedBox(height: 8),
          TextField(controller: _vaccine, decoration: InputDecoration(labelText: t.vaccineName)),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.givenOn),
            subtitle: Text(formatDate(context, _given)),
            trailing: const Icon(Icons.edit_calendar),
            onTap: () async {
              final d = await _pick(_given, DateTime(now.year - 5), now);
              if (d != null) setState(() => _given = d);
            },
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(t.nextDue),
            subtitle: Text(_next == null ? '—' : formatDate(context, _next!)),
            trailing: const Icon(Icons.edit_calendar),
            onTap: () async {
              final d = await _pick(_next ?? now.add(const Duration(days: 180)), now, DateTime(now.year + 3));
              if (d != null) setState(() => _next = d);
            },
          ),
          TextField(controller: _by, decoration: InputDecoration(labelText: t.givenBy)),
          const SizedBox(height: 16),
          PrimaryButton(label: t.save, busy: _busy, onPressed: _save),
        ],
      ),
    );
  }
}
