// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get appName => 'ಪಶುಸೇತು';

  @override
  String get tagline => 'ಜಾನುವಾರು ಆರೋಗ್ಯ ಆರೈಕೆ';

  @override
  String get signIn => 'ಲಾಗಿನ್';

  @override
  String get signingIn => 'ಲಾಗಿನ್ ಆಗುತ್ತಿದೆ…';

  @override
  String get email => 'ಇಮೇಲ್';

  @override
  String get password => 'ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get newFarmer => 'ಹೊಸ ರೈತರೇ? ಖಾತೆ ತೆರೆಯಿರಿ';

  @override
  String get createAccount => 'ಖಾತೆ ತೆರೆಯಿರಿ';

  @override
  String get haveAccount => 'ಈಗಾಗಲೇ ನೋಂದಾಯಿಸಿದ್ದೀರಾ? ಲಾಗಿನ್ ಮಾಡಿ';

  @override
  String get fullName => 'ಪೂರ್ಣ ಹೆಸರು';

  @override
  String get phone => 'ಫೋನ್ ಸಂಖ್ಯೆ';

  @override
  String get village => 'ಗ್ರಾಮ';

  @override
  String get district => 'ಜಿಲ್ಲೆ';

  @override
  String get fieldRequired => 'ಅಗತ್ಯವಿದೆ';

  @override
  String get invalidEmail => 'ಸರಿಯಾದ ಇಮೇಲ್ ನಮೂದಿಸಿ';

  @override
  String get passwordTooShort => 'ಕನಿಷ್ಠ 6 ಅಕ್ಷರಗಳು';

  @override
  String get loginFailed => 'ಇಮೇಲ್ ಅಥವಾ ಪಾಸ್‌ವರ್ಡ್ ತಪ್ಪಾಗಿದೆ';

  @override
  String get professionalUseWeb =>
      'ಈ ಆ್ಯಪ್ ರೈತರಿಗಾಗಿ. ಪಶುವೈದ್ಯರು, ಪ್ರಯೋಗಾಲಯ ಸಿಬ್ಬಂದಿ ಮತ್ತು ಅಧಿಕಾರಿಗಳು ಪಶುಸೇತು ವೆಬ್ ಡ್ಯಾಶ್‌ಬೋರ್ಡ್ ಬಳಸಿ.';

  @override
  String get signOut => 'ಲಾಗ್ ಔಟ್';

  @override
  String get navHome => 'ಮುಖಪುಟ';

  @override
  String get navAnimals => 'ನನ್ನ ಜಾನುವಾರು';

  @override
  String get navHealth => 'ಆರೋಗ್ಯ';

  @override
  String get navAlerts => 'ಎಚ್ಚರಿಕೆ';

  @override
  String get navProfile => 'ಪ್ರೊಫೈಲ್';

  @override
  String namaste(String name) {
    return 'ನಮಸ್ಕಾರ, $name';
  }

  @override
  String get myHerd => 'ನನ್ನ ಹಿಂಡು';

  @override
  String animalsRegistered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಜಾನುವಾರು ನೋಂದಣಿ',
      one: '1 ಜಾನುವಾರು ನೋಂದಣಿ',
      zero: 'ಯಾವುದೇ ಜಾನುವಾರು ನೋಂದಣಿ ಆಗಿಲ್ಲ',
    );
    return '$_temp0';
  }

  @override
  String get statusNoConcern => 'ಸಮಸ್ಯೆ ಇಲ್ಲ';

  @override
  String get statusWatch => 'ನಿಗಾವಹಿಸಿ';

  @override
  String get statusWithVet => 'ವೈದ್ಯರ ಬಳಿ';

  @override
  String get statusIsolate => 'ಪ್ರತ್ಯೇಕಿಸಿ';

  @override
  String get checkMyAnimal => 'ನನ್ನ ಜಾನುವಾರು ಪರೀಕ್ಷಿಸಿ';

  @override
  String get checkMyAnimalSub => 'ಫೋಟೋ, ಲಕ್ಷಣಗಳು ಮತ್ತು ಧ್ವನಿ ಸಂದೇಶ';

  @override
  String get recentChecks => 'ಇತ್ತೀಚಿನ ಆರೋಗ್ಯ ಪರೀಕ್ಷೆಗಳು';

  @override
  String get noChecks => 'ಇನ್ನೂ ಯಾವುದೇ ಆರೋಗ್ಯ ಪರೀಕ್ಷೆ ಇಲ್ಲ';

  @override
  String get seeAll => 'ಎಲ್ಲಾ ನೋಡಿ';

  @override
  String activeAlerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ನಿಮ್ಮ ಪ್ರದೇಶದಲ್ಲಿ $count ರೋಗ ಎಚ್ಚರಿಕೆಗಳು',
      one: 'ನಿಮ್ಮ ಪ್ರದೇಶದಲ್ಲಿ 1 ರೋಗ ಎಚ್ಚರಿಕೆ',
    );
    return '$_temp0';
  }

  @override
  String pendingUploads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ಆರೋಗ್ಯ ಪರೀಕ್ಷೆಗಳು ಅಪ್‌ಲೋಡ್‌ಗೆ ಬಾಕಿ',
      one: '1 ಆರೋಗ್ಯ ಪರೀಕ್ಷೆ ಅಪ್‌ಲೋಡ್‌ಗೆ ಬಾಕಿ',
    );
    return '$_temp0';
  }

  @override
  String get uploadNow => 'ಈಗ ಅಪ್‌ಲೋಡ್ ಮಾಡಿ';

  @override
  String get savedOffline =>
      'ಇಂಟರ್ನೆಟ್ ಇಲ್ಲ. ಆರೋಗ್ಯ ಪರೀಕ್ಷೆ ನಿಮ್ಮ ಫೋನ್‌ನಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ, ಇಂಟರ್ನೆಟ್ ಬಂದಾಗ ಅಪ್‌ಲೋಡ್ ಆಗುತ್ತದೆ.';

  @override
  String uploadedPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಉಳಿಸಿದ $count ಆರೋಗ್ಯ ಪರೀಕ್ಷೆಗಳು ಅಪ್‌ಲೋಡ್ ಆದವು',
      one: 'ಉಳಿಸಿದ 1 ಆರೋಗ್ಯ ಪರೀಕ್ಷೆ ಅಪ್‌ಲೋಡ್ ಆಯಿತು',
    );
    return '$_temp0';
  }

  @override
  String get riskLow => 'ಕಡಿಮೆ ಅಪಾಯ';

  @override
  String get riskModerate => 'ಮಧ್ಯಮ ಅಪಾಯ';

  @override
  String get riskHigh => 'ಹೆಚ್ಚಿನ ಅಪಾಯ';

  @override
  String get riskUrgent => 'ತುರ್ತು';

  @override
  String get caseSubmitted => 'ಸಲ್ಲಿಸಲಾಗಿದೆ';

  @override
  String get caseScreened => 'ಪರೀಕ್ಷಿಸಲಾಗಿದೆ';

  @override
  String get caseVetReview => 'ಪಶುವೈದ್ಯರ ಬಳಿ';

  @override
  String get caseLabPending => 'ಪ್ರಯೋಗಾಲಯ ಪರೀಕ್ಷೆ ನಡೆಯುತ್ತಿದೆ';

  @override
  String get caseConfirmed => 'ದೃಢಪಡಿಸಲಾಗಿದೆ';

  @override
  String get caseClosed => 'ಮುಕ್ತಾಯ';

  @override
  String get addAnimal => 'ಜಾನುವಾರು ಸೇರಿಸಿ';

  @override
  String get editAnimal => 'ಜಾನುವಾರು ಮಾಹಿತಿ ಬದಲಿಸಿ';

  @override
  String get tagNumber => 'ಕಿವಿ ಟ್ಯಾಗ್ ಸಂಖ್ಯೆ';

  @override
  String get animalName => 'ಹೆಸರು';

  @override
  String get species => 'ಜಾನುವಾರು ವಿಧ';

  @override
  String get speciesCattle => 'ಹಸು / ಎತ್ತು';

  @override
  String get speciesBuffalo => 'ಎಮ್ಮೆ';

  @override
  String get speciesGoat => 'ಮೇಕೆ';

  @override
  String get speciesSheep => 'ಕುರಿ';

  @override
  String get speciesOther => 'ಇತರೆ';

  @override
  String get breed => 'ತಳಿ';

  @override
  String get sex => 'ಲಿಂಗ';

  @override
  String get female => 'ಹೆಣ್ಣು';

  @override
  String get male => 'ಗಂಡು';

  @override
  String get birthDate => 'ಹುಟ್ಟಿದ ದಿನಾಂಕ';

  @override
  String ageYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years ವರ್ಷ',
      one: '1 ವರ್ಷ',
      zero: '1 ವರ್ಷಕ್ಕಿಂತ ಕಡಿಮೆ',
    );
    return '$_temp0';
  }

  @override
  String get notes => 'ಟಿಪ್ಪಣಿ';

  @override
  String get save => 'ಉಳಿಸಿ';

  @override
  String get saving => 'ಉಳಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get saved => 'ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get delete => 'ಅಳಿಸಿ';

  @override
  String get cancel => 'ರದ್ದು';

  @override
  String get deleteAnimal => 'ಜಾನುವಾರು ಅಳಿಸಿ';

  @override
  String get deleteAnimalConfirm =>
      'ಈ ಜಾನುವಾರು ಮತ್ತು ಅದರ ಎಲ್ಲಾ ಆರೋಗ್ಯ ದಾಖಲೆಗಳನ್ನು ಅಳಿಸಬೇಕೇ?';

  @override
  String get addPhoto => 'ಫೋಟೋ ಸೇರಿಸಿ';

  @override
  String get changePhoto => 'ಫೋಟೋ ಬದಲಿಸಿ';

  @override
  String get noAnimals => 'ಆರೋಗ್ಯ ಪರೀಕ್ಷೆ ಆರಂಭಿಸಲು ನಿಮ್ಮ ಮೊದಲ ಜಾನುವಾರು ಸೇರಿಸಿ';

  @override
  String get tagExists => 'ಈ ಕಿವಿ ಟ್ಯಾಗ್ ಹೊಂದಿರುವ ಜಾನುವಾರು ಈಗಾಗಲೇ ಇದೆ';

  @override
  String lastChecked(String date) {
    return 'ಕೊನೆಯ ಪರೀಕ್ಷೆ: $date';
  }

  @override
  String get neverChecked => 'ಇನ್ನೂ ಪರೀಕ್ಷಿಸಿಲ್ಲ';

  @override
  String get healthRecord => 'ಆರೋಗ್ಯ ದಾಖಲೆ';

  @override
  String get vaccinations => 'ಲಸಿಕೆಗಳು';

  @override
  String get treatments => 'ಚಿಕಿತ್ಸೆಗಳು';

  @override
  String get consultations => 'ಪಶುವೈದ್ಯರ ಭೇಟಿಗಳು';

  @override
  String get labResults => 'ಪ್ರಯೋಗಾಲಯ ಫಲಿತಾಂಶಗಳು';

  @override
  String get healthChecks => 'ಆರೋಗ್ಯ ಪರೀಕ್ಷೆಗಳು';

  @override
  String get addVaccination => 'ಲಸಿಕೆ ಸೇರಿಸಿ';

  @override
  String get vaccineName => 'ಲಸಿಕೆ';

  @override
  String get givenOn => 'ನೀಡಿದ ದಿನಾಂಕ';

  @override
  String get nextDue => 'ಮುಂದಿನ ದಿನಾಂಕ';

  @override
  String get givenBy => 'ನೀಡಿದವರು';

  @override
  String nextDueOn(String date) {
    return 'ಮುಂದಿನ ಲಸಿಕೆ $date';
  }

  @override
  String get nothingRecorded => 'ಇನ್ನೂ ಏನೂ ದಾಖಲಾಗಿಲ್ಲ';

  @override
  String prescribedBy(String name) {
    return '$name ಸೂಚಿಸಿದ್ದು';
  }

  @override
  String stepOf(int step, int total) {
    return 'ಹಂತ $step / $total';
  }

  @override
  String get whichAnimal => 'ಯಾವ ಜಾನುವಾರು ಅಸ್ವಸ್ಥವಾಗಿದೆ?';

  @override
  String get takePhotos => 'ಫೋಟೋ ತೆಗೆಯಿರಿ';

  @override
  String get photosHint =>
      'ಸ್ಪಷ್ಟ ಫೋಟೋಗಳು ಪಶುವೈದ್ಯರಿಗೆ ಸಹಾಯ ಮಾಡುತ್ತವೆ. ಸಮಸ್ಯೆ ಕಾಣುವ ಭಾಗಗಳ ಫೋಟೋ ತೆಗೆಯಿರಿ.';

  @override
  String get areaMouth => 'ಬಾಯಿ ಮತ್ತು ಮೂತಿ';

  @override
  String get areaSkin => 'ಚರ್ಮ ಮತ್ತು ದೇಹ';

  @override
  String get areaEyes => 'ಕಣ್ಣು ಮತ್ತು ತಲೆ';

  @override
  String get areaHooves => 'ಗೊರಸು ಮತ್ತು ಕಾಲು';

  @override
  String get camera => 'ಕ್ಯಾಮೆರಾ';

  @override
  String get gallery => 'ಗ್ಯಾಲರಿ';

  @override
  String get remove => 'ತೆಗೆದುಹಾಕಿ';

  @override
  String get next => 'ಮುಂದೆ';

  @override
  String get skipPhotos => 'ಫೋಟೋ ಇಲ್ಲದೆ ಮುಂದುವರಿಸಿ';

  @override
  String photosTaken(int count) {
    return '4 ರಲ್ಲಿ $count ಫೋಟೋ';
  }

  @override
  String get whatDoYouNotice => 'ನೀವು ಏನು ಗಮನಿಸಿದ್ದೀರಿ?';

  @override
  String get dangerSigns => 'ಅಪಾಯದ ಲಕ್ಷಣಗಳು';

  @override
  String get feedingAndMilk => 'ಮೇವು ಮತ್ತು ಹಾಲು';

  @override
  String get generalSigns => 'ಸಾಮಾನ್ಯ ಲಕ್ಷಣಗಳು';

  @override
  String get sinceWhen => 'ಯಾವಾಗಿನಿಂದ?';

  @override
  String get durToday => 'ಇಂದು';

  @override
  String get dur12 => '1-2 ದಿನ';

  @override
  String get dur35 => '3-5 ದಿನ';

  @override
  String get durMore => '5 ದಿನಕ್ಕಿಂತ ಹೆಚ್ಚು';

  @override
  String get notesHint => 'ಪಶುವೈದ್ಯರಿಗೆ ಇನ್ನೇನಾದರೂ ಹೇಳಬೇಕೇ? (ಐಚ್ಛಿಕ)';

  @override
  String get voiceNote => 'ಧ್ವನಿ ಸಂದೇಶ';

  @override
  String get voiceNoteHint => 'ಸಮಸ್ಯೆಯನ್ನು ನಿಮ್ಮ ಮಾತಿನಲ್ಲಿ ಹೇಳಿ';

  @override
  String get tapToRecord => 'ರೆಕಾರ್ಡ್ ಮಾಡಲು ಒತ್ತಿ';

  @override
  String recording(int seconds) {
    return 'ರೆಕಾರ್ಡ್ ಆಗುತ್ತಿದೆ… $seconds ಸೆ';
  }

  @override
  String get stop => 'ನಿಲ್ಲಿಸಿ';

  @override
  String get play => 'ಕೇಳಿ';

  @override
  String get micPermission => 'ಧ್ವನಿ ಸಂದೇಶಕ್ಕಾಗಿ ಮೈಕ್ರೋಫೋನ್ ಅನುಮತಿ ನೀಡಿ';

  @override
  String get getHealthCheck => 'ಆರೋಗ್ಯ ಪರೀಕ್ಷೆ ಪಡೆಯಿರಿ';

  @override
  String get needSomething => 'ಕನಿಷ್ಠ ಒಂದು ಲಕ್ಷಣ, ಫೋಟೋ ಅಥವಾ ಧ್ವನಿ ಸಂದೇಶ ಸೇರಿಸಿ';

  @override
  String get checking => 'ನಿಮ್ಮ ಜಾನುವಾರು ಪರೀಕ್ಷಿಸಲಾಗುತ್ತಿದೆ…';

  @override
  String get uploading => 'ಫೋಟೋ ಮತ್ತು ವಿವರಗಳು ಅಪ್‌ಲೋಡ್ ಆಗುತ್ತಿವೆ…';

  @override
  String get resultTitle => 'ಆರೋಗ್ಯ ಪರೀಕ್ಷೆ ಫಲಿತಾಂಶ';

  @override
  String get disclaimer =>
      'ಇದು ಪ್ರಾಥಮಿಕ ಪರೀಕ್ಷೆ ಮಾತ್ರ, ರೋಗನಿರ್ಣಯ ಅಲ್ಲ. ಯಾವುದೇ ರೋಗವನ್ನು ದೃಢಪಡಿಸಲು ಪಶುವೈದ್ಯರು ಜಾನುವಾರನ್ನು ಪರೀಕ್ಷಿಸಬೇಕು.';

  @override
  String get possibleConditions => 'ಸಂಭವನೀಯ ರೋಗಗಳು';

  @override
  String matchPercent(int percent) {
    return '$percent% ಹೊಂದಿಕೆ';
  }

  @override
  String get noPattern => 'ಲಕ್ಷಣಗಳು ಯಾವುದೇ ನಿರ್ದಿಷ್ಟ ರೋಗಕ್ಕೆ ಹೊಂದುವುದಿಲ್ಲ.';

  @override
  String get whatToDo => 'ಈಗ ಏನು ಮಾಡಬೇಕು';

  @override
  String get adviceLow =>
      'ಯಾವುದೇ ಗಂಭೀರ ಲಕ್ಷಣಗಳಿಲ್ಲ. ಜಾನುವಾರನ್ನು ಗಮನಿಸುತ್ತಿರಿ, ಹೆಚ್ಚಾದರೆ ಮತ್ತೆ ಪರೀಕ್ಷಿಸಿ.';

  @override
  String get adviceModerate =>
      'ಕೆಲವು ಎಚ್ಚರಿಕೆ ಲಕ್ಷಣಗಳಿವೆ. ಜಾನುವಾರನ್ನು ಹಿಂಡಿನಿಂದ ಪ್ರತ್ಯೇಕವಾಗಿಡಿ ಮತ್ತು ಪಶುವೈದ್ಯರ ಸಲಹೆ ಪಡೆಯಿರಿ.';

  @override
  String get adviceHigh =>
      'ಗಂಭೀರ ಲಕ್ಷಣಗಳಿವೆ. ಜಾನುವಾರನ್ನು ಈಗಲೇ ಪ್ರತ್ಯೇಕಿಸಿ, ಜಾನುವಾರು ಸಾಗಿಸಬೇಡಿ ಅಥವಾ ಮಾರಬೇಡಿ, ಪಶುವೈದ್ಯರ ಪರಿಶೀಲನೆ ಕೇಳಿ.';

  @override
  String get adviceUrgent =>
      'ತುರ್ತು ಲಕ್ಷಣಗಳಿವೆ. ಜಾನುವಾರನ್ನು ಪ್ರತ್ಯೇಕಿಸಿ ಮತ್ತು ಈಗಲೇ ಪಶುವೈದ್ಯರಿಗೆ ಅಥವಾ 1962 ಸಹಾಯವಾಣಿಗೆ ಕರೆ ಮಾಡಿ.';

  @override
  String confidence(int percent) {
    return 'ವಿಶ್ವಾಸ $percent%';
  }

  @override
  String get basedOnSymptoms =>
      'ನೀವು ತಿಳಿಸಿದ ಲಕ್ಷಣಗಳ ಆಧಾರದ ಮೇಲೆ. ಫೋಟೋಗಳನ್ನು ಪಶುವೈದ್ಯರಿಗೆ ಕಳುಹಿಸಲಾಗುತ್ತದೆ.';

  @override
  String nearbyCases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ಇತ್ತೀಚೆಗೆ 5 ಕಿ.ಮೀ ಒಳಗೆ $count ಗಂಭೀರ ಪ್ರಕರಣಗಳು ವರದಿಯಾಗಿವೆ',
      one: 'ಇತ್ತೀಚೆಗೆ 5 ಕಿ.ಮೀ ಒಳಗೆ 1 ಗಂಭೀರ ಪ್ರಕರಣ ವರದಿಯಾಗಿದೆ',
    );
    return '$_temp0';
  }

  @override
  String riskScore(int score) {
    return 'ಅಪಾಯ ಅಂಕ $score / 100';
  }

  @override
  String get askVet => 'ಪಶುವೈದ್ಯರ ಪರಿಶೀಲನೆ ಕೇಳಿ';

  @override
  String get sentToVet => 'ಪಶುವೈದ್ಯರಿಗೆ ಕಳುಹಿಸಲಾಗಿದೆ';

  @override
  String assignedTo(String name) {
    return '$name ಅವರಿಗೆ ನಿಯೋಜಿಸಲಾಗಿದೆ';
  }

  @override
  String get listen => 'ಕೇಳಿ';

  @override
  String get callHelpline => '1962 ಕರೆ ಮಾಡಿ';

  @override
  String get done => 'ಮುಗಿಯಿತು';

  @override
  String get progress => 'ಪ್ರಗತಿ';

  @override
  String get stepChecked => 'ಆರೋಗ್ಯ ಪರೀಕ್ಷೆ';

  @override
  String get stepVet => 'ವೈದ್ಯರ ಪರಿಶೀಲನೆ';

  @override
  String get stepLab => 'ಪ್ರಯೋಗಾಲಯ';

  @override
  String get stepResult => 'ಫಲಿತಾಂಶ';

  @override
  String get vetNotes => 'ಪಶುವೈದ್ಯರ ಟಿಪ್ಪಣಿ';

  @override
  String get diagnosis => 'ರೋಗನಿರ್ಣಯ';

  @override
  String get advice => 'ಸಲಹೆ';

  @override
  String get labTest => 'ಪ್ರಯೋಗಾಲಯ ಪರೀಕ್ಷೆ';

  @override
  String get labRequested => 'ಕೋರಲಾಗಿದೆ';

  @override
  String get labSampleCollected => 'ಮಾದರಿ ಸಂಗ್ರಹಿಸಲಾಗಿದೆ';

  @override
  String get labReceived => 'ಪ್ರಯೋಗಾಲಯ ತಲುಪಿದೆ';

  @override
  String get labTesting => 'ಪರೀಕ್ಷೆ ನಡೆಯುತ್ತಿದೆ';

  @override
  String get labCompleted => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get labRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get outcomePositive => 'ಪಾಸಿಟಿವ್';

  @override
  String get outcomeNegative => 'ನೆಗೆಟಿವ್';

  @override
  String get outcomeInconclusive => 'ಸ್ಪಷ್ಟವಾಗಿಲ್ಲ';

  @override
  String confirmedDisease(String disease) {
    return 'ದೃಢಪಟ್ಟಿದೆ: $disease';
  }

  @override
  String get photos => 'ಫೋಟೋಗಳು';

  @override
  String get symptoms => 'ಲಕ್ಷಣಗಳು';

  @override
  String get yourVoiceNote => 'ನಿಮ್ಮ ಧ್ವನಿ ಸಂದೇಶ';

  @override
  String get diseaseAlerts => 'ರೋಗ ಎಚ್ಚರಿಕೆಗಳು';

  @override
  String get noAlerts => 'ನಿಮ್ಮ ಪ್ರದೇಶದಲ್ಲಿ ಯಾವುದೇ ರೋಗ ಎಚ್ಚರಿಕೆ ಇಲ್ಲ';

  @override
  String alertArea(String km) {
    return 'ಪ್ರದೇಶ: ಸುತ್ತಲೂ $km ಕಿ.ಮೀ';
  }

  @override
  String issuedBy(String name) {
    return '$name ಹೊರಡಿಸಿದ್ದು';
  }

  @override
  String get severityInfo => 'ಮಾಹಿತಿ';

  @override
  String get severityWarning => 'ಎಚ್ಚರಿಕೆ';

  @override
  String get severityCritical => 'ಗಂಭೀರ';

  @override
  String get alertsNeedLocation =>
      'ನಿಮ್ಮ ಪ್ರದೇಶದ ಎಚ್ಚರಿಕೆಗಳನ್ನು ಪಡೆಯಲು ಪ್ರೊಫೈಲ್‌ನಲ್ಲಿ ನಿಮ್ಮ ಸ್ಥಳ ಉಳಿಸಿ.';

  @override
  String get profile => 'ಪ್ರೊಫೈಲ್';

  @override
  String get language => 'ಭಾಷೆ';

  @override
  String get myLocation => 'ನನ್ನ ಜಮೀನಿನ ಸ್ಥಳ';

  @override
  String get useCurrentLocation => 'ನನ್ನ ಈಗಿನ ಸ್ಥಳ ಬಳಸಿ';

  @override
  String get locationSaved => 'ಸ್ಥಳ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get locationNotSet => 'ಹೊಂದಿಸಿಲ್ಲ';

  @override
  String get locationDenied =>
      'ಸ್ಥಳ ಅನುಮತಿ ಆಫ್ ಆಗಿದೆ. ಫೋನ್ ಸೆಟ್ಟಿಂಗ್‌ನಲ್ಲಿ ಆನ್ ಮಾಡಿ.';

  @override
  String get about =>
      'ಪಶುಸೇತು ರೈತರಿಗೆ ಜಾನುವಾರು ಆರೋಗ್ಯ ಸಮಸ್ಯೆಗಳನ್ನು ಬೇಗ ಗುರುತಿಸಲು ಮತ್ತು ಪಶುವೈದ್ಯರನ್ನು ತಲುಪಲು ಸಹಾಯ ಮಾಡುತ್ತದೆ. ಫಲಿತಾಂಶಗಳು ಪ್ರಾಥಮಿಕ; ಯಾವಾಗಲೂ ಪಶುವೈದ್ಯರ ಸಲಹೆ ಪಡೆಯಿರಿ.';

  @override
  String get errorGeneric => 'ಏನೋ ತಪ್ಪಾಗಿದೆ. ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.';

  @override
  String get serverUnreachable =>
      'ಪಶುಸೇತು ಸರ್ವರ್ ತಲುಪಲು ಆಗುತ್ತಿಲ್ಲ. ಇಂಟರ್ನೆಟ್ ಪರಿಶೀಲಿಸಿ.';

  @override
  String get retry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get loading => 'ಲೋಡ್ ಆಗುತ್ತಿದೆ…';

  @override
  String get photoCheck => 'ಫೋಟೋ ಪರಿಶೀಲನೆ';

  @override
  String get photoLooksHealthy => 'ರೋಗ ಲಕ್ಷಣ ಕಾಣಿಸಿಲ್ಲ';

  @override
  String photoSignsOf(String disease, int percent) {
    return '$disease ಲಕ್ಷಣಗಳು ($percent%)';
  }

  @override
  String get photoNotAnalysed => 'ಫೋಟೋ ಪಶುವೈದ್ಯರಿಗಾಗಿ ಉಳಿಸಲಾಗಿದೆ';

  @override
  String get issueTooDark => 'ತುಂಬಾ ಕತ್ತಲು';

  @override
  String get issueTooBright => 'ತುಂಬಾ ಪ್ರಕಾಶ';

  @override
  String get issueBlurry => 'ಮಸುಕಾಗಿದೆ';

  @override
  String get issueTooSmall => 'ತುಂಬಾ ಚಿಕ್ಕದು';

  @override
  String get issueUnreadable => 'ಫೋಟೋ ಓದಲು ಆಗಲಿಲ್ಲ';

  @override
  String get retakeHint =>
      'ಪರಿಶೀಲನೆಯಲ್ಲಿ ಬಳಸಿಲ್ಲ. ಮುಂದಿನ ಬಾರಿ ಹಗಲು ಬೆಳಕಿನಲ್ಲಿ, ಫೋನ್ ಸ್ಥಿರವಾಗಿ ಹಿಡಿದು ತೆಗೆಯಿರಿ.';

  @override
  String get whatWeHeard => 'ನಾವು ಕೇಳಿದ್ದು';

  @override
  String get fromVoice => 'ಧ್ವನಿ ಸಂದೇಶದಿಂದ';

  @override
  String vaccinatedNote(String disease, String date) {
    return '$date ರಂದು $disease ಲಸಿಕೆ ಹಾಕಲಾಗಿದೆ: ಇದರಿಂದ ಸಾಧ್ಯತೆ ಕಡಿಮೆ.';
  }

  @override
  String get recentCasesNote =>
      'ಈ ಪ್ರಾಣಿಗೆ ಕಳೆದ 30 ದಿನಗಳಲ್ಲಿ ಗಂಭೀರ ಪರಿಶೀಲನೆ ಆಗಿತ್ತು.';

  @override
  String get healthHistory => 'ಆರೋಗ್ಯ ಇತಿಹಾಸ';
}
