import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';

/// A health check saved on the phone because the server could not be reached.
class PendingCase {
  final String id;
  final String animalId;
  final String animalLabel;
  final List<String> symptoms;
  final List<PhotoUpload> photos;
  final String? duration;
  final String? notes;
  final String? voicePath;
  final double? lat;
  final double? lon;
  final DateTime createdAt;

  PendingCase({
    required this.id,
    required this.animalId,
    required this.animalLabel,
    required this.symptoms,
    required this.photos,
    required this.createdAt,
    this.duration,
    this.notes,
    this.voicePath,
    this.lat,
    this.lon,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'animal_id': animalId,
        'animal_label': animalLabel,
        'symptoms': symptoms,
        'photos': photos.map((p) => p.toJson()).toList(),
        'duration': duration,
        'notes': notes,
        'voice_path': voicePath,
        'lat': lat,
        'lon': lon,
        'created_at': createdAt.toIso8601String(),
      };

  factory PendingCase.fromJson(Map<String, dynamic> j) => PendingCase(
        id: j['id'],
        animalId: j['animal_id'],
        animalLabel: j['animal_label'] ?? '',
        symptoms: List<String>.from(j['symptoms'] ?? []),
        photos: ((j['photos'] as List?) ?? []).map((p) => PhotoUpload.fromJson(p)).toList(),
        duration: j['duration'],
        notes: j['notes'],
        voicePath: j['voice_path'],
        lat: (j['lat'] as num?)?.toDouble(),
        lon: (j['lon'] as num?)?.toDouble(),
        createdAt: DateTime.tryParse(j['created_at'] ?? '') ?? DateTime.now(),
      );
}

class OfflineQueue {
  static const _key = 'pending_cases';

  static Future<List<PendingCase>> load() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_key) ?? []).map((s) => PendingCase.fromJson(jsonDecode(s))).toList();
  }

  static Future<void> _save(List<PendingCase> items) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, items.map((e) => jsonEncode(e.toJson())).toList());
  }

  /// Copy the files into app storage so they survive cache clean-up, then store the request.
  static Future<void> add(PendingCase item) async {
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/pending/${item.id}');
    await dir.create(recursive: true);

    Future<String> keep(String path) async {
      final name = path.split(Platform.pathSeparator).last;
      final target = '${dir.path}/$name';
      if (path != target) await File(path).copy(target);
      return target;
    }

    final photos = <PhotoUpload>[for (final p in item.photos) PhotoUpload(await keep(p.path), p.bodyArea)];
    final voice = item.voicePath == null ? null : await keep(item.voicePath!);
    final stored = PendingCase(
      id: item.id,
      animalId: item.animalId,
      animalLabel: item.animalLabel,
      symptoms: item.symptoms,
      photos: photos,
      duration: item.duration,
      notes: item.notes,
      voicePath: voice,
      lat: item.lat,
      lon: item.lon,
      createdAt: item.createdAt,
    );
    await _save([...await load(), stored]);
  }

  static Future<void> remove(String id) async {
    await _save((await load()).where((e) => e.id != id).toList());
    final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/pending/$id');
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  /// Try to upload every saved case. Returns how many were uploaded.
  static Future<int> flush() async {
    var uploaded = 0;
    for (final item in await load()) {
      try {
        await Api.instance.submitCase(
          animalId: item.animalId,
          symptoms: item.symptoms,
          photos: item.photos,
          duration: item.duration,
          notes: item.notes,
          voicePath: item.voicePath,
          lat: item.lat,
          lon: item.lon,
        );
        await remove(item.id);
        uploaded++;
      } on OfflineException {
        break;
      } on ApiException catch (e) {
        // The server rejected it (for example the animal was deleted); drop it so it does not block the queue.
        if (e.status >= 400 && e.status < 500 && e.status != 401) await remove(item.id);
      }
    }
    return uploaded;
  }
}
