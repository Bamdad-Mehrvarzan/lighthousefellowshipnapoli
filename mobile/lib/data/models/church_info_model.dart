import 'package:equatable/equatable.dart';

final class CoreBeliefModel extends Equatable {
  const CoreBeliefModel({
    required this.uuid,
    required this.order,
    required this.scriptureReferences,
    required this.title,
    required this.summary,
    required this.resolvedLanguage,
  });

  final String uuid;
  final int order;
  final String scriptureReferences;
  final String title;
  final String summary;
  final String resolvedLanguage;

  factory CoreBeliefModel.fromJson(Map<String, dynamic> json) {
    return CoreBeliefModel(
      uuid: json['uuid'] as String? ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
      scriptureReferences: json['scripture_references'] as String? ?? '',
      title: json['title'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      resolvedLanguage: json['resolved_language'] as String? ?? 'en',
    );
  }

  @override
  List<Object?> get props => [uuid, order, title, summary, resolvedLanguage];
}

final class ChurchInfoModel extends Equatable {
  const ChurchInfoModel({
    required this.uuid,
    required this.churchName,
    required this.pastorsName,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.phoneNumber,
    required this.whatsappNumber,
    required this.email,
    required this.websiteUrl,
    required this.facebookUrl,
    required this.instagramUrl,
    required this.youtubeUrl,
    required this.givingUrl,
    required this.sundayWorshipTime,
    required this.wednesdayBibleStudyTime,
    required this.tagline,
    required this.subtitle,
    required this.aboutSummary,
    required this.missionStatement,
    required this.pastorsBio,
    required this.directionsNote,
    required this.eslCourseInfo,
    required this.givingInfo,
    required this.resolvedLanguage,
  });

  final String uuid;
  final String churchName;
  final String pastorsName;
  final String address;
  final double latitude;
  final double longitude;
  final String phoneNumber;
  final String whatsappNumber;
  final String email;
  final String websiteUrl;
  final String facebookUrl;
  final String instagramUrl;
  final String youtubeUrl;
  final String givingUrl;
  final String sundayWorshipTime;
  final String wednesdayBibleStudyTime;
  final String tagline;
  final String subtitle;
  final String aboutSummary;
  final String missionStatement;
  final String pastorsBio;
  final String directionsNote;
  final String eslCourseInfo;
  final String givingInfo;
  final String resolvedLanguage;

  factory ChurchInfoModel.fromJson(Map<String, dynamic> json) {
    return ChurchInfoModel(
      uuid: json['uuid'] as String? ?? '',
      churchName: json['church_name'] as String? ?? 'Lighthouse Fellowship Napoli',
      pastorsName: json['pastors_name'] as String? ?? '',
      address: json['address'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 40.8924,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 14.2179,
      phoneNumber: json['phone_number'] as String? ?? '',
      whatsappNumber: json['whatsapp_number'] as String? ?? '',
      email: json['email'] as String? ?? '',
      websiteUrl: json['website_url'] as String? ?? '',
      facebookUrl: json['facebook_url'] as String? ?? '',
      instagramUrl: json['instagram_url'] as String? ?? '',
      youtubeUrl: json['youtube_url'] as String? ?? '',
      givingUrl: json['giving_url'] as String? ?? '',
      sundayWorshipTime: json['sunday_worship_time'] as String? ?? '10:30 AM',
      wednesdayBibleStudyTime: json['wednesday_bible_study_time'] as String? ?? '6:30 PM',
      tagline: json['tagline'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      aboutSummary: json['about_summary'] as String? ?? '',
      missionStatement: json['mission_statement'] as String? ?? '',
      pastorsBio: json['pastors_bio'] as String? ?? '',
      directionsNote: json['directions_note'] as String? ?? '',
      eslCourseInfo: json['esl_course_info'] as String? ?? '',
      givingInfo: json['giving_info'] as String? ?? '',
      resolvedLanguage: json['resolved_language'] as String? ?? 'en',
    );
  }

  @override
  List<Object?> get props => [uuid, churchName, tagline, resolvedLanguage];
}

final class ChurchInfoBundleModel extends Equatable {
  const ChurchInfoBundleModel({
    required this.language,
    required this.info,
    required this.coreBeliefs,
  });

  final String language;
  final ChurchInfoModel info;
  final List<CoreBeliefModel> coreBeliefs;

  factory ChurchInfoBundleModel.fromJson(Map<String, dynamic> json) {
    final rawBeliefs = json['core_beliefs'] as List<dynamic>? ?? const [];
    return ChurchInfoBundleModel(
      language: json['language'] as String? ?? 'en',
      info: ChurchInfoModel.fromJson(json['info'] as Map<String, dynamic>),
      coreBeliefs: [
        for (final item in rawBeliefs)
          CoreBeliefModel.fromJson(item as Map<String, dynamic>),
      ],
    );
  }

  @override
  List<Object?> get props => [language, info, coreBeliefs];
}