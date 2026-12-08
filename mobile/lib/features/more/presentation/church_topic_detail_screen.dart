import 'package:material_ui/material_ui.dart';

import '../../../core/localization/l10n_extension.dart';
import '../../../core/responsive/app_breakpoints.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/external_launcher.dart';
import '../../../data/models/church_info_model.dart';
import 'church_info_builder.dart';

enum ChurchTopic { location, esl, giving, contact }

final class ChurchTopicDetailScreen extends StatelessWidget {
  const ChurchTopicDetailScreen({
    super.key,
    required this.topic,
  });

  final ChurchTopic topic;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final title = switch (topic) {
      ChurchTopic.location => l10n.locationAndMap,
      ChurchTopic.esl => l10n.eslCourseInfo,
      ChurchTopic.giving => l10n.supportTheMission,
      ChurchTopic.contact => l10n.contactUs,
    };

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ChurchInfoBuilder(
        builder: (context, bundle) {
          final info = bundle.info;
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ResponsiveContentContainer(
              maxWidth: AppBreakpoints.maxReadingWidth,
              child: switch (topic) {
                ChurchTopic.location => _LocationContent(info: info),
                ChurchTopic.esl => _EslContent(info: info),
                ChurchTopic.giving => _GivingContent(info: info),
                ChurchTopic.contact => _ContactContent(info: info),
              },
            ),
          );
        },
      ),
    );
  }
}

final class _LocationContent extends StatelessWidget {
  const _LocationContent({required this.info});
  final ChurchInfoModel info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, color: AppColors.navy),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(info.churchName, style: theme.textTheme.titleLarge),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(info.address, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 12),
                Text(
                  '${l10n.sundayWorship}: ${info.sundayWorshipTime}',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  '${l10n.wednesdayBibleStudy}: ${info.wednesdayBibleStudyTime}',
                  style: theme.textTheme.titleMedium,
                ),
              ],
            ),
          ),
        ),
        if (info.directionsNote.isNotEmpty) ...[
          const SizedBox(height: 18),
          Text(l10n.directionsNote, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(info.directionsNote, style: theme.textTheme.bodyLarge),
        ],
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => ExternalLauncher.openMaps(
              latitude: info.latitude,
              longitude: info.longitude,
              label: info.churchName,
            ),
            icon: const Icon(Icons.directions_rounded),
            label: Text(l10n.getDirections),
          ),
        ),
      ],
    );
  }
}

final class _EslContent extends StatelessWidget {
  const _EslContent({required this.info});
  final ChurchInfoModel info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: AppColors.tealSoft,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(info.eslCourseInfo, style: theme.textTheme.bodyLarge),
          ),
        ),
        const SizedBox(height: 18),
        if (info.websiteUrl.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => ExternalLauncher.openUrl(info.websiteUrl),
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l10n.openWebsite),
            ),
          ),
      ],
    );
  }
}

final class _GivingContent extends StatelessWidget {
  const _GivingContent({required this.info});
  final ChurchInfoModel info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final targetUrl = info.givingUrl.isNotEmpty ? info.givingUrl : info.websiteUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Card(
          color: AppColors.goldSoft,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Text(info.givingInfo, style: theme.textTheme.bodyLarge),
          ),
        ),
        const SizedBox(height: 18),
        if (targetUrl.isNotEmpty)
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => ExternalLauncher.openUrl(targetUrl),
              icon: const Icon(Icons.favorite_rounded),
              label: Text(l10n.openWebsite),
            ),
          ),
      ],
    );
  }
}

final class _ContactContent extends StatelessWidget {
  const _ContactContent({required this.info});
  final ChurchInfoModel info;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final tiles = <Widget>[
      if (info.websiteUrl.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.public_rounded, color: AppColors.navy),
          title: Text(l10n.openWebsite),
          subtitle: Text(info.websiteUrl),
          trailing: const Icon(Icons.open_in_new_rounded, size: 18),
          onTap: () => ExternalLauncher.openUrl(info.websiteUrl),
        ),
      if (info.phoneNumber.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.phone_rounded, color: AppColors.navy),
          title: Text(l10n.callChurch),
          subtitle: Text(info.phoneNumber),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => ExternalLauncher.openPhone(info.phoneNumber),
        ),
      if (info.whatsappNumber.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.chat_rounded, color: AppColors.navy),
          title: Text(l10n.whatsappChurch),
          subtitle: Text(info.whatsappNumber),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => ExternalLauncher.openWhatsApp(info.whatsappNumber),
        ),
      if (info.email.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.email_rounded, color: AppColors.navy),
          title: Text(l10n.emailChurch),
          subtitle: Text(info.email),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => ExternalLauncher.openEmail(info.email),
        ),
      if (info.facebookUrl.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.facebook_rounded, color: AppColors.navy),
          title: const Text('Facebook'),
          subtitle: Text(
            info.facebookUrl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.open_in_new_rounded, size: 18),
          onTap: () => ExternalLauncher.openUrl(info.facebookUrl),
        ),
      if (info.instagramUrl.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.camera_alt_rounded, color: AppColors.navy),
          title: const Text('Instagram'),
          subtitle: Text(
            info.instagramUrl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.open_in_new_rounded, size: 18),
          onTap: () => ExternalLauncher.openUrl(info.instagramUrl),
        ),
      if (info.youtubeUrl.isNotEmpty)
        ListTile(
          leading: const Icon(Icons.play_circle_fill_rounded, color: AppColors.navy),
          title: const Text('YouTube'),
          subtitle: Text(
            info.youtubeUrl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: const Icon(Icons.open_in_new_rounded, size: 18),
          onTap: () => ExternalLauncher.openUrl(info.youtubeUrl),
        ),
      ListTile(
        leading: const Icon(Icons.location_on_rounded, color: AppColors.navy),
        title: Text(l10n.eventLocation),
        subtitle: Text(info.address),
        trailing: const Icon(Icons.directions_rounded),
        onTap: () => ExternalLauncher.openMaps(
          latitude: info.latitude,
          longitude: info.longitude,
          label: info.churchName,
        ),
      ),
    ];

    return Card(
      child: Column(
        children: [
          for (var i = 0; i < tiles.length; i++) ...[
            tiles[i],
            if (i < tiles.length - 1) const Divider(),
          ],
        ],
      ),
    );
  }
}