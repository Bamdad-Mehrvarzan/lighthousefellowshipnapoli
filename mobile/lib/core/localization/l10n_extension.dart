import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

export '../../l10n/app_localizations.dart';

extension LocalizationContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}