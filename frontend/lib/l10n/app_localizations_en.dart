// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Request';

  @override
  String get searchVendors => 'Searching for Nearby Vendors...';

  @override
  String get broadcastRequest => 'Broadcast Request';

  @override
  String get switchLanguage => 'Switch Language';
}
