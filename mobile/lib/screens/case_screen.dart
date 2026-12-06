import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config.dart';
import '../core/labels.dart';
import '../core/theme/app_colors.dart';
import '../data/api.dart';
import '../data/models.dart';
import '../state/farm.dart';
import '../widgets/common.dart';
import '../widgets/risk_spectrum_bar.dart';

/// Result of a health check and its progress through vet review and lab testing.
class CaseScreen extends StatefulWidget {
  final String caseId;
  final CaseDetail? initial;
  final bool fresh;

  const CaseScreen({super.key, required this.caseId, this.initial, this.fresh = false});

  @override
  State<CaseScreen> createState() => _CaseScreenState();
}

class _CaseScreenState extends State<CaseScreen> {
  CaseDetail? _case;
  Object? _error;
  bool _requesting = false;
  final _tts = FlutterTts();
  bool _speaking = false;

  @override
  void initState() {
    super.initState();
    _case = widget.initial;
    if (_case == null) _load();
    _tts.setCompletionHandler(() {
      if (mounted) setState(() => _speaking = false);
    });
  }

  @override
  void dispose() {
    _tts.stop();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final c = await Api.instance.caseDetail(widget.caseId);
      if (mounted) {
        setState(() {
          _case = c;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _requestVet() async {
    setState(() => _requesting = true);
    try {
      final c = await Api.instance.requestReview(widget.caseId);
      if (!mounted) return;
      setState(() => _case = c);
      context.read<FarmState>().refresh();
      showMessage(context, context.t.sentToVet);
    } on OfflineException {
      if (mounted) showMessage(context, context.t.serverUnreachable);
    } on ApiException catch (e) {
      if (mounted) showMessage(context, e.message);
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  Future<void> _speak(String text) async {
    if (_speaking) {
      await _tts.stop();
      setState(() => _speaking = false);
      return;
    }
    const voices = {'en': 'en-IN', 'kn': 'kn-IN', 'hi': 'hi-IN'};
    await _tts.setLanguage(voices[context.lang] ?? 'en-IN');
    await _tts.setSpeechRate(0.45);
    setState(() => _speaking = true);
    await _tts.speak(text);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    return Scaffold(
      appBar: AppBar(
        title: Text(t.resultTitle),
        leading: widget.fresh
            ? IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst))
            : null,
      ),
      body: _case == null
          ? (_error == null
              ? const Center(child: CircularProgressIndicator())
              : EmptyState(
                  icon: Icons.cloud_off,
                  text: _error is OfflineException ? t.serverUnreachable : t.errorGeneric,
                  action: OutlinedButton(onPressed: _load, child: Text(t.retry)),
                ))
          : RefreshIndicator(onRefresh: _load, child: _body(context, _case!)),
    );
  }

  Widget _body(BuildContext context, CaseDetail c) {
    final t = context.t;
    final lang = context.lang;
    final farm = context.watch<FarmState>();
    final ai = c.aiResult;
    final s = c.summary;
    final style = riskStyle(s.riskLevel);
    final canRequest = s.status == 'screened' || s.status == 'submitted';
    final advice = adviceFor(t, s.riskLevel);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Risk summary
        SectionCard(
          color: style.fill,
          borderColor: style.border,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(style.icon, color: style.content, size: 32),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          riskLabel(t, s.riskLevel).toUpperCase(),
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: style.content),
                        ),
                        Text(
                          '${s.animalLabel} • ${formatDateTime(context, s.createdAt)}',
                          style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  Pill.status(context, s.status),
                ],
              ),
              if (s.confirmedDisease != null) ...[
                const SizedBox(height: 12),
                Text(
                  t.confirmedDisease(farm.diseaseName(s.confirmedDisease!, lang)),
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.urgentContent),
                ),
              ],
              if (ai != null) ...[
                const SizedBox(height: 16),
                RiskSpectrumBar(score: ai.riskScore.round()),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        _Disclaimer(text: t.disclaimer),

        // What to do
        SectionTitle(
          t.whatToDo,
          trailing: TextButton.icon(
            onPressed: () => _speak(advice),
            icon: Icon(_speaking ? Icons.stop : Icons.volume_up),
            label: Text(t.listen),
          ),
        ),
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(advice, style: const TextStyle(fontSize: 15, height: 1.4)),
              if (s.riskLevel == 'urgent' || s.riskLevel == 'high') ...[
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => launchUrl(Uri.parse('tel:${AppConfig.helpline}')),
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.error, side: const BorderSide(color: AppColors.error)),
                  icon: const Icon(Icons.call),
                  label: Text(t.callHelpline),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (canRequest)
          PrimaryButton(label: t.askVet, icon: Icons.medical_services, busy: _requesting, onPressed: _requestVet)
        else if (s.assignedVetName != null)
          SectionCard(
            color: AppColors.tertiaryFixed,
            borderColor: AppColors.tertiaryFixedDim,
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                const Icon(Icons.medical_services, color: AppColors.onTertiaryFixed),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(t.assignedTo(s.assignedVetName!),
                      style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.onTertiaryFixed)),
                ),
              ],
            ),
          ),

        // Progress
        SectionTitle(t.progress),
        _ProgressSteps(status: s.status, hasLab: c.labRequests.isNotEmpty),

        // Possible conditions
        if (ai != null) ...[
          SectionTitle(t.possibleConditions),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (ai.suspected.isEmpty) Text(t.noPattern),
                for (final sp in ai.suspected) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(farm.diseaseName(sp.disease, lang), style: const TextStyle(fontWeight: FontWeight.w800)),
                      ),
                      Text(t.matchPercent((sp.match * 100).round()),
                          style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.onSurfaceVariant)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: sp.match.clamp(0, 1).toDouble(),
                      minHeight: 8,
                      backgroundColor: AppColors.surfaceHigh,
                      color: AppColors.primaryContainer,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                const Divider(),
                Text(t.confidence((ai.confidence * 100).round()), style: const TextStyle(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                if (!ai.usedImages)
                  Text(t.basedOnSymptoms, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                if (ai.nearbyCases > 0) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_searching, size: 16, color: AppColors.urgentContent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(t.nearbyCases(ai.nearbyCases),
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.urgentContent)),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],

        // Photo check
        if (ai != null && ai.photoFindings.isNotEmpty) ...[
          SectionTitle(t.photoCheck),
          SectionCard(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                for (final f in ai.photoFindings) _PhotoFindingRow(finding: f, diseaseName: (d) => farm.diseaseName(d, lang)),
              ],
            ),
          ),
        ],

        // Health history used in the check
        if (ai != null && (ai.vaccinated.isNotEmpty || ai.recentCases > 0)) ...[
          SectionTitle(t.healthHistory),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final e in ai.vaccinated.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(Icons.vaccines, size: 18, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(child: Text(t.vaccinatedNote(farm.diseaseName(e.key, lang), formatDate(context, e.value)))),
                      ],
                    ),
                  ),
                if (ai.recentCases > 0)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.history, size: 18, color: AppColors.urgentContent),
                      const SizedBox(width: 8),
                      Expanded(child: Text(t.recentCasesNote)),
                    ],
                  ),
              ],
            ),
          ),
        ],

        // Vet notes
        if (c.reviews.isNotEmpty) ...[
          SectionTitle(t.vetNotes),
          for (final r in c.reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${r.vetName} • ${formatDate(context, r.createdAt)}',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                    const SizedBox(height: 6),
                    if (r.diagnosis != null) Text('${t.diagnosis}: ${r.diagnosis}', style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(r.observations),
                    if ((r.advice ?? '').isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text('${t.advice}: ${r.advice}', style: const TextStyle(fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
            ),
        ],
        if (c.treatments.isNotEmpty) ...[
          SectionTitle(t.treatments),
          for (final tr in c.treatments)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.medication_outlined, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(child: Text([tr.medicine, if ((tr.dosage ?? '').isNotEmpty) tr.dosage!].join(' • '))),
                  ],
                ),
              ),
            ),
        ],

        // Lab
        if (c.labRequests.isNotEmpty) ...[
          SectionTitle(t.labTest),
          for (final l in c.labRequests)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SectionCard(
                padding: const EdgeInsets.all(12),
                borderColor: l.outcome == 'positive' ? AppColors.urgentBorder : null,
                child: Row(
                  children: [
                    const Icon(Icons.biotech_outlined, color: AppColors.primary),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${l.testType} • ${l.sampleType}', style: const TextStyle(fontWeight: FontWeight.w800)),
                          Text(
                            l.outcome == null
                                ? labStatusLabel(t, l.status)
                                : [
                                    outcomeLabel(t, l.outcome!),
                                    if (l.resultDisease != null) farm.diseaseName(l.resultDisease!, lang),
                                  ].join(' • '),
                            style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],

        // What was submitted
        if (c.symptoms.isNotEmpty) ...[
          SectionTitle(t.symptoms),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final sy in c.symptoms)
                Chip(
                  avatar: (ai?.voiceSymptoms.contains(sy.code) ?? false)
                      ? Icon(Icons.mic, size: 16, color: AppColors.primary, semanticLabel: t.fromVoice)
                      : null,
                  label: Text(sy.name.of(lang)),
                  backgroundColor: sy.isRedFlag ? AppColors.urgentFill : AppColors.surfaceLow,
                  side: BorderSide(color: sy.isRedFlag ? AppColors.urgentBorder : AppColors.outlineVariant),
                ),
            ],
          ),
          if (c.duration != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Text('${t.sinceWhen} ${durationLabel(t, c.duration!)}',
                  style: const TextStyle(color: AppColors.onSurfaceVariant)),
            ),
        ],
        if (c.photos.isNotEmpty) ...[
          SectionTitle(t.photos),
          SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: c.photos.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) => ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: c.photos[i].url == null
                    ? Container(width: 120, color: AppColors.surfaceHigh)
                    : Image.network(c.photos[i].url!, width: 120, height: 120, fit: BoxFit.cover),
              ),
            ),
          ),
        ],
        if (c.voiceUrl != null) ...[
          SectionTitle(t.yourVoiceNote),
          _VoicePlayer(url: c.voiceUrl!),
          if ((c.voiceTranscript ?? '').isNotEmpty) ...[
            const SizedBox(height: 8),
            SectionCard(
              color: AppColors.surfaceLow,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.whatWeHeard, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primary)),
                  const SizedBox(height: 4),
                  Text('"${c.voiceTranscript}"', style: const TextStyle(fontStyle: FontStyle.italic, height: 1.4)),
                ],
              ),
            ),
          ],
        ],
        const SizedBox(height: 32),
      ],
    );
  }
}

class _Disclaimer extends StatelessWidget {
  final String text;

  const _Disclaimer({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.tertiaryFixed.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.tertiaryFixedDim),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: AppColors.tertiary, size: 20),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: AppColors.onTertiaryFixed, height: 1.35))),
        ],
      ),
    );
  }
}

class _ProgressSteps extends StatelessWidget {
  final String status;
  final bool hasLab;

  const _ProgressSteps({required this.status, required this.hasLab});

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    const order = ['screened', 'vet_review', 'lab_pending', 'confirmed'];
    final reached = status == 'closed' ? 3 : order.indexOf(status).clamp(0, 3);
    final steps = [t.stepChecked, t.stepVet, t.stepLab, t.stepResult];

    return SectionCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      child: Row(
        children: [
          for (var i = 0; i < steps.length; i++)
            Expanded(
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: Container(height: 2, color: i == 0 ? Colors.transparent : (i <= reached ? AppColors.primary : AppColors.surfaceHighest))),
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: i <= reached ? AppColors.primary : AppColors.surfaceHighest,
                        child: Icon(
                          i < reached || (i == reached && (status == 'confirmed' || status == 'closed')) ? Icons.check : Icons.circle,
                          size: i <= reached ? 15 : 8,
                          color: i <= reached ? Colors.white : AppColors.outline,
                        ),
                      ),
                      Expanded(child: Container(height: 2, color: i == steps.length - 1 ? Colors.transparent : (i < reached ? AppColors.primary : AppColors.surfaceHighest))),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    steps[i],
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: i == reached ? FontWeight.w800 : FontWeight.w500,
                      color: i == 2 && !hasLab && reached > 2 ? AppColors.outline : AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _VoicePlayer extends StatefulWidget {
  final String url;

  const _VoicePlayer({required this.url});

  @override
  State<_VoicePlayer> createState() => _VoicePlayerState();
}

class _VoicePlayerState extends State<_VoicePlayer> {
  final _player = AudioPlayer();
  bool _playing = false;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
      return;
    }
    try {
      await _player.setUrl(widget.url);
      setState(() => _playing = true);
      await _player.play();
    } catch (_) {
      if (mounted) showMessage(context, context.t.errorGeneric);
    }
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.all(8),
      child: ListTile(
        leading: Icon(_playing ? Icons.stop_circle : Icons.play_circle, color: AppColors.primary, size: 36),
        title: Text(context.t.voiceNote),
        onTap: _toggle,
      ),
    );
  }
}

class _PhotoFindingRow extends StatelessWidget {
  final PhotoFinding finding;
  final String Function(String) diseaseName;

  const _PhotoFindingRow({required this.finding, required this.diseaseName});

  String _issue(BuildContext context, String code) {
    final t = context.t;
    return switch (code) {
      'too_dark' => t.issueTooDark,
      'too_bright' => t.issueTooBright,
      'blurry' => t.issueBlurry,
      'too_small' => t.issueTooSmall,
      _ => t.issueUnreadable,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final f = finding;
    final IconData icon;
    final Color color;
    final String text;
    String? sub;
    if (!f.usable) {
      icon = Icons.no_photography_outlined;
      color = AppColors.monitorContent;
      text = f.issues.map((i) => _issue(context, i)).join(', ');
      sub = t.retakeHint;
    } else if (f.top == null) {
      icon = Icons.photo_outlined;
      color = AppColors.onSurfaceVariant;
      text = t.photoNotAnalysed;
    } else if (f.top == 'healthy') {
      icon = Icons.check_circle_outline;
      color = AppColors.healthyContent;
      text = t.photoLooksHealthy;
    } else {
      icon = Icons.warning_amber_rounded;
      color = AppColors.urgentContent;
      text = t.photoSignsOf(diseaseName(f.top!), ((f.probabilities[f.top] ?? 0) * 100).round());
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(areaIcon(f.bodyArea), color: AppColors.primary, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(areaLabel(t, f.bodyArea), style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: 4),
                    Expanded(child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 13))),
                  ],
                ),
                if (sub != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.onSurfaceVariant)),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
