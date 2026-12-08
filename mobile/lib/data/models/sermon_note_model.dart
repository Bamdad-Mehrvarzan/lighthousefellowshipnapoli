import 'package:equatable/equatable.dart';

sealed class SermonNoteSegment extends Equatable {
  const SermonNoteSegment();

  factory SermonNoteSegment.fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    if (type == 'blank') {
      return BlankNoteSegment(
        blankId: json['blank_id'] as String? ?? '',
        answer: json['answer'] as String? ?? '',
        hintLength: (json['hint_length'] as num?)?.toInt() ?? 6,
      );
    }
    return TextNoteSegment(value: json['value'] as String? ?? '');
  }
}

final class TextNoteSegment extends SermonNoteSegment {
  const TextNoteSegment({required this.value});
  final String value;

  @override
  List<Object?> get props => [value];
}

final class BlankNoteSegment extends SermonNoteSegment {
  const BlankNoteSegment({
    required this.blankId,
    required this.answer,
    required this.hintLength,
  });

  final String blankId;
  final String answer;
  final int hintLength;

  @override
  List<Object?> get props => [blankId, answer, hintLength];
}

final class SermonNotePointModel extends Equatable {
  const SermonNotePointModel({
    required this.order,
    required this.segments,
  });

  final int order;
  final List<SermonNoteSegment> segments;

  factory SermonNotePointModel.fromJson(Map<String, dynamic> json) {
    final rawSegments = json['segments'] as List<dynamic>? ?? const [];
    return SermonNotePointModel(
      order: (json['order'] as num?)?.toInt() ?? 0,
      segments: [
        for (final seg in rawSegments)
          SermonNoteSegment.fromJson(seg as Map<String, dynamic>),
      ],
    );
  }

  @override
  List<Object?> get props => [order, segments];
}

final class SermonNoteModel extends Equatable {
  const SermonNoteModel({
    required this.uuid,
    this.sermonUuid,
    required this.speakerName,
    required this.serviceDate,
    required this.scriptureReference,
    this.coverImageUrl,
    required this.title,
    required this.subtitle,
    required this.pointsCount,
    required this.points,
    required this.resolvedLanguage,
  });

  final String uuid;
  final String? sermonUuid;
  final String speakerName;
  final DateTime serviceDate;
  final String scriptureReference;
  final String? coverImageUrl;
  final String title;
  final String subtitle;
  final int pointsCount;
  final List<SermonNotePointModel> points;
  final String resolvedLanguage;

  factory SermonNoteModel.fromJson(Map<String, dynamic> json) {
    final rawPoints = json['points'] as List<dynamic>? ?? const [];
    return SermonNoteModel(
      uuid: json['uuid'] as String? ?? '',
      sermonUuid: json['sermon_uuid'] as String?,
      speakerName: json['speaker_name'] as String? ?? '',
      serviceDate: DateTime.parse(json['service_date'] as String),
      scriptureReference: json['scripture_reference'] as String? ?? '',
      coverImageUrl: json['cover_image_url'] as String?,
      title: json['title'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      pointsCount: (json['points_count'] as num?)?.toInt() ?? rawPoints.length,
      points: [
        for (final pt in rawPoints)
          SermonNotePointModel.fromJson(pt as Map<String, dynamic>),
      ],
      resolvedLanguage: json['resolved_language'] as String? ?? 'en',
    );
  }

  @override
  List<Object?> get props => [uuid, serviceDate, title, points, resolvedLanguage];
}