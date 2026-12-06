import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_kn.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('hi'),
    Locale('kn'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'PashuSetu'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Livestock health care'**
  String get tagline;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signingIn.
  ///
  /// In en, this message translates to:
  /// **'Signing in…'**
  String get signingIn;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @newFarmer.
  ///
  /// In en, this message translates to:
  /// **'New farmer? Create an account'**
  String get newFarmer;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @haveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already registered? Sign in'**
  String get haveAccount;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phone;

  /// No description provided for @village.
  ///
  /// In en, this message translates to:
  /// **'Village'**
  String get village;

  /// No description provided for @district.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get district;

  /// No description provided for @fieldRequired.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email'**
  String get invalidEmail;

  /// No description provided for @passwordTooShort.
  ///
  /// In en, this message translates to:
  /// **'At least 6 characters'**
  String get passwordTooShort;

  /// No description provided for @loginFailed.
  ///
  /// In en, this message translates to:
  /// **'Email or password is wrong'**
  String get loginFailed;

  /// No description provided for @professionalUseWeb.
  ///
  /// In en, this message translates to:
  /// **'This app is for farmers. Veterinarians, laboratory staff and officers please use the PashuSetu web dashboard.'**
  String get professionalUseWeb;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navAnimals.
  ///
  /// In en, this message translates to:
  /// **'My Animals'**
  String get navAnimals;

  /// No description provided for @navHealth.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get navHealth;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @namaste.
  ///
  /// In en, this message translates to:
  /// **'Namaste, {name}'**
  String namaste(String name);

  /// No description provided for @myHerd.
  ///
  /// In en, this message translates to:
  /// **'My herd'**
  String get myHerd;

  /// No description provided for @animalsRegistered.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No animals registered} =1{1 animal registered} other{{count} animals registered}}'**
  String animalsRegistered(int count);

  /// No description provided for @statusNoConcern.
  ///
  /// In en, this message translates to:
  /// **'No concerns'**
  String get statusNoConcern;

  /// No description provided for @statusWatch.
  ///
  /// In en, this message translates to:
  /// **'Watch'**
  String get statusWatch;

  /// No description provided for @statusWithVet.
  ///
  /// In en, this message translates to:
  /// **'With vet'**
  String get statusWithVet;

  /// No description provided for @statusIsolate.
  ///
  /// In en, this message translates to:
  /// **'Isolate'**
  String get statusIsolate;

  /// No description provided for @checkMyAnimal.
  ///
  /// In en, this message translates to:
  /// **'Check my animal'**
  String get checkMyAnimal;

  /// No description provided for @checkMyAnimalSub.
  ///
  /// In en, this message translates to:
  /// **'Photos, symptoms and voice note'**
  String get checkMyAnimalSub;

  /// No description provided for @recentChecks.
  ///
  /// In en, this message translates to:
  /// **'Recent health checks'**
  String get recentChecks;

  /// No description provided for @noChecks.
  ///
  /// In en, this message translates to:
  /// **'No health checks yet'**
  String get noChecks;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @activeAlerts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 disease alert in your area} other{{count} disease alerts in your area}}'**
  String activeAlerts(int count);

  /// No description provided for @pendingUploads.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 health check waiting to upload} other{{count} health checks waiting to upload}}'**
  String pendingUploads(int count);

  /// No description provided for @uploadNow.
  ///
  /// In en, this message translates to:
  /// **'Upload now'**
  String get uploadNow;

  /// No description provided for @savedOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet. The health check is saved on your phone and will upload when you are online.'**
  String get savedOffline;

  /// No description provided for @uploadedPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 saved health check uploaded} other{{count} saved health checks uploaded}}'**
  String uploadedPending(int count);

  /// No description provided for @riskLow.
  ///
  /// In en, this message translates to:
  /// **'Low risk'**
  String get riskLow;

  /// No description provided for @riskModerate.
  ///
  /// In en, this message translates to:
  /// **'Moderate risk'**
  String get riskModerate;

  /// No description provided for @riskHigh.
  ///
  /// In en, this message translates to:
  /// **'High risk'**
  String get riskHigh;

  /// No description provided for @riskUrgent.
  ///
  /// In en, this message translates to:
  /// **'Urgent'**
  String get riskUrgent;

  /// No description provided for @caseSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get caseSubmitted;

  /// No description provided for @caseScreened.
  ///
  /// In en, this message translates to:
  /// **'Checked'**
  String get caseScreened;

  /// No description provided for @caseVetReview.
  ///
  /// In en, this message translates to:
  /// **'With veterinarian'**
  String get caseVetReview;

  /// No description provided for @caseLabPending.
  ///
  /// In en, this message translates to:
  /// **'Lab test in progress'**
  String get caseLabPending;

  /// No description provided for @caseConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get caseConfirmed;

  /// No description provided for @caseClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get caseClosed;

  /// No description provided for @addAnimal.
  ///
  /// In en, this message translates to:
  /// **'Add animal'**
  String get addAnimal;

  /// No description provided for @editAnimal.
  ///
  /// In en, this message translates to:
  /// **'Edit animal'**
  String get editAnimal;

  /// No description provided for @tagNumber.
  ///
  /// In en, this message translates to:
  /// **'Ear tag number'**
  String get tagNumber;

  /// No description provided for @animalName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get animalName;

  /// No description provided for @species.
  ///
  /// In en, this message translates to:
  /// **'Animal type'**
  String get species;

  /// No description provided for @speciesCattle.
  ///
  /// In en, this message translates to:
  /// **'Cow / Bull'**
  String get speciesCattle;

  /// No description provided for @speciesBuffalo.
  ///
  /// In en, this message translates to:
  /// **'Buffalo'**
  String get speciesBuffalo;

  /// No description provided for @speciesGoat.
  ///
  /// In en, this message translates to:
  /// **'Goat'**
  String get speciesGoat;

  /// No description provided for @speciesSheep.
  ///
  /// In en, this message translates to:
  /// **'Sheep'**
  String get speciesSheep;

  /// No description provided for @speciesOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get speciesOther;

  /// No description provided for @breed.
  ///
  /// In en, this message translates to:
  /// **'Breed'**
  String get breed;

  /// No description provided for @sex.
  ///
  /// In en, this message translates to:
  /// **'Sex'**
  String get sex;

  /// No description provided for @female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get female;

  /// No description provided for @male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get male;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get birthDate;

  /// No description provided for @ageYears.
  ///
  /// In en, this message translates to:
  /// **'{years, plural, =0{Under 1 year} =1{1 year} other{{years} years}}'**
  String ageYears(int years);

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get saved;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @deleteAnimal.
  ///
  /// In en, this message translates to:
  /// **'Delete animal'**
  String get deleteAnimal;

  /// No description provided for @deleteAnimalConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this animal and all its health records?'**
  String get deleteAnimalConfirm;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @changePhoto.
  ///
  /// In en, this message translates to:
  /// **'Change photo'**
  String get changePhoto;

  /// No description provided for @noAnimals.
  ///
  /// In en, this message translates to:
  /// **'Add your first animal to start health checks'**
  String get noAnimals;

  /// No description provided for @tagExists.
  ///
  /// In en, this message translates to:
  /// **'An animal with this ear tag already exists'**
  String get tagExists;

  /// No description provided for @lastChecked.
  ///
  /// In en, this message translates to:
  /// **'Last check: {date}'**
  String lastChecked(String date);

  /// No description provided for @neverChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet'**
  String get neverChecked;

  /// No description provided for @healthRecord.
  ///
  /// In en, this message translates to:
  /// **'Health record'**
  String get healthRecord;

  /// No description provided for @vaccinations.
  ///
  /// In en, this message translates to:
  /// **'Vaccinations'**
  String get vaccinations;

  /// No description provided for @treatments.
  ///
  /// In en, this message translates to:
  /// **'Treatments'**
  String get treatments;

  /// No description provided for @consultations.
  ///
  /// In en, this message translates to:
  /// **'Veterinarian visits'**
  String get consultations;

  /// No description provided for @labResults.
  ///
  /// In en, this message translates to:
  /// **'Lab results'**
  String get labResults;

  /// No description provided for @healthChecks.
  ///
  /// In en, this message translates to:
  /// **'Health checks'**
  String get healthChecks;

  /// No description provided for @addVaccination.
  ///
  /// In en, this message translates to:
  /// **'Add vaccination'**
  String get addVaccination;

  /// No description provided for @vaccineName.
  ///
  /// In en, this message translates to:
  /// **'Vaccine'**
  String get vaccineName;

  /// No description provided for @givenOn.
  ///
  /// In en, this message translates to:
  /// **'Given on'**
  String get givenOn;

  /// No description provided for @nextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due'**
  String get nextDue;

  /// No description provided for @givenBy.
  ///
  /// In en, this message translates to:
  /// **'Given by'**
  String get givenBy;

  /// No description provided for @nextDueOn.
  ///
  /// In en, this message translates to:
  /// **'Next due {date}'**
  String nextDueOn(String date);

  /// No description provided for @nothingRecorded.
  ///
  /// In en, this message translates to:
  /// **'Nothing recorded yet'**
  String get nothingRecorded;

  /// No description provided for @prescribedBy.
  ///
  /// In en, this message translates to:
  /// **'Prescribed by {name}'**
  String prescribedBy(String name);

  /// No description provided for @stepOf.
  ///
  /// In en, this message translates to:
  /// **'Step {step} of {total}'**
  String stepOf(int step, int total);

  /// No description provided for @whichAnimal.
  ///
  /// In en, this message translates to:
  /// **'Which animal is unwell?'**
  String get whichAnimal;

  /// No description provided for @takePhotos.
  ///
  /// In en, this message translates to:
  /// **'Take photos'**
  String get takePhotos;

  /// No description provided for @photosHint.
  ///
  /// In en, this message translates to:
  /// **'Clear photos help the veterinarian. Photograph the parts where you see a problem.'**
  String get photosHint;

  /// No description provided for @areaMouth.
  ///
  /// In en, this message translates to:
  /// **'Mouth & muzzle'**
  String get areaMouth;

  /// No description provided for @areaSkin.
  ///
  /// In en, this message translates to:
  /// **'Skin & body'**
  String get areaSkin;

  /// No description provided for @areaEyes.
  ///
  /// In en, this message translates to:
  /// **'Eyes & head'**
  String get areaEyes;

  /// No description provided for @areaHooves.
  ///
  /// In en, this message translates to:
  /// **'Hooves & legs'**
  String get areaHooves;

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @skipPhotos.
  ///
  /// In en, this message translates to:
  /// **'Continue without photos'**
  String get skipPhotos;

  /// No description provided for @photosTaken.
  ///
  /// In en, this message translates to:
  /// **'{count} of 4 photos'**
  String photosTaken(int count);

  /// No description provided for @whatDoYouNotice.
  ///
  /// In en, this message translates to:
  /// **'What do you notice?'**
  String get whatDoYouNotice;

  /// No description provided for @dangerSigns.
  ///
  /// In en, this message translates to:
  /// **'Danger signs'**
  String get dangerSigns;

  /// No description provided for @feedingAndMilk.
  ///
  /// In en, this message translates to:
  /// **'Feeding and milk'**
  String get feedingAndMilk;

  /// No description provided for @generalSigns.
  ///
  /// In en, this message translates to:
  /// **'General signs'**
  String get generalSigns;

  /// No description provided for @sinceWhen.
  ///
  /// In en, this message translates to:
  /// **'Since when?'**
  String get sinceWhen;

  /// No description provided for @durToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get durToday;

  /// No description provided for @dur12.
  ///
  /// In en, this message translates to:
  /// **'1-2 days'**
  String get dur12;

  /// No description provided for @dur35.
  ///
  /// In en, this message translates to:
  /// **'3-5 days'**
  String get dur35;

  /// No description provided for @durMore.
  ///
  /// In en, this message translates to:
  /// **'More than 5 days'**
  String get durMore;

  /// No description provided for @notesHint.
  ///
  /// In en, this message translates to:
  /// **'Anything else to tell the vet? (optional)'**
  String get notesHint;

  /// No description provided for @voiceNote.
  ///
  /// In en, this message translates to:
  /// **'Voice note'**
  String get voiceNote;

  /// No description provided for @voiceNoteHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem in your own words'**
  String get voiceNoteHint;

  /// No description provided for @tapToRecord.
  ///
  /// In en, this message translates to:
  /// **'Tap to record'**
  String get tapToRecord;

  /// No description provided for @recording.
  ///
  /// In en, this message translates to:
  /// **'Recording… {seconds}s'**
  String recording(int seconds);

  /// No description provided for @stop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @micPermission.
  ///
  /// In en, this message translates to:
  /// **'Allow microphone access to record a voice note'**
  String get micPermission;

  /// No description provided for @getHealthCheck.
  ///
  /// In en, this message translates to:
  /// **'Get health check'**
  String get getHealthCheck;

  /// No description provided for @needSomething.
  ///
  /// In en, this message translates to:
  /// **'Add at least one symptom, photo or voice note'**
  String get needSomething;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking your animal…'**
  String get checking;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading photos and details…'**
  String get uploading;

  /// No description provided for @resultTitle.
  ///
  /// In en, this message translates to:
  /// **'Health check result'**
  String get resultTitle;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'This is a preliminary screening only, not a diagnosis. A veterinarian must examine the animal to confirm any disease.'**
  String get disclaimer;

  /// No description provided for @possibleConditions.
  ///
  /// In en, this message translates to:
  /// **'Possible conditions'**
  String get possibleConditions;

  /// No description provided for @matchPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% match'**
  String matchPercent(int percent);

  /// No description provided for @noPattern.
  ///
  /// In en, this message translates to:
  /// **'The symptoms do not match a specific disease pattern.'**
  String get noPattern;

  /// No description provided for @whatToDo.
  ///
  /// In en, this message translates to:
  /// **'What to do now'**
  String get whatToDo;

  /// No description provided for @adviceLow.
  ///
  /// In en, this message translates to:
  /// **'No serious warning signs found. Keep watching the animal and check again if it gets worse.'**
  String get adviceLow;

  /// No description provided for @adviceModerate.
  ///
  /// In en, this message translates to:
  /// **'Some warning signs found. Keep the animal separate from the herd and ask a veterinarian to review.'**
  String get adviceModerate;

  /// No description provided for @adviceHigh.
  ///
  /// In en, this message translates to:
  /// **'Serious warning signs found. Isolate the animal now, do not move or sell animals, and ask a veterinarian to review.'**
  String get adviceHigh;

  /// No description provided for @adviceUrgent.
  ///
  /// In en, this message translates to:
  /// **'Emergency signs found. Isolate the animal and call a veterinarian or the 1962 animal helpline now.'**
  String get adviceUrgent;

  /// No description provided for @confidence.
  ///
  /// In en, this message translates to:
  /// **'Confidence {percent}%'**
  String confidence(int percent);

  /// No description provided for @basedOnSymptoms.
  ///
  /// In en, this message translates to:
  /// **'Based on the symptoms you reported. Photos are sent to the veterinarian.'**
  String get basedOnSymptoms;

  /// No description provided for @nearbyCases.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 serious case reported within 5 km recently} other{{count} serious cases reported within 5 km recently}}'**
  String nearbyCases(int count);

  /// No description provided for @riskScore.
  ///
  /// In en, this message translates to:
  /// **'Risk score {score} / 100'**
  String riskScore(int score);

  /// No description provided for @askVet.
  ///
  /// In en, this message translates to:
  /// **'Ask a veterinarian to review'**
  String get askVet;

  /// No description provided for @sentToVet.
  ///
  /// In en, this message translates to:
  /// **'Sent to veterinarian'**
  String get sentToVet;

  /// No description provided for @assignedTo.
  ///
  /// In en, this message translates to:
  /// **'Assigned to {name}'**
  String assignedTo(String name);

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @callHelpline.
  ///
  /// In en, this message translates to:
  /// **'Call 1962'**
  String get callHelpline;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @stepChecked.
  ///
  /// In en, this message translates to:
  /// **'Health check'**
  String get stepChecked;

  /// No description provided for @stepVet.
  ///
  /// In en, this message translates to:
  /// **'Vet review'**
  String get stepVet;

  /// No description provided for @stepLab.
  ///
  /// In en, this message translates to:
  /// **'Lab test'**
  String get stepLab;

  /// No description provided for @stepResult.
  ///
  /// In en, this message translates to:
  /// **'Result'**
  String get stepResult;

  /// No description provided for @vetNotes.
  ///
  /// In en, this message translates to:
  /// **'Veterinarian notes'**
  String get vetNotes;

  /// No description provided for @diagnosis.
  ///
  /// In en, this message translates to:
  /// **'Diagnosis'**
  String get diagnosis;

  /// No description provided for @advice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get advice;

  /// No description provided for @labTest.
  ///
  /// In en, this message translates to:
  /// **'Lab test'**
  String get labTest;

  /// No description provided for @labRequested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get labRequested;

  /// No description provided for @labSampleCollected.
  ///
  /// In en, this message translates to:
  /// **'Sample collected'**
  String get labSampleCollected;

  /// No description provided for @labReceived.
  ///
  /// In en, this message translates to:
  /// **'Received at lab'**
  String get labReceived;

  /// No description provided for @labTesting.
  ///
  /// In en, this message translates to:
  /// **'Testing'**
  String get labTesting;

  /// No description provided for @labCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get labCompleted;

  /// No description provided for @labRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get labRejected;

  /// No description provided for @outcomePositive.
  ///
  /// In en, this message translates to:
  /// **'Positive'**
  String get outcomePositive;

  /// No description provided for @outcomeNegative.
  ///
  /// In en, this message translates to:
  /// **'Negative'**
  String get outcomeNegative;

  /// No description provided for @outcomeInconclusive.
  ///
  /// In en, this message translates to:
  /// **'Inconclusive'**
  String get outcomeInconclusive;

  /// No description provided for @confirmedDisease.
  ///
  /// In en, this message translates to:
  /// **'Confirmed: {disease}'**
  String confirmedDisease(String disease);

  /// No description provided for @photos.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get photos;

  /// No description provided for @symptoms.
  ///
  /// In en, this message translates to:
  /// **'Symptoms'**
  String get symptoms;

  /// No description provided for @yourVoiceNote.
  ///
  /// In en, this message translates to:
  /// **'Your voice note'**
  String get yourVoiceNote;

  /// No description provided for @diseaseAlerts.
  ///
  /// In en, this message translates to:
  /// **'Disease alerts'**
  String get diseaseAlerts;

  /// No description provided for @noAlerts.
  ///
  /// In en, this message translates to:
  /// **'No disease alerts in your area'**
  String get noAlerts;

  /// No description provided for @alertArea.
  ///
  /// In en, this message translates to:
  /// **'Area: {km} km around'**
  String alertArea(String km);

  /// No description provided for @issuedBy.
  ///
  /// In en, this message translates to:
  /// **'Issued by {name}'**
  String issuedBy(String name);

  /// No description provided for @severityInfo.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get severityInfo;

  /// No description provided for @severityWarning.
  ///
  /// In en, this message translates to:
  /// **'Warning'**
  String get severityWarning;

  /// No description provided for @severityCritical.
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get severityCritical;

  /// No description provided for @alertsNeedLocation.
  ///
  /// In en, this message translates to:
  /// **'Save your location in Profile to receive alerts for your area.'**
  String get alertsNeedLocation;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My farm location'**
  String get myLocation;

  /// No description provided for @useCurrentLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my current location'**
  String get useCurrentLocation;

  /// No description provided for @locationSaved.
  ///
  /// In en, this message translates to:
  /// **'Location saved'**
  String get locationSaved;

  /// No description provided for @locationNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get locationNotSet;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission is off. Turn it on in phone settings.'**
  String get locationDenied;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'PashuSetu helps farmers find animal health problems early and reach a veterinarian. Results are preliminary; always consult a veterinarian.'**
  String get about;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @serverUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach the PashuSetu server. Check your internet.'**
  String get serverUnreachable;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get loading;

  /// No description provided for @photoCheck.
  ///
  /// In en, this message translates to:
  /// **'Photo check'**
  String get photoCheck;

  /// No description provided for @photoLooksHealthy.
  ///
  /// In en, this message translates to:
  /// **'No disease signs seen'**
  String get photoLooksHealthy;

  /// No description provided for @photoSignsOf.
  ///
  /// In en, this message translates to:
  /// **'Signs of {disease} ({percent}%)'**
  String photoSignsOf(String disease, int percent);

  /// No description provided for @photoNotAnalysed.
  ///
  /// In en, this message translates to:
  /// **'Photo saved for the vet'**
  String get photoNotAnalysed;

  /// No description provided for @issueTooDark.
  ///
  /// In en, this message translates to:
  /// **'Too dark'**
  String get issueTooDark;

  /// No description provided for @issueTooBright.
  ///
  /// In en, this message translates to:
  /// **'Too bright'**
  String get issueTooBright;

  /// No description provided for @issueBlurry.
  ///
  /// In en, this message translates to:
  /// **'Blurry'**
  String get issueBlurry;

  /// No description provided for @issueTooSmall.
  ///
  /// In en, this message translates to:
  /// **'Too small'**
  String get issueTooSmall;

  /// No description provided for @issueUnreadable.
  ///
  /// In en, this message translates to:
  /// **'Could not read the photo'**
  String get issueUnreadable;

  /// No description provided for @retakeHint.
  ///
  /// In en, this message translates to:
  /// **'Not used in the check. Next time take it in daylight and hold the phone steady.'**
  String get retakeHint;

  /// No description provided for @whatWeHeard.
  ///
  /// In en, this message translates to:
  /// **'What we heard'**
  String get whatWeHeard;

  /// No description provided for @fromVoice.
  ///
  /// In en, this message translates to:
  /// **'from voice note'**
  String get fromVoice;

  /// No description provided for @vaccinatedNote.
  ///
  /// In en, this message translates to:
  /// **'Vaccinated against {disease} on {date}: this lowers the chance.'**
  String vaccinatedNote(String disease, String date);

  /// No description provided for @recentCasesNote.
  ///
  /// In en, this message translates to:
  /// **'This animal had a serious check in the last 30 days.'**
  String get recentCasesNote;

  /// No description provided for @healthHistory.
  ///
  /// In en, this message translates to:
  /// **'Health history'**
  String get healthHistory;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'hi', 'kn'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'hi':
      return AppLocalizationsHi();
    case 'kn':
      return AppLocalizationsKn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
