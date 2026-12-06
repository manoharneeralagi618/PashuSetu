import 'dart:async';

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:record/record.dart';

import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models.dart';
import '../../state/check_draft.dart';
import '../../state/farm.dart';
import '../../widgets/common.dart';
import 'check_scaffold.dart';
import 'submit_screen.dart';

class SymptomsScreen extends StatefulWidget {
  const SymptomsScreen({super.key});

  @override
  State<SymptomsScreen> createState() => _SymptomsScreenState();
}

class _SymptomsScreenState extends State<SymptomsScreen> {
  late final _notes = TextEditingController(text: context.read<CheckDraft>().notes);

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final lang = context.lang;
    final farm = context.watch<FarmState>();
    final draft = context.watch<CheckDraft>();
    List<Symptom> group(String c) => farm.symptoms.where((s) => s.category == c).toList();

    return CheckScaffold(
      step: 3,
      title: t.whatDoYouNotice,
      bottom: PrimaryButton(
        label: t.getHealthCheck,
        icon: Icons.health_and_safety,
        onPressed: () {
          draft.notes = _notes.text;
          if (!draft.hasContent) {
            showMessage(context, t.needSomething);
            return;
          }
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const SubmitScreen()));
        },
      ),
      children: [
        _VoiceNoteCard(),
        _Group(title: t.dangerSigns, icon: Icons.warning_amber_rounded, danger: true, symptoms: group('red_flag'), lang: lang),
        _Group(title: t.feedingAndMilk, icon: Icons.local_drink_outlined, symptoms: group('appetite'), lang: lang),
        _Group(title: t.generalSigns, icon: Icons.monitor_heart_outlined, symptoms: group('general'), lang: lang),
        SectionTitle(t.sinceWhen),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final d in const ['today', '1-2 days', '3-5 days', 'more than 5 days'])
              ChoiceChip(
                label: Text(durationLabel(t, d)),
                selected: draft.duration == d,
                onSelected: (_) => draft.setDuration(d),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _notes,
          maxLines: 3,
          decoration: InputDecoration(labelText: t.notesHint, alignLabelWithHint: true),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

class _Group extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool danger;
  final List<Symptom> symptoms;
  final String lang;

  const _Group({required this.title, required this.icon, required this.symptoms, required this.lang, this.danger = false});

  @override
  Widget build(BuildContext context) {
    if (symptoms.isEmpty) return const SizedBox.shrink();
    final draft = context.watch<CheckDraft>();
    final color = danger ? AppColors.urgentContent : AppColors.primary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 10),
          child: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 6),
              Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: color)),
            ],
          ),
        ),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in symptoms)
              FilterChip(
                label: Text(s.name.of(lang)),
                selected: draft.symptoms.contains(s.code),
                onSelected: (_) => draft.toggleSymptom(s.code),
                selectedColor: danger ? AppColors.urgentFill : AppColors.primaryFixed,
                checkmarkColor: color,
                side: BorderSide(color: draft.symptoms.contains(s.code) ? color : AppColors.outlineVariant),
              ),
          ],
        ),
      ],
    );
  }
}

class _VoiceNoteCard extends StatefulWidget {
  @override
  State<_VoiceNoteCard> createState() => _VoiceNoteCardState();
}

class _VoiceNoteCardState extends State<_VoiceNoteCard> {
  final _recorder = AudioRecorder();
  final _player = AudioPlayer();
  Timer? _timer;
  int _seconds = 0;
  bool _recording = false;
  bool _playing = false;

  @override
  void dispose() {
    _timer?.cancel();
    _recorder.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (!await _recorder.hasPermission()) {
      if (mounted) showMessage(context, context.t.micPermission);
      return;
    }
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(encoder: AudioEncoder.aacLc, bitRate: 64000, numChannels: 1), path: path);
    setState(() {
      _recording = true;
      _seconds = 0;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _seconds++);
      if (_seconds >= 120) _stop();
    });
  }

  Future<void> _stop() async {
    _timer?.cancel();
    final path = await _recorder.stop();
    if (!mounted) return;
    setState(() => _recording = false);
    if (path != null && _seconds > 0) context.read<CheckDraft>().setVoice(path, _seconds);
  }

  Future<void> _play(String path) async {
    if (_playing) {
      await _player.stop();
      setState(() => _playing = false);
      return;
    }
    await _player.setFilePath(path);
    setState(() => _playing = true);
    await _player.play();
    if (mounted) setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final draft = context.watch<CheckDraft>();
    final has = draft.voicePath != null;

    return SectionCard(
      color: AppColors.surfaceLow,
      child: Row(
        children: [
          Material(
            color: _recording ? AppColors.error : AppColors.secondaryContainer,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: _recording ? _stop : _start,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Icon(_recording ? Icons.stop : Icons.mic, color: _recording ? Colors.white : AppColors.secondary, size: 28),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.voiceNote, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                Text(
                  _recording
                      ? t.recording(_seconds)
                      : has
                          ? '${draft.voiceSeconds}s'
                          : t.voiceNoteHint,
                  style: TextStyle(fontSize: 13, color: _recording ? AppColors.error : AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
          if (has && !_recording) ...[
            IconButton(
              tooltip: t.play,
              icon: Icon(_playing ? Icons.stop_circle_outlined : Icons.play_circle_outline, color: AppColors.primary),
              onPressed: () => _play(draft.voicePath!),
            ),
            IconButton(
              tooltip: t.remove,
              icon: const Icon(Icons.delete_outline, color: AppColors.error),
              onPressed: () => draft.setVoice(null, 0),
            ),
          ],
        ],
      ),
    );
  }
}
