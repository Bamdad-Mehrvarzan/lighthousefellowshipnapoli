import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../shared/widgets/state_views.dart';
import 'church_info_builder.dart';

final class CoreBeliefsScreen extends StatelessWidget {
  const CoreBeliefsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.coreBeliefs)),
      body: ChurchInfoBuilder(
        builder: (context, bundle) {
          final beliefs = bundle.coreBeliefs;
          if (beliefs.isEmpty) {
            return AppEmptyView(
              icon: Icons.auto_awesome_rounded,
              title: l10n.coreBeliefs,
              subtitle: l10n.coreBeliefsSubtitle,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(18),
            itemCount: beliefs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final belief = beliefs[index];
              return ResponsiveContentContainer(
                maxWidth: AppBreakpoints.maxReadingWidth,
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    leading: CircleAvatar(
                      backgroundColor: AppColors.navy,
                      foregroundColor: AppColors.gold,
                      radius: 17,
                      child: Text(
                        '${belief.order}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    title: Text(belief.title, style: theme.textTheme.titleMedium),
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          belief.summary,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ),
                      if (belief.scriptureReferences.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.tealSoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              belief.scriptureReferences,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.navy,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}