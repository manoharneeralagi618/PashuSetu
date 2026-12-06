DateTime? _date(dynamic v) => v == null ? null : DateTime.tryParse(v.toString())?.toLocal();
double? _num(dynamic v) => v == null ? null : (v is num ? v.toDouble() : double.tryParse(v.toString()));

/// Text available in English, Kannada and Hindi.
class LocalText {
  final String en;
  final String? kn;
  final String? hi;

  const LocalText(this.en, [this.kn, this.hi]);

  String of(String lang) {
    if (lang == 'kn' && (kn ?? '').isNotEmpty) return kn!;
    if (lang == 'hi' && (hi ?? '').isNotEmpty) return hi!;
    return en;
  }

  factory LocalText.fromJson(Map<String, dynamic> j, [String prefix = 'name']) =>
      LocalText(j['${prefix}_en'] ?? '', j['${prefix}_kn'], j['${prefix}_hi']);
}

class Profile {
  final String id;
  final String email;
  final String role;
  final String fullName;
  final String? phone;
  final String language;
  final String? village;
  final String? district;
  final double? lat;
  final double? lon;

  Profile({
    required this.id,
    required this.email,
    required this.role,
    required this.fullName,
    required this.language,
    this.phone,
    this.village,
    this.district,
    this.lat,
    this.lon,
  });

  bool get hasLocation => lat != null && lon != null;

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        id: j['id'],
        email: j['email'] ?? '',
        role: j['role'],
        fullName: j['full_name'] ?? '',
        phone: j['phone'],
        language: j['language'] ?? 'en',
        village: j['village'],
        district: j['district'],
        lat: _num(j['lat']),
        lon: _num(j['lon']),
      );
}

class Symptom {
  final String code;
  final LocalText name;
  final String category;
  final bool isRedFlag;

  Symptom({required this.code, required this.name, required this.category, required this.isRedFlag});

  factory Symptom.fromJson(Map<String, dynamic> j) => Symptom(
        code: j['code'],
        name: LocalText.fromJson(j),
        category: j['category'],
        isRedFlag: j['is_red_flag'] == true,
      );
}

class Disease {
  final String code;
  final LocalText name;

  Disease({required this.code, required this.name});

  factory Disease.fromJson(Map<String, dynamic> j) => Disease(code: j['code'], name: LocalText.fromJson(j));
}

class Animal {
  final String id;
  final String? tagNumber;
  final String? name;
  final String species;
  final String? breed;
  final String? sex;
  final DateTime? birthDate;
  final String? notes;
  final String? photoUrl;
  final String? lastRiskLevel;
  final String? lastCaseStatus;
  final DateTime? lastCheckedAt;

  Animal({
    required this.id,
    required this.species,
    this.tagNumber,
    this.name,
    this.breed,
    this.sex,
    this.birthDate,
    this.notes,
    this.photoUrl,
    this.lastRiskLevel,
    this.lastCaseStatus,
    this.lastCheckedAt,
  });

  String get displayName => (name ?? '').isNotEmpty ? name! : (tagNumber ?? '—');

  int? get ageYears {
    if (birthDate == null) return null;
    final now = DateTime.now();
    var years = now.year - birthDate!.year;
    if (now.month < birthDate!.month || (now.month == birthDate!.month && now.day < birthDate!.day)) years--;
    return years < 0 ? 0 : years;
  }

  /// Herd status derived from the latest health check.
  String get herdStatus {
    final open = lastCaseStatus != null && lastCaseStatus != 'closed';
    if (!open) return 'ok';
    if (lastCaseStatus == 'confirmed' || lastRiskLevel == 'urgent' || lastRiskLevel == 'high') return 'isolate';
    if (lastCaseStatus == 'vet_review' || lastCaseStatus == 'lab_pending') return 'vet';
    if (lastRiskLevel == 'moderate') return 'watch';
    return 'ok';
  }

  factory Animal.fromJson(Map<String, dynamic> j) => Animal(
        id: j['id'],
        tagNumber: j['tag_number'],
        name: j['name'],
        species: j['species'] ?? 'cattle',
        breed: j['breed'],
        sex: j['sex'],
        birthDate: _date(j['birth_date']),
        notes: j['notes'],
        photoUrl: j['photo_url'],
        lastRiskLevel: j['last_risk_level'],
        lastCaseStatus: j['last_case_status'],
        lastCheckedAt: _date(j['last_checked_at']),
      );
}

class Suspected {
  final String disease;
  final double match;

  Suspected(this.disease, this.match);

  factory Suspected.fromJson(Map<String, dynamic> j) =>
      Suspected(j['disease'], _num(j['match'] ?? j['probability']) ?? 0);
}

class CaseSummary {
  final String id;
  final String caseNumber;
  final String status;
  final String? riskLevel;
  final double? riskScore;
  final String? confirmedDisease;
  final DateTime createdAt;
  final String animalId;
  final String? animalName;
  final String? tagNumber;
  final String species;
  final String? assignedVetName;
  final List<Suspected> suspected;

  CaseSummary({
    required this.id,
    required this.caseNumber,
    required this.status,
    required this.createdAt,
    required this.animalId,
    required this.species,
    this.riskLevel,
    this.riskScore,
    this.confirmedDisease,
    this.animalName,
    this.tagNumber,
    this.assignedVetName,
    this.suspected = const [],
  });

  String get animalLabel => (animalName ?? '').isNotEmpty ? animalName! : (tagNumber ?? '');

  factory CaseSummary.fromJson(Map<String, dynamic> j) => CaseSummary(
        id: j['id'],
        caseNumber: j['case_number'],
        status: j['status'],
        riskLevel: j['risk_level'],
        riskScore: _num(j['risk_score']),
        confirmedDisease: j['confirmed_disease'],
        createdAt: _date(j['created_at']) ?? DateTime.now(),
        animalId: j['animal_id'],
        animalName: j['animal_name'],
        tagNumber: j['tag_number'],
        species: j['species'] ?? 'cattle',
        assignedVetName: j['assigned_vet_name'],
        suspected: ((j['suspected'] as List?) ?? []).map((e) => Suspected.fromJson(e)).toList(),
      );
}

/// Result of the image model and quality check for one photo.
class PhotoFinding {
  final String bodyArea;
  final bool usable;
  final List<String> issues;
  final Map<String, double> probabilities;
  final String? top;

  PhotoFinding({required this.bodyArea, required this.usable, required this.issues, required this.probabilities, this.top});

  factory PhotoFinding.fromJson(Map<String, dynamic> j) => PhotoFinding(
        bodyArea: j['body_area'] ?? 'other',
        usable: j['usable'] == true,
        issues: ((j['issues'] as List?) ?? []).map((e) => e.toString()).toList(),
        probabilities: ((j['probabilities'] as Map?) ?? {}).map((k, v) => MapEntry(k.toString(), (v as num).toDouble())),
        top: j['top'],
      );
}

class AiResult {
  final String riskLevel;
  final double riskScore;
  final double confidence;
  final List<Suspected> suspected;
  final int nearbyCases;
  final bool usedImages;
  final String disclaimer;
  final List<PhotoFinding> photoFindings;
  final Map<String, DateTime> vaccinated;
  final int recentCases;
  final Set<String> voiceSymptoms;

  AiResult({
    required this.riskLevel,
    required this.riskScore,
    required this.confidence,
    required this.suspected,
    required this.nearbyCases,
    required this.usedImages,
    required this.disclaimer,
    this.photoFindings = const [],
    this.vaccinated = const {},
    this.recentCases = 0,
    this.voiceSymptoms = const {},
  });

  factory AiResult.fromJson(Map<String, dynamic> j) {
    final findings = ((j['symptom_findings'] as List?) ?? []).whereType<Map>().toList();
    final nearby = findings.firstWhere((f) => f.containsKey('nearby_cases'), orElse: () => {});
    final recent = findings.firstWhere((f) => f['history'] == 'recent_cases', orElse: () => {});
    final photos = ((j['image_findings'] as List?) ?? [])
        .whereType<Map>()
        .map((f) => PhotoFinding.fromJson(Map<String, dynamic>.from(f)))
        .toList();
    return AiResult(
      riskLevel: j['risk_level'],
      riskScore: _num(j['risk_score']) ?? 0,
      confidence: _num(j['confidence']) ?? 0,
      suspected: ((j['suspected'] as List?) ?? []).map((e) => Suspected.fromJson(e)).toList(),
      nearbyCases: (nearby['nearby_cases'] as num?)?.toInt() ?? 0,
      usedImages: photos.any((p) => p.usable && p.probabilities.isNotEmpty),
      disclaimer: j['disclaimer'] ?? '',
      photoFindings: photos,
      vaccinated: {
        for (final f in findings.where((f) => f['history'] == 'vaccinated'))
          f['disease'].toString(): DateTime.tryParse(f['given_on'].toString()) ?? DateTime.now(),
      },
      recentCases: (recent['count'] as num?)?.toInt() ?? 0,
      voiceSymptoms: {
        for (final f in findings.where((f) => f['from_voice'] == true)) f['symptom'].toString(),
      },
    );
  }
}

class CasePhoto {
  final String bodyArea;
  final String? url;

  CasePhoto(this.bodyArea, this.url);
}

class VetReview {
  final String vetName;
  final String observations;
  final String? diagnosis;
  final String? diseaseCode;
  final String? advice;
  final DateTime createdAt;

  VetReview({
    required this.vetName,
    required this.observations,
    required this.createdAt,
    this.diagnosis,
    this.diseaseCode,
    this.advice,
  });

  factory VetReview.fromJson(Map<String, dynamic> j) => VetReview(
        vetName: j['vet_name'] ?? '',
        observations: j['observations'] ?? '',
        diagnosis: j['diagnosis'],
        diseaseCode: j['disease_code'],
        advice: j['advice'],
        createdAt: _date(j['created_at']) ?? DateTime.now(),
      );
}

class LabRequest {
  final String testType;
  final String sampleType;
  final String status;
  final String? outcome;
  final String? resultDisease;
  final DateTime createdAt;
  final DateTime? reportedAt;

  LabRequest({
    required this.testType,
    required this.sampleType,
    required this.status,
    required this.createdAt,
    this.outcome,
    this.resultDisease,
    this.reportedAt,
  });

  factory LabRequest.fromJson(Map<String, dynamic> j) => LabRequest(
        testType: j['test_type'] ?? '',
        sampleType: j['sample_type'] ?? '',
        status: j['status'],
        outcome: j['outcome'],
        resultDisease: j['result_disease'] ?? j['disease_code'],
        createdAt: _date(j['created_at'] ?? j['requested_at']) ?? DateTime.now(),
        reportedAt: _date(j['reported_at']),
      );
}

class Treatment {
  final String medicine;
  final String? dosage;
  final DateTime? startDate;
  final DateTime? endDate;
  final String? prescribedBy;

  Treatment({required this.medicine, this.dosage, this.startDate, this.endDate, this.prescribedBy});

  factory Treatment.fromJson(Map<String, dynamic> j) => Treatment(
        medicine: j['medicine'] ?? '',
        dosage: j['dosage'],
        startDate: _date(j['start_date']),
        endDate: _date(j['end_date']),
        prescribedBy: j['prescribed_by'],
      );
}

class CaseDetail {
  final CaseSummary summary;
  final String? duration;
  final String? notes;
  final String? voiceUrl;
  final String? voiceTranscript;
  final List<CasePhoto> photos;
  final List<Symptom> symptoms;
  final AiResult? aiResult;
  final List<VetReview> reviews;
  final List<LabRequest> labRequests;
  final List<Treatment> treatments;

  CaseDetail({
    required this.summary,
    required this.photos,
    required this.symptoms,
    required this.reviews,
    required this.labRequests,
    required this.treatments,
    this.duration,
    this.notes,
    this.voiceUrl,
    this.voiceTranscript,
    this.aiResult,
  });

  factory CaseDetail.fromJson(Map<String, dynamic> j) => CaseDetail(
        summary: CaseSummary.fromJson(j),
        duration: j['symptom_duration'],
        notes: j['notes'],
        voiceUrl: j['voice_url'],
        voiceTranscript: j['voice_transcript'],
        photos: ((j['photos'] as List?) ?? []).map((p) => CasePhoto(p['body_area'], p['url'])).toList(),
        symptoms: ((j['symptoms'] as List?) ?? [])
            .map((s) => Symptom.fromJson({...s, 'category': s['category'] ?? ''}))
            .toList(),
        aiResult: j['ai_result'] == null ? null : AiResult.fromJson(j['ai_result']),
        reviews: ((j['reviews'] as List?) ?? []).map((r) => VetReview.fromJson(r)).toList(),
        labRequests: ((j['lab_requests'] as List?) ?? []).map((r) => LabRequest.fromJson(r)).toList(),
        treatments: ((j['treatments'] as List?) ?? []).map((t) => Treatment.fromJson(t)).toList(),
      );
}

class Vaccination {
  final String vaccine;
  final DateTime givenOn;
  final DateTime? nextDue;
  final String? givenBy;

  Vaccination({required this.vaccine, required this.givenOn, this.nextDue, this.givenBy});

  factory Vaccination.fromJson(Map<String, dynamic> j) => Vaccination(
        vaccine: j['vaccine'],
        givenOn: _date(j['given_on']) ?? DateTime.now(),
        nextDue: _date(j['next_due']),
        givenBy: j['given_by'],
      );
}

class HealthRecord {
  final Animal animal;
  final List<Vaccination> vaccinations;
  final List<Treatment> treatments;
  final List<VetReview> consultations;
  final List<LabRequest> labResults;
  final List<CaseSummary> screenings;

  HealthRecord({
    required this.animal,
    required this.vaccinations,
    required this.treatments,
    required this.consultations,
    required this.labResults,
    required this.screenings,
  });

  factory HealthRecord.fromJson(Map<String, dynamic> j) {
    final animal = Animal.fromJson(j['animal']);
    return HealthRecord(
      animal: animal,
      vaccinations: ((j['vaccinations'] as List?) ?? []).map((v) => Vaccination.fromJson(v)).toList(),
      treatments: ((j['treatments'] as List?) ?? []).map((t) => Treatment.fromJson(t)).toList(),
      consultations: ((j['consultations'] as List?) ?? []).map((c) => VetReview.fromJson(c)).toList(),
      labResults: ((j['lab_results'] as List?) ?? []).map((l) => LabRequest.fromJson(l)).toList(),
      screenings: ((j['screenings'] as List?) ?? [])
          .map((s) => CaseSummary.fromJson({...s, 'animal_id': animal.id, 'species': animal.species}))
          .toList(),
    );
  }
}

class Alert {
  final String id;
  final String title;
  final String message;
  final String severity;
  final LocalText? diseaseName;
  final int radiusM;
  final String? createdByName;
  final DateTime createdAt;

  Alert({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    required this.radiusM,
    required this.createdAt,
    this.diseaseName,
    this.createdByName,
  });

  factory Alert.fromJson(Map<String, dynamic> j) => Alert(
        id: j['id'],
        title: j['title'],
        message: j['message'],
        severity: j['severity'],
        diseaseName: j['disease_name'] == null
            ? null
            : LocalText(j['disease_name'], j['disease_name_kn'], j['disease_name_hi']),
        radiusM: (j['radius_m'] as num).toInt(),
        createdByName: j['created_by_name'],
        createdAt: _date(j['created_at']) ?? DateTime.now(),
      );
}
