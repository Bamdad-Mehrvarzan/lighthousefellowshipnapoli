import 'package:equatable/equatable.dart';

final class SermonModel extends Equatable {
  const SermonModel({
    required this.uuid,
    required this.speakerName,
    required this.preachedOn,
    required this.scriptureReference,
    this.durationMinutes,
    this.coverImageUrl,
    this.audioUrl,
    required this.videoUrl,
    this.noteTemplateUuid,
    required this.title,
    required this.seriesName,
    required this.summary,
    required this.resolvedLanguage,
  });

  final String uuid;
  final String speakerName;
  final DateTime preachedOn;
  final String scriptureReference;
  final int? durationMinutes;
  final String? coverImageUrl;
  final String? audioUrl;
  final String videoUrl;
  final String? noteTemplateUuid;
  final String title;
  final String seriesName;
  final String summary;
  final String resolvedLanguage;

  factory SermonModel.fromJson(Map<String, dynamic> json) {
    return SermonModel(
      uuid: json['uuid'] as String? ?? '',
      speakerName: json['speaker_name'] as String? ?? '',
      preachedOn: DateTime.parse(json['preached_on'] as String),
      scriptureReference: json['scripture_reference'] as String? ?? '',
      durationMinutes: (json['duration_minutes'] as num?)?.toInt(),
      coverImageUrl: json['cover_image_url'] as String?,
      audioUrl: json['audio_url'] as String?,
      videoUrl: json['video_url'] as String? ?? '',
      noteTemplateUuid: json['note_template_uuid'] as String?,
      title: json['title'] as String? ?? '',
      seriesName: json['series_name'] as String? ?? '',
      summary: json['summary'] as String? ?? '',
      resolvedLanguage: json['resolved_language'] as String? ?? 'en',
    );
  }

  @override
  List<Object?> get props => [uuid, preachedOn, title, resolvedLanguage];
}