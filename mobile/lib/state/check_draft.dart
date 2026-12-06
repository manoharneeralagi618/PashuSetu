import 'package:flutter/material.dart';

import '../data/api.dart';
import '../data/models.dart';

const bodyAreas = ['mouth', 'skin', 'eyes', 'hooves'];

/// What the farmer has entered so far in the "check my animal" flow.
class CheckDraft extends ChangeNotifier {
  Animal? animal;
  final Map<String, String> photos = {}; // body area -> file path
  final Set<String> symptoms = {};
  String duration = '1-2 days';
  String notes = '';
  String? voicePath;
  int voiceSeconds = 0;

  bool get hasContent => symptoms.isNotEmpty || photos.isNotEmpty || voicePath != null;

  List<PhotoUpload> get photoUploads => [for (final e in photos.entries) PhotoUpload(e.value, e.key)];

  void start(Animal? a) {
    animal = a;
    photos.clear();
    symptoms.clear();
    duration = '1-2 days';
    notes = '';
    voicePath = null;
    voiceSeconds = 0;
    notifyListeners();
  }

  void selectAnimal(Animal a) {
    animal = a;
    notifyListeners();
  }

  void setPhoto(String area, String? path) {
    if (path == null) {
      photos.remove(area);
    } else {
      photos[area] = path;
    }
    notifyListeners();
  }

  void toggleSymptom(String code) {
    symptoms.contains(code) ? symptoms.remove(code) : symptoms.add(code);
    notifyListeners();
  }

  void setDuration(String d) {
    duration = d;
    notifyListeners();
  }

  void setVoice(String? path, int seconds) {
    voicePath = path;
    voiceSeconds = seconds;
    notifyListeners();
  }
}
