import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import 'theme/app_colors.dart';

extension L10nX on BuildContext {
  AppLocalizations get t => AppLocalizations.of(this);
  String get lang => Localizations.localeOf(this).languageCode;
}

class RiskStyle {
  final Color fill;
  final Color border;
  final Color content;
  final IconData icon;

  const RiskStyle(this.fill, this.border, this.content, this.icon);
}

RiskStyle riskStyle(String? level) {
  switch (level) {
    case 'urgent':
      return const RiskStyle(AppColors.errorContainer, AppColors.error, AppColors.onErrorContainer, Icons.emergency);
    case 'high':
      return const RiskStyle(AppColors.urgentFill, AppColors.urgentBorder, AppColors.urgentContent, Icons.warning_rounded);
    case 'moderate':
      return const RiskStyle(AppColors.monitorFill, AppColors.monitorBorder, AppColors.monitorContent, Icons.visibility);
    default:
      return const RiskStyle(AppColors.healthyFill, AppColors.healthyBorder, AppColors.healthyContent, Icons.check_circle);
  }
}

String riskLabel(AppLocalizations t, String? level) {
  switch (level) {
    case 'urgent':
      return t.riskUrgent;
    case 'high':
      return t.riskHigh;
    case 'moderate':
      return t.riskModerate;
    default:
      return t.riskLow;
  }
}

String adviceFor(AppLocalizations t, String? level) {
  switch (level) {
    case 'urgent':
      return t.adviceUrgent;
    case 'high':
      return t.adviceHigh;
    case 'moderate':
      return t.adviceModerate;
    default:
      return t.adviceLow;
  }
}

String caseStatusLabel(AppLocalizations t, String status) {
  switch (status) {
    case 'submitted':
      return t.caseSubmitted;
    case 'screened':
      return t.caseScreened;
    case 'vet_review':
      return t.caseVetReview;
    case 'lab_pending':
      return t.caseLabPending;
    case 'confirmed':
      return t.caseConfirmed;
    case 'closed':
      return t.caseClosed;
    default:
      return status;
  }
}

String labStatusLabel(AppLocalizations t, String status) {
  switch (status) {
    case 'requested':
      return t.labRequested;
    case 'sample_collected':
      return t.labSampleCollected;
    case 'received':
      return t.labReceived;
    case 'testing':
      return t.labTesting;
    case 'completed':
      return t.labCompleted;
    case 'rejected':
      return t.labRejected;
    default:
      return status;
  }
}

String outcomeLabel(AppLocalizations t, String outcome) {
  switch (outcome) {
    case 'positive':
      return t.outcomePositive;
    case 'negative':
      return t.outcomeNegative;
    default:
      return t.outcomeInconclusive;
  }
}

String speciesLabel(AppLocalizations t, String species) {
  switch (species) {
    case 'cattle':
      return t.speciesCattle;
    case 'buffalo':
      return t.speciesBuffalo;
    case 'goat':
      return t.speciesGoat;
    case 'sheep':
      return t.speciesSheep;
    default:
      return t.speciesOther;
  }
}

String areaLabel(AppLocalizations t, String area) {
  switch (area) {
    case 'mouth':
      return t.areaMouth;
    case 'skin':
      return t.areaSkin;
    case 'eyes':
      return t.areaEyes;
    case 'hooves':
      return t.areaHooves;
    default:
      return area;
  }
}

IconData areaIcon(String area) {
  switch (area) {
    case 'mouth':
      return Icons.sentiment_satisfied_alt;
    case 'skin':
      return Icons.texture;
    case 'eyes':
      return Icons.visibility;
    default:
      return Icons.directions_walk;
  }
}

String durationLabel(AppLocalizations t, String d) {
  switch (d) {
    case 'today':
      return t.durToday;
    case '1-2 days':
      return t.dur12;
    case '3-5 days':
      return t.dur35;
    default:
      return t.durMore;
  }
}

/// Maps an error key from SessionState or an API message to display text.
String errorText(AppLocalizations t, String? key) {
  switch (key) {
    case null:
      return t.errorGeneric;
    case 'loginFailed':
      return t.loginFailed;
    case 'serverUnreachable':
      return t.serverUnreachable;
    case 'errorGeneric':
      return t.errorGeneric;
    default:
      return key;
  }
}

String formatDate(BuildContext context, DateTime d) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).format(d);

String formatDateTime(BuildContext context, DateTime d) =>
    DateFormat.yMMMd(Localizations.localeOf(context).toLanguageTag()).add_jm().format(d);
