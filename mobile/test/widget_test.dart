import 'package:flutter_test/flutter_test.dart';
import 'package:pashusetu/data/models.dart';

void main() {
  group('Animal.herdStatus', () {
    Animal make({String? risk, String? status}) =>
        Animal(id: 'a', species: 'cattle', lastRiskLevel: risk, lastCaseStatus: status);

    test('no checks means no concern', () => expect(make().herdStatus, 'ok'));
    test('closed case means no concern', () => expect(make(risk: 'high', status: 'closed').herdStatus, 'ok'));
    test('high risk open case means isolate', () => expect(make(risk: 'high', status: 'screened').herdStatus, 'isolate'));
    test('confirmed means isolate', () => expect(make(risk: 'low', status: 'confirmed').herdStatus, 'isolate'));
    test('with vet', () => expect(make(risk: 'moderate', status: 'vet_review').herdStatus, 'vet'));
    test('moderate screened means watch', () => expect(make(risk: 'moderate', status: 'screened').herdStatus, 'watch'));
  });

  test('LocalText falls back to English', () {
    const t = LocalText('Fever', 'ಜ್ವರ', null);
    expect(t.of('kn'), 'ಜ್ವರ');
    expect(t.of('hi'), 'Fever');
  });

  test('AiResult reads nearby case count', () {
    final r = AiResult.fromJson({
      'risk_level': 'high',
      'risk_score': '62.5',
      'confidence': '0.46',
      'suspected': [
        {'disease': 'lsd', 'match': 0.64}
      ],
      'image_findings': [],
      'symptom_findings': [
        {'symptom': 'skin_nodules', 'red_flag': true},
        {'nearby_cases': 3}
      ],
    });
    expect(r.nearbyCases, 3);
    expect(r.riskScore, 62.5);
    expect(r.suspected.first.disease, 'lsd');
    expect(r.usedImages, isFalse);
  });
}
