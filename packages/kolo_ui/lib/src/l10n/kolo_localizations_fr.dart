// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'kolo_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class KoloLocalizationsFr extends KoloLocalizations {
  KoloLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get languageLabel => 'Langue';

  @override
  String get themeLabel => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get cancel => 'Annuler';

  @override
  String get delete => 'Supprimer';

  @override
  String get retry => 'Réessayer';

  @override
  String get share => 'Partager';

  @override
  String get shareImageError => 'Impossible de préparer l’image';

  @override
  String get errorTitle => 'Une erreur est survenue';

  @override
  String get achievementUnlocked => 'Nouveau succès';

  @override
  String get achievementCompleted => 'Accompli';

  @override
  String get viewAllAchievements => 'Tous les succès';
}
