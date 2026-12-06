import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';

import '../../core/labels.dart';
import '../../core/theme/app_colors.dart';
import '../../data/api.dart';
import '../../data/offline_queue.dart';
import '../../state/check_draft.dart';
import '../../state/farm.dart';
import '../../widgets/common.dart';
import '../../widgets/pashusetu_emblem.dart';
import '../case_screen.dart';

/// Sends the health check. On success opens the result; with no connection saves it for later.
class SubmitScreen extends StatefulWidget {
  const SubmitScreen({super.key});

  @override
  State<SubmitScreen> createState() => _SubmitScreenState();
}

class _SubmitScreenState extends State<SubmitScreen> {
  String? _error;
  bool _offlineSaved = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _submit());
  }

  Future<Position?> _location() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, timeLimit: Duration(seconds: 10)),
      );
    } catch (_) {
      return await Geolocator.getLastKnownPosition();
    }
  }

  Future<void> _submit() async {
    setState(() => _error = null);
    final draft = context.read<CheckDraft>();
    final farm = context.read<FarmState>();
    final animal = draft.animal!;
    final pos = await _location();

    try {
      final result = await Api.instance.submitCase(
        animalId: animal.id,
        symptoms: draft.symptoms.toList(),
        photos: draft.photoUploads,
        duration: draft.duration,
        notes: draft.notes,
        voicePath: draft.voicePath,
        lat: pos?.latitude,
        lon: pos?.longitude,
      );
      farm.refresh();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => CaseScreen(caseId: result.summary.id, initial: result, fresh: true)),
        (r) => r.isFirst,
      );
    } on OfflineException {
      await farm.savePending(PendingCase(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        animalId: animal.id,
        animalLabel: animal.displayName,
        symptoms: draft.symptoms.toList(),
        photos: draft.photoUploads,
        duration: draft.duration,
        notes: draft.notes,
        voicePath: draft.voicePath,
        lat: pos?.latitude,
        lon: pos?.longitude,
        createdAt: DateTime.now(),
      ));
      if (mounted) setState(() => _offlineSaved = true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    Widget body;
    if (_offlineSaved) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.cloud_done_outlined, size: 72, color: AppColors.monitorContent),
          const SizedBox(height: 16),
          Text(t.savedOffline, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
          const SizedBox(height: 24),
          PrimaryButton(label: t.done, onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst)),
        ],
      );
    } else if (_error != null) {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, size: 64, color: AppColors.error),
          const SizedBox(height: 16),
          Text(_error!, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          PrimaryButton(label: t.retry, onPressed: _submit),
          TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(t.cancel)),
        ],
      );
    } else {
      body = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const PashuSetuEmblem(size: 96),
          const SizedBox(height: 28),
          const SizedBox(width: 200, child: LinearProgressIndicator(minHeight: 6)),
          const SizedBox(height: 20),
          Text(t.checking, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          Text(t.uploading, style: const TextStyle(color: AppColors.onSurfaceVariant)),
        ],
      );
    }

    return PopScope(
      canPop: _error != null || _offlineSaved,
      child: Scaffold(body: SafeArea(child: Center(child: Padding(padding: const EdgeInsets.all(32), child: body)))),
    );
  }
}
