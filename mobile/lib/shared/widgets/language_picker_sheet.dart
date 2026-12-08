import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/localization/l10n_extension.dart';
import '../../core/localization/locale_cubit.dart';
import '../../core/localization/supported_languages.dart';
import '../../core/theme/app_colors.dart';

Future<void> showLanguagePickerSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.cardSurface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
          child: BlocBuilder<LocaleCubit, AppLanguage>(
            builder: (context, activeLang) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.border,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    context.l10n.languageSectionTitle,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  for (final lang in AppLanguage.all)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      leading: Container(
                        width: 40,
                        height: 32,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: activeLang.code == lang.code
                              ? AppColors.navy
                              : AppColors.ivory,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          lang.shortLabel,
                          style: TextStyle(
                            color: activeLang.code == lang.code
                                ? AppColors.gold
                                : AppColors.navy,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      title: Text(
                        lang.nativeName,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      trailing: Icon(
                        activeLang.code == lang.code
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: activeLang.code == lang.code
                            ? AppColors.navy
                            : AppColors.textSecondary,
                      ),
                      onTap: () {
                        context.read<LocaleCubit>().selectLanguage(lang);
                        Navigator.of(sheetContext).pop();
                      },
                    ),
                ],
              );
            },
          ),
        ),
      );
    },
  );
}