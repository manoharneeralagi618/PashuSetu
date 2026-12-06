// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PashuSetu';

  @override
  String get tagline => 'Livestock health care';

  @override
  String get signIn => 'Sign in';

  @override
  String get signingIn => 'Signing in…';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get newFarmer => 'New farmer? Create an account';

  @override
  String get createAccount => 'Create account';

  @override
  String get haveAccount => 'Already registered? Sign in';

  @override
  String get fullName => 'Full name';

  @override
  String get phone => 'Phone number';

  @override
  String get village => 'Village';

  @override
  String get district => 'District';

  @override
  String get fieldRequired => 'Required';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get passwordTooShort => 'At least 6 characters';

  @override
  String get loginFailed => 'Email or password is wrong';

  @override
  String get professionalUseWeb =>
      'This app is for farmers. Veterinarians, laboratory staff and officers please use the PashuSetu web dashboard.';

  @override
  String get signOut => 'Sign out';

  @override
  String get navHome => 'Home';

  @override
  String get navAnimals => 'My Animals';

  @override
  String get navHealth => 'Health';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navProfile => 'Profile';

  @override
  String namaste(String name) {
    return 'Namaste, $name';
  }

  @override
  String get myHerd => 'My herd';

  @override
  String animalsRegistered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count animals registered',
      one: '1 animal registered',
      zero: 'No animals registered',
    );
    return '$_temp0';
  }

  @override
  String get statusNoConcern => 'No concerns';

  @override
  String get statusWatch => 'Watch';

  @override
  String get statusWithVet => 'With vet';

  @override
  String get statusIsolate => 'Isolate';

  @override
  String get checkMyAnimal => 'Check my animal';

  @override
  String get checkMyAnimalSub => 'Photos, symptoms and voice note';

  @override
  String get recentChecks => 'Recent health checks';

  @override
  String get noChecks => 'No health checks yet';

  @override
  String get seeAll => 'See all';

  @override
  String activeAlerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count disease alerts in your area',
      one: '1 disease alert in your area',
    );
    return '$_temp0';
  }

  @override
  String pendingUploads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count health checks waiting to upload',
      one: '1 health check waiting to upload',
    );
    return '$_temp0';
  }

  @override
  String get uploadNow => 'Upload now';

  @override
  String get savedOffline =>
      'No internet. The health check is saved on your phone and will upload when you are online.';

  @override
  String uploadedPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count saved health checks uploaded',
      one: '1 saved health check uploaded',
    );
    return '$_temp0';
  }

  @override
  String get riskLow => 'Low risk';

  @override
  String get riskModerate => 'Moderate risk';

  @override
  String get riskHigh => 'High risk';

  @override
  String get riskUrgent => 'Urgent';

  @override
  String get caseSubmitted => 'Submitted';

  @override
  String get caseScreened => 'Checked';

  @override
  String get caseVetReview => 'With veterinarian';

  @override
  String get caseLabPending => 'Lab test in progress';

  @override
  String get caseConfirmed => 'Confirmed';

  @override
  String get caseClosed => 'Closed';

  @override
  String get addAnimal => 'Add animal';

  @override
  String get editAnimal => 'Edit animal';

  @override
  String get tagNumber => 'Ear tag number';

  @override
  String get animalName => 'Name';

  @override
  String get species => 'Animal type';

  @override
  String get speciesCattle => 'Cow / Bull';

  @override
  String get speciesBuffalo => 'Buffalo';

  @override
  String get speciesGoat => 'Goat';

  @override
  String get speciesSheep => 'Sheep';

  @override
  String get speciesOther => 'Other';

  @override
  String get breed => 'Breed';

  @override
  String get sex => 'Sex';

  @override
  String get female => 'Female';

  @override
  String get male => 'Male';

  @override
  String get birthDate => 'Date of birth';

  @override
  String ageYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years years',
      one: '1 year',
      zero: 'Under 1 year',
    );
    return '$_temp0';
  }

  @override
  String get notes => 'Notes';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving…';

  @override
  String get saved => 'Saved';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get deleteAnimal => 'Delete animal';

  @override
  String get deleteAnimalConfirm =>
      'Delete this animal and all its health records?';

  @override
  String get addPhoto => 'Add photo';

  @override
  String get changePhoto => 'Change photo';

  @override
  String get noAnimals => 'Add your first animal to start health checks';

  @override
  String get tagExists => 'An animal with this ear tag already exists';

  @override
  String lastChecked(String date) {
    return 'Last check: $date';
  }

  @override
  String get neverChecked => 'Not checked yet';

  @override
  String get healthRecord => 'Health record';

  @override
  String get vaccinations => 'Vaccinations';

  @override
  String get treatments => 'Treatments';

  @override
  String get consultations => 'Veterinarian visits';

  @override
  String get labResults => 'Lab results';

  @override
  String get healthChecks => 'Health checks';

  @override
  String get addVaccination => 'Add vaccination';

  @override
  String get vaccineName => 'Vaccine';

  @override
  String get givenOn => 'Given on';

  @override
  String get nextDue => 'Next due';

  @override
  String get givenBy => 'Given by';

  @override
  String nextDueOn(String date) {
    return 'Next due $date';
  }

  @override
  String get nothingRecorded => 'Nothing recorded yet';

  @override
  String prescribedBy(String name) {
    return 'Prescribed by $name';
  }

  @override
  String stepOf(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get whichAnimal => 'Which animal is unwell?';

  @override
  String get takePhotos => 'Take photos';

  @override
  String get photosHint =>
      'Clear photos help the veterinarian. Photograph the parts where you see a problem.';

  @override
  String get areaMouth => 'Mouth & muzzle';

  @override
  String get areaSkin => 'Skin & body';

  @override
  String get areaEyes => 'Eyes & head';

  @override
  String get areaHooves => 'Hooves & legs';

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get remove => 'Remove';

  @override
  String get next => 'Next';

  @override
  String get skipPhotos => 'Continue without photos';

  @override
  String photosTaken(int count) {
    return '$count of 4 photos';
  }

  @override
  String get whatDoYouNotice => 'What do you notice?';

  @override
  String get dangerSigns => 'Danger signs';

  @override
  String get feedingAndMilk => 'Feeding and milk';

  @override
  String get generalSigns => 'General signs';

  @override
  String get sinceWhen => 'Since when?';

  @override
  String get durToday => 'Today';

  @override
  String get dur12 => '1-2 days';

  @override
  String get dur35 => '3-5 days';

  @override
  String get durMore => 'More than 5 days';

  @override
  String get notesHint => 'Anything else to tell the vet? (optional)';

  @override
  String get voiceNote => 'Voice note';

  @override
  String get voiceNoteHint => 'Describe the problem in your own words';

  @override
  String get tapToRecord => 'Tap to record';

  @override
  String recording(int seconds) {
    return 'Recording… ${seconds}s';
  }

  @override
  String get stop => 'Stop';

  @override
  String get play => 'Play';

  @override
  String get micPermission => 'Allow microphone access to record a voice note';

  @override
  String get getHealthCheck => 'Get health check';

  @override
  String get needSomething => 'Add at least one symptom, photo or voice note';

  @override
  String get checking => 'Checking your animal…';

  @override
  String get uploading => 'Uploading photos and details…';

  @override
  String get resultTitle => 'Health check result';

  @override
  String get disclaimer =>
      'This is a preliminary screening only, not a diagnosis. A veterinarian must examine the animal to confirm any disease.';

  @override
  String get possibleConditions => 'Possible conditions';

  @override
  String matchPercent(int percent) {
    return '$percent% match';
  }

  @override
  String get noPattern =>
      'The symptoms do not match a specific disease pattern.';

  @override
  String get whatToDo => 'What to do now';

  @override
  String get adviceLow =>
      'No serious warning signs found. Keep watching the animal and check again if it gets worse.';

  @override
  String get adviceModerate =>
      'Some warning signs found. Keep the animal separate from the herd and ask a veterinarian to review.';

  @override
  String get adviceHigh =>
      'Serious warning signs found. Isolate the animal now, do not move or sell animals, and ask a veterinarian to review.';

  @override
  String get adviceUrgent =>
      'Emergency signs found. Isolate the animal and call a veterinarian or the 1962 animal helpline now.';

  @override
  String confidence(int percent) {
    return 'Confidence $percent%';
  }

  @override
  String get basedOnSymptoms =>
      'Based on the symptoms you reported. Photos are sent to the veterinarian.';

  @override
  String nearbyCases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count serious cases reported within 5 km recently',
      one: '1 serious case reported within 5 km recently',
    );
    return '$_temp0';
  }

  @override
  String riskScore(int score) {
    return 'Risk score $score / 100';
  }

  @override
  String get askVet => 'Ask a veterinarian to review';

  @override
  String get sentToVet => 'Sent to veterinarian';

  @override
  String assignedTo(String name) {
    return 'Assigned to $name';
  }

  @override
  String get listen => 'Listen';

  @override
  String get callHelpline => 'Call 1962';

  @override
  String get done => 'Done';

  @override
  String get progress => 'Progress';

  @override
  String get stepChecked => 'Health check';

  @override
  String get stepVet => 'Vet review';

  @override
  String get stepLab => 'Lab test';

  @override
  String get stepResult => 'Result';

  @override
  String get vetNotes => 'Veterinarian notes';

  @override
  String get diagnosis => 'Diagnosis';

  @override
  String get advice => 'Advice';

  @override
  String get labTest => 'Lab test';

  @override
  String get labRequested => 'Requested';

  @override
  String get labSampleCollected => 'Sample collected';

  @override
  String get labReceived => 'Received at lab';

  @override
  String get labTesting => 'Testing';

  @override
  String get labCompleted => 'Completed';

  @override
  String get labRejected => 'Rejected';

  @override
  String get outcomePositive => 'Positive';

  @override
  String get outcomeNegative => 'Negative';

  @override
  String get outcomeInconclusive => 'Inconclusive';

  @override
  String confirmedDisease(String disease) {
    return 'Confirmed: $disease';
  }

  @override
  String get photos => 'Photos';

  @override
  String get symptoms => 'Symptoms';

  @override
  String get yourVoiceNote => 'Your voice note';

  @override
  String get diseaseAlerts => 'Disease alerts';

  @override
  String get noAlerts => 'No disease alerts in your area';

  @override
  String alertArea(String km) {
    return 'Area: $km km around';
  }

  @override
  String issuedBy(String name) {
    return 'Issued by $name';
  }

  @override
  String get severityInfo => 'Information';

  @override
  String get severityWarning => 'Warning';

  @override
  String get severityCritical => 'Critical';

  @override
  String get alertsNeedLocation =>
      'Save your location in Profile to receive alerts for your area.';

  @override
  String get profile => 'Profile';

  @override
  String get language => 'Language';

  @override
  String get myLocation => 'My farm location';

  @override
  String get useCurrentLocation => 'Use my current location';

  @override
  String get locationSaved => 'Location saved';

  @override
  String get locationNotSet => 'Not set';

  @override
  String get locationDenied =>
      'Location permission is off. Turn it on in phone settings.';

  @override
  String get about =>
      'PashuSetu helps farmers find animal health problems early and reach a veterinarian. Results are preliminary; always consult a veterinarian.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get serverUnreachable =>
      'Cannot reach the PashuSetu server. Check your internet.';

  @override
  String get retry => 'Retry';

  @override
  String get loading => 'Loading…';

  @override
  String get photoCheck => 'Photo check';

  @override
  String get photoLooksHealthy => 'No disease signs seen';

  @override
  String photoSignsOf(String disease, int percent) {
    return 'Signs of $disease ($percent%)';
  }

  @override
  String get photoNotAnalysed => 'Photo saved for the vet';

  @override
  String get issueTooDark => 'Too dark';

  @override
  String get issueTooBright => 'Too bright';

  @override
  String get issueBlurry => 'Blurry';

  @override
  String get issueTooSmall => 'Too small';

  @override
  String get issueUnreadable => 'Could not read the photo';

  @override
  String get retakeHint =>
      'Not used in the check. Next time take it in daylight and hold the phone steady.';

  @override
  String get whatWeHeard => 'What we heard';

  @override
  String get fromVoice => 'from voice note';

  @override
  String vaccinatedNote(String disease, String date) {
    return 'Vaccinated against $disease on $date: this lowers the chance.';
  }

  @override
  String get recentCasesNote =>
      'This animal had a serious check in the last 30 days.';

  @override
  String get healthHistory => 'Health history';
}
