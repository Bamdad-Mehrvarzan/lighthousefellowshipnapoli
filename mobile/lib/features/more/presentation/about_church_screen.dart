import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import 'church_info_builder.dart';

final class AboutChurchScreen extends StatelessWidget {
  const AboutChurchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.aboutOurChurch)),
      body: ChurchInfoBuilder(
        builder: (context, bundle) {
          final info = bundle.info;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ResponsiveContentContainer(
              maxWidth: AppBreakpoints.maxReadingWidth,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.navyDark, AppColors.navyLight],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        SvgPicture.asset(
                          'assets/icons/lighthouse_logo.svg',
                          width: 68,
                          height: 68,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          info.churchName,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineMedium?.copyWith(
                            color: AppColors.textOnDark,
                          ),
                        ),
                        if (info.tagline.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            info.tagline,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.gold,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(info.aboutSummary, style: theme.textTheme.bodyLarge),
                  if (info.missionStatement.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(l10n.ourMission, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Card(
                      color: AppColors.goldSoft,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          info.missionStatement,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ],
                  if (info.pastorsBio.isNotEmpty) ...[
                    const SizedBox(height: 22),
                    Text(l10n.ourPastors, style: theme.textTheme.headlineSmall),
                    const SizedBox(height: 8),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              info.pastorsName,
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: AppColors.tealAccent,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(info.pastorsBio, style: theme.textTheme.bodyLarge),
                          ],
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}