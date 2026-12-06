// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'पशुसेतु';

  @override
  String get tagline => 'पशु स्वास्थ्य देखभाल';

  @override
  String get signIn => 'लॉग इन';

  @override
  String get signingIn => 'लॉग इन हो रहा है…';

  @override
  String get email => 'ईमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get newFarmer => 'नए किसान? खाता बनाएं';

  @override
  String get createAccount => 'खाता बनाएं';

  @override
  String get haveAccount => 'पहले से पंजीकृत? लॉग इन करें';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get phone => 'फ़ोन नंबर';

  @override
  String get village => 'गांव';

  @override
  String get district => 'ज़िला';

  @override
  String get fieldRequired => 'आवश्यक';

  @override
  String get invalidEmail => 'सही ईमेल डालें';

  @override
  String get passwordTooShort => 'कम से कम 6 अक्षर';

  @override
  String get loginFailed => 'ईमेल या पासवर्ड गलत है';

  @override
  String get professionalUseWeb =>
      'यह ऐप किसानों के लिए है। पशु चिकित्सक, प्रयोगशाला कर्मचारी और अधिकारी पशुसेतु वेब डैशबोर्ड का उपयोग करें।';

  @override
  String get signOut => 'लॉग आउट';

  @override
  String get navHome => 'होम';

  @override
  String get navAnimals => 'मेरे पशु';

  @override
  String get navHealth => 'स्वास्थ्य';

  @override
  String get navAlerts => 'चेतावनी';

  @override
  String get navProfile => 'प्रोफ़ाइल';

  @override
  String namaste(String name) {
    return 'नमस्ते, $name';
  }

  @override
  String get myHerd => 'मेरा झुंड';

  @override
  String animalsRegistered(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पशु पंजीकृत',
      one: '1 पशु पंजीकृत',
      zero: 'कोई पशु पंजीकृत नहीं',
    );
    return '$_temp0';
  }

  @override
  String get statusNoConcern => 'कोई चिंता नहीं';

  @override
  String get statusWatch => 'निगरानी';

  @override
  String get statusWithVet => 'डॉक्टर के पास';

  @override
  String get statusIsolate => 'अलग रखें';

  @override
  String get checkMyAnimal => 'मेरे पशु की जांच करें';

  @override
  String get checkMyAnimalSub => 'फ़ोटो, लक्षण और आवाज़ संदेश';

  @override
  String get recentChecks => 'हाल की स्वास्थ्य जांच';

  @override
  String get noChecks => 'अभी तक कोई स्वास्थ्य जांच नहीं';

  @override
  String get seeAll => 'सभी देखें';

  @override
  String activeAlerts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'आपके क्षेत्र में $count रोग चेतावनियां',
      one: 'आपके क्षेत्र में 1 रोग चेतावनी',
    );
    return '$_temp0';
  }

  @override
  String pendingUploads(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count स्वास्थ्य जांच अपलोड होना बाकी',
      one: '1 स्वास्थ्य जांच अपलोड होना बाकी',
    );
    return '$_temp0';
  }

  @override
  String get uploadNow => 'अभी अपलोड करें';

  @override
  String get savedOffline =>
      'इंटरनेट नहीं है। स्वास्थ्य जांच आपके फ़ोन में सहेजी गई है और इंटरनेट आने पर अपलोड होगी।';

  @override
  String uploadedPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'सहेजी गई $count स्वास्थ्य जांच अपलोड हुईं',
      one: 'सहेजी गई 1 स्वास्थ्य जांच अपलोड हुई',
    );
    return '$_temp0';
  }

  @override
  String get riskLow => 'कम जोखिम';

  @override
  String get riskModerate => 'मध्यम जोखिम';

  @override
  String get riskHigh => 'उच्च जोखिम';

  @override
  String get riskUrgent => 'अति आवश्यक';

  @override
  String get caseSubmitted => 'भेजा गया';

  @override
  String get caseScreened => 'जांचा गया';

  @override
  String get caseVetReview => 'पशु चिकित्सक के पास';

  @override
  String get caseLabPending => 'लैब जांच जारी';

  @override
  String get caseConfirmed => 'पुष्टि हुई';

  @override
  String get caseClosed => 'बंद';

  @override
  String get addAnimal => 'पशु जोड़ें';

  @override
  String get editAnimal => 'पशु की जानकारी बदलें';

  @override
  String get tagNumber => 'कान टैग नंबर';

  @override
  String get animalName => 'नाम';

  @override
  String get species => 'पशु का प्रकार';

  @override
  String get speciesCattle => 'गाय / बैल';

  @override
  String get speciesBuffalo => 'भैंस';

  @override
  String get speciesGoat => 'बकरी';

  @override
  String get speciesSheep => 'भेड़';

  @override
  String get speciesOther => 'अन्य';

  @override
  String get breed => 'नस्ल';

  @override
  String get sex => 'लिंग';

  @override
  String get female => 'मादा';

  @override
  String get male => 'नर';

  @override
  String get birthDate => 'जन्म तिथि';

  @override
  String ageYears(int years) {
    String _temp0 = intl.Intl.pluralLogic(
      years,
      locale: localeName,
      other: '$years साल',
      one: '1 साल',
      zero: '1 साल से कम',
    );
    return '$_temp0';
  }

  @override
  String get notes => 'टिप्पणी';

  @override
  String get save => 'सहेजें';

  @override
  String get saving => 'सहेजा जा रहा है…';

  @override
  String get saved => 'सहेजा गया';

  @override
  String get delete => 'हटाएं';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get deleteAnimal => 'पशु हटाएं';

  @override
  String get deleteAnimalConfirm =>
      'इस पशु और इसके सभी स्वास्थ्य रिकॉर्ड हटाएं?';

  @override
  String get addPhoto => 'फ़ोटो जोड़ें';

  @override
  String get changePhoto => 'फ़ोटो बदलें';

  @override
  String get noAnimals =>
      'स्वास्थ्य जांच शुरू करने के लिए अपना पहला पशु जोड़ें';

  @override
  String get tagExists => 'इस कान टैग वाला पशु पहले से मौजूद है';

  @override
  String lastChecked(String date) {
    return 'पिछली जांच: $date';
  }

  @override
  String get neverChecked => 'अभी तक जांच नहीं हुई';

  @override
  String get healthRecord => 'स्वास्थ्य रिकॉर्ड';

  @override
  String get vaccinations => 'टीकाकरण';

  @override
  String get treatments => 'इलाज';

  @override
  String get consultations => 'पशु चिकित्सक परामर्श';

  @override
  String get labResults => 'लैब परिणाम';

  @override
  String get healthChecks => 'स्वास्थ्य जांच';

  @override
  String get addVaccination => 'टीका जोड़ें';

  @override
  String get vaccineName => 'टीका';

  @override
  String get givenOn => 'दिया गया';

  @override
  String get nextDue => 'अगली तारीख';

  @override
  String get givenBy => 'किसने दिया';

  @override
  String nextDueOn(String date) {
    return 'अगला टीका $date';
  }

  @override
  String get nothingRecorded => 'अभी कुछ दर्ज नहीं';

  @override
  String prescribedBy(String name) {
    return '$name द्वारा लिखा गया';
  }

  @override
  String stepOf(int step, int total) {
    return 'चरण $step / $total';
  }

  @override
  String get whichAnimal => 'कौन सा पशु बीमार है?';

  @override
  String get takePhotos => 'फ़ोटो लें';

  @override
  String get photosHint =>
      'साफ़ फ़ोटो पशु चिकित्सक की मदद करती हैं। जहां समस्या दिखे उस हिस्से की फ़ोटो लें।';

  @override
  String get areaMouth => 'मुंह और थूथन';

  @override
  String get areaSkin => 'त्वचा और शरीर';

  @override
  String get areaEyes => 'आंखें और सिर';

  @override
  String get areaHooves => 'खुर और पैर';

  @override
  String get camera => 'कैमरा';

  @override
  String get gallery => 'गैलरी';

  @override
  String get remove => 'हटाएं';

  @override
  String get next => 'आगे';

  @override
  String get skipPhotos => 'बिना फ़ोटो आगे बढ़ें';

  @override
  String photosTaken(int count) {
    return '4 में से $count फ़ोटो';
  }

  @override
  String get whatDoYouNotice => 'आपने क्या देखा?';

  @override
  String get dangerSigns => 'खतरे के लक्षण';

  @override
  String get feedingAndMilk => 'चारा और दूध';

  @override
  String get generalSigns => 'सामान्य लक्षण';

  @override
  String get sinceWhen => 'कब से?';

  @override
  String get durToday => 'आज';

  @override
  String get dur12 => '1-2 दिन';

  @override
  String get dur35 => '3-5 दिन';

  @override
  String get durMore => '5 दिन से ज़्यादा';

  @override
  String get notesHint => 'पशु चिकित्सक को और कुछ बताना है? (वैकल्पिक)';

  @override
  String get voiceNote => 'आवाज़ संदेश';

  @override
  String get voiceNoteHint => 'समस्या अपने शब्दों में बताएं';

  @override
  String get tapToRecord => 'रिकॉर्ड करने के लिए दबाएं';

  @override
  String recording(int seconds) {
    return 'रिकॉर्ड हो रहा है… $seconds से';
  }

  @override
  String get stop => 'रोकें';

  @override
  String get play => 'सुनें';

  @override
  String get micPermission => 'आवाज़ संदेश के लिए माइक्रोफ़ोन की अनुमति दें';

  @override
  String get getHealthCheck => 'स्वास्थ्य जांच करें';

  @override
  String get needSomething => 'कम से कम एक लक्षण, फ़ोटो या आवाज़ संदेश जोड़ें';

  @override
  String get checking => 'आपके पशु की जांच हो रही है…';

  @override
  String get uploading => 'फ़ोटो और जानकारी अपलोड हो रही है…';

  @override
  String get resultTitle => 'स्वास्थ्य जांच परिणाम';

  @override
  String get disclaimer =>
      'यह केवल प्रारंभिक जांच है, निदान नहीं। किसी भी रोग की पुष्टि के लिए पशु चिकित्सक को पशु की जांच करनी चाहिए।';

  @override
  String get possibleConditions => 'संभावित रोग';

  @override
  String matchPercent(int percent) {
    return '$percent% मेल';
  }

  @override
  String get noPattern => 'लक्षण किसी विशेष रोग से मेल नहीं खाते।';

  @override
  String get whatToDo => 'अब क्या करें';

  @override
  String get adviceLow =>
      'कोई गंभीर लक्षण नहीं मिला। पशु पर नज़र रखें और हालत बिगड़े तो फिर जांच करें।';

  @override
  String get adviceModerate =>
      'कुछ चेतावनी लक्षण मिले। पशु को झुंड से अलग रखें और पशु चिकित्सक से जांच करवाएं।';

  @override
  String get adviceHigh =>
      'गंभीर लक्षण मिले। पशु को अभी अलग करें, पशुओं को न ले जाएं न बेचें, और पशु चिकित्सक से जांच करवाएं।';

  @override
  String get adviceUrgent =>
      'आपातकालीन लक्षण मिले। पशु को अलग करें और अभी पशु चिकित्सक या 1962 हेल्पलाइन पर कॉल करें।';

  @override
  String confidence(int percent) {
    return 'विश्वास $percent%';
  }

  @override
  String get basedOnSymptoms =>
      'आपके बताए लक्षणों के आधार पर। फ़ोटो पशु चिकित्सक को भेजी जाती हैं।';

  @override
  String nearbyCases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'हाल में 5 किमी के अंदर $count गंभीर मामले दर्ज हुए',
      one: 'हाल में 5 किमी के अंदर 1 गंभीर मामला दर्ज हुआ',
    );
    return '$_temp0';
  }

  @override
  String riskScore(int score) {
    return 'जोखिम अंक $score / 100';
  }

  @override
  String get askVet => 'पशु चिकित्सक से जांच करवाएं';

  @override
  String get sentToVet => 'पशु चिकित्सक को भेजा गया';

  @override
  String assignedTo(String name) {
    return '$name को सौंपा गया';
  }

  @override
  String get listen => 'सुनें';

  @override
  String get callHelpline => '1962 पर कॉल करें';

  @override
  String get done => 'हो गया';

  @override
  String get progress => 'प्रगति';

  @override
  String get stepChecked => 'स्वास्थ्य जांच';

  @override
  String get stepVet => 'डॉक्टर की जांच';

  @override
  String get stepLab => 'लैब जांच';

  @override
  String get stepResult => 'परिणाम';

  @override
  String get vetNotes => 'पशु चिकित्सक की टिप्पणी';

  @override
  String get diagnosis => 'निदान';

  @override
  String get advice => 'सलाह';

  @override
  String get labTest => 'लैब जांच';

  @override
  String get labRequested => 'अनुरोध किया गया';

  @override
  String get labSampleCollected => 'नमूना लिया गया';

  @override
  String get labReceived => 'लैब में पहुंचा';

  @override
  String get labTesting => 'जांच जारी';

  @override
  String get labCompleted => 'पूर्ण';

  @override
  String get labRejected => 'अस्वीकृत';

  @override
  String get outcomePositive => 'पॉज़िटिव';

  @override
  String get outcomeNegative => 'नेगेटिव';

  @override
  String get outcomeInconclusive => 'अस्पष्ट';

  @override
  String confirmedDisease(String disease) {
    return 'पुष्टि: $disease';
  }

  @override
  String get photos => 'फ़ोटो';

  @override
  String get symptoms => 'लक्षण';

  @override
  String get yourVoiceNote => 'आपका आवाज़ संदेश';

  @override
  String get diseaseAlerts => 'रोग चेतावनियां';

  @override
  String get noAlerts => 'आपके क्षेत्र में कोई रोग चेतावनी नहीं';

  @override
  String alertArea(String km) {
    return 'क्षेत्र: आसपास $km किमी';
  }

  @override
  String issuedBy(String name) {
    return '$name द्वारा जारी';
  }

  @override
  String get severityInfo => 'जानकारी';

  @override
  String get severityWarning => 'चेतावनी';

  @override
  String get severityCritical => 'गंभीर';

  @override
  String get alertsNeedLocation =>
      'अपने क्षेत्र की चेतावनियां पाने के लिए प्रोफ़ाइल में अपना स्थान सहेजें।';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get language => 'भाषा';

  @override
  String get myLocation => 'मेरे खेत का स्थान';

  @override
  String get useCurrentLocation => 'मेरा वर्तमान स्थान उपयोग करें';

  @override
  String get locationSaved => 'स्थान सहेजा गया';

  @override
  String get locationNotSet => 'सेट नहीं';

  @override
  String get locationDenied =>
      'स्थान की अनुमति बंद है। फ़ोन सेटिंग में चालू करें।';

  @override
  String get about =>
      'पशुसेतु किसानों को पशु स्वास्थ्य समस्याएं जल्दी पहचानने और पशु चिकित्सक तक पहुंचने में मदद करता है। परिणाम प्रारंभिक हैं; हमेशा पशु चिकित्सक से सलाह लें।';

  @override
  String get errorGeneric => 'कुछ गलत हुआ। फिर से कोशिश करें।';

  @override
  String get serverUnreachable =>
      'पशुसेतु सर्वर से संपर्क नहीं हो पा रहा। इंटरनेट जांचें।';

  @override
  String get retry => 'फिर कोशिश करें';

  @override
  String get loading => 'लोड हो रहा है…';

  @override
  String get photoCheck => 'फोटो जांच';

  @override
  String get photoLooksHealthy => 'रोग के लक्षण नहीं दिखे';

  @override
  String photoSignsOf(String disease, int percent) {
    return '$disease के लक्षण ($percent%)';
  }

  @override
  String get photoNotAnalysed => 'फोटो पशु चिकित्सक के लिए सहेजी गई';

  @override
  String get issueTooDark => 'बहुत अंधेरा';

  @override
  String get issueTooBright => 'बहुत ज़्यादा रोशनी';

  @override
  String get issueBlurry => 'धुंधली';

  @override
  String get issueTooSmall => 'बहुत छोटी';

  @override
  String get issueUnreadable => 'फोटो पढ़ी नहीं जा सकी';

  @override
  String get retakeHint =>
      'जांच में इस्तेमाल नहीं हुई। अगली बार दिन की रोशनी में फोन स्थिर रखकर फोटो लें।';

  @override
  String get whatWeHeard => 'हमने क्या सुना';

  @override
  String get fromVoice => 'आवाज़ संदेश से';

  @override
  String vaccinatedNote(String disease, String date) {
    return '$date को $disease का टीका लगा: इससे संभावना कम होती है।';
  }

  @override
  String get recentCasesNote =>
      'इस पशु की पिछले 30 दिनों में गंभीर जांच हुई थी।';

  @override
  String get healthHistory => 'स्वास्थ्य इतिहास';
}
