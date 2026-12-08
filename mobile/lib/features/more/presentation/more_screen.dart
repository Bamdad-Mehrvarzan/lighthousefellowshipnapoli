import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/di/service_locator.dart';
import '../../../core/localization/l10n_extension.dart';
import '../../../core/localization/locale_cubit.dart';
import '../../../core/localization/supported_languages.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/state_views.dart';
import '../cubit/church_info_cubit.dart';
import '../cubit/church_info_state.dart';

final class MoreScreen extends StatefulWidget {
  const MoreScreen({super.key});

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

final class _MoreScreenState extends State<MoreScreen> {
  late bool _notificationsEnabled;
  late bool _firebaseAvailable;

  @override
  void initState() {
    super.initState();
    final notificationService = getIt<NotificationService>();
    _notificationsEnabled = notificationService.isEnabled;
    _firebaseAvailable = notificationService.isFirebaseAvailable;

    final lang = context.read<LocaleCubit>().state.code;
    context.read<ChurchInfoCubit>().load(lang);
  }

  Future<void> _toggleNotifications(bool enabled) async {
    final lang = context.read<LocaleCubit>().state.code;
    setState(() => _notificationsEnabled = enabled);
    await getIt<NotificationService>().setNotificationsEnabled(
      enabled: enabled,
      currentLanguageCode: lang,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final activeLang = context.watch<LocaleCubit>().state;

    return BlocListener<LocaleCubit, AppLanguage>(
      listener: (context, lang) {
        context.read<ChurchInfoCubit>().load(lang.code, forceRefresh: true);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.moreTitle)),
        body: BlocBuilder<ChurchInfoCubit, ChurchInfoState>(
          builder: (context, state) {
            final info = state.bundle?.info;

            return LayoutBuilder(
              builder: (context, constraints) {
                final sizeClass = AppBreakpoints.ofWidth(constraints.maxWidth);
                final padding = AppBreakpoints.pagePadding(sizeClass);

                return RefreshIndicator(
                  color: AppColors.navy,
                  onRefresh: () => context
                      .read<ChurchInfoCubit>()
                      .load(activeLang.code, forceRefresh: true),
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: ResponsiveContentContainer(
                      maxWidth: AppBreakpoints.maxReadingWidth,
                      child: Padding(
                        padding: padding,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (state.isFromCache) const OfflineCacheBanner(),
                            Text(
                              l10n.languageSectionTitle,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.tealAccent,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Card(
                              child: Column(
                                children: [
                                  for (var i = 0; i < AppLanguage.all.length; i++) ...[
                                    _LanguageOptionTile(
                                      language: AppLanguage.all[i],
                                      isSelected:
                                          activeLang.code == AppLanguage.all[i].code,
                                      onTap: () => context
                                          .read<LocaleCubit>()
                                          .selectLanguage(AppLanguage.all[i]),
                                    ),
                                    if (i < AppLanguage.all.length - 1)
                                      const Divider(),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),
                            Card(
                              child: Column(
                                children: [
                                  _MoreNavTile(
                                    icon: Icons.church_rounded,
                                    title: l10n.aboutOurChurch,
                                    subtitle: info?.pastorsName ??
                                        'Pastors Joe & Mary Benecasa',
                                    onTap: () => context.push('/more/about'),
                                  ),
                                  const Divider(),
                                  _MoreNavTile(
                                    icon: Icons.auto_awesome_rounded,
                                    title: l10n.coreBeliefs,
                                    subtitle: l10n.coreBeliefsSubtitle,
                                    onTap: () => context.push('/more/beliefs'),
                                  ),
                                  const Divider(),
                                  _MoreNavTile(
                                    icon: Icons.location_on_rounded,
                                    title: l10n.locationAndMap,
                                    subtitle:
                                        info?.address ?? 'Chiaiano, Napoli',
                                    onTap: () => context.push('/more/location'),
                                  ),
                                  const Divider(),
                                  _MoreNavTile(
                                    icon: Icons.menu_book_rounded,
                                    title: l10n.eslCourseInfo,
                                    onTap: () => context.push('/more/esl'),
                                  ),
                                  const Divider(),
                                  SwitchListTile.adaptive(
                                    secondary: const Icon(
                                      Icons.notifications_active_rounded,
                                      color: AppColors.navy,
                                    ),
                                    title: Text(
                                      l10n.pushNotifications,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                    subtitle: Text(
                                      _firebaseAvailable
                                          ? l10n.pushNotificationsSubtitle
                                          : l10n.pushNotificationsUnavailable,
                                      style: theme.textTheme.bodySmall,
                                    ),
                                    value: _notificationsEnabled,
                                    onChanged: _toggleNotifications,
                                  ),
                                  const Divider(),
                                  _MoreNavTile(
                                    icon: Icons.favorite_outline_rounded,
                                    title: l10n.supportTheMission,
                                    onTap: () => context.push('/more/giving'),
                                  ),
                                  const Divider(),
                                  _MoreNavTile(
                                    icon: Icons.mail_outline_rounded,
                                    title: l10n.contactUs,
                                    onTap: () => context.push('/more/contact'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

final class _LanguageOptionTile extends StatelessWidget {
  const _LanguageOptionTile({
    required this.language,
    required this.isSelected,
    required this.onTap,
  });

  final AppLanguage language;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: isSelected,
      button: true,
      child: ListTile(
        leading: Container(
          width: 40,
          height: 30,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.navy : AppColors.ivory,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            language.shortLabel,
            style: TextStyle(
              color: isSelected ? AppColors.gold : AppColors.navy,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
            ),
          ),
        ),
        title: Text(
          language.nativeName,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        trailing: Icon(
          isSelected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_unchecked_rounded,
          color: isSelected ? AppColors.navy : AppColors.textSecondary,
        ),
        onTap: onTap,
      ),
    );
  }
}

final class _MoreNavTile extends StatelessWidget {
  const _MoreNavTile({
    required this.icon,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      leading: Icon(icon, color: AppColors.navy),
      title: Text(title, style: theme.textTheme.titleMedium),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall,
            )
          : null,
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textSecondary,
      ),
      onTap: onTap,
    );
  }
}