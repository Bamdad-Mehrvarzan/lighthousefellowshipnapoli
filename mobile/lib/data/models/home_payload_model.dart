import 'package:equatable/equatable.dart';

import 'church_info_model.dart';
import 'devotional_model.dart';
import 'event_model.dart';
import 'sermon_model.dart';
import 'sermon_note_model.dart';

final class HomePayloadModel extends Equatable {
  const HomePayloadModel({
    required this.language,
    this.churchInfo,
    required this.upcomingEvents,
    this.todayDevotional,
    required this.latestSermons,
    this.latestSermonNote,
  });

  final String language;
  final ChurchInfoModel? churchInfo;
  final List<EventModel> upcomingEvents;
  final DevotionalModel? todayDevotional;
  final List<SermonModel> latestSermons;
  final SermonNoteModel? latestSermonNote;

  factory HomePayloadModel.fromJson(Map<String, dynamic> json) {
    final rawEvents = json['upcoming_events'] as List<dynamic>? ?? const [];
    final rawSermons = json['latest_sermons'] as List<dynamic>? ?? const [];

    return HomePayloadModel(
      language: json['language'] as String? ?? 'en',
      churchInfo: json['church_info'] is Map<String, dynamic>
          ? ChurchInfoModel.fromJson(json['church_info'] as Map<String, dynamic>)
          : null,
      upcomingEvents: [
        for (final item in rawEvents)
          EventModel.fromJson(item as Map<String, dynamic>),
      ],
      todayDevotional: json['today_devotional'] is Map<String, dynamic>
          ? DevotionalModel.fromJson(json['today_devotional'] as Map<String, dynamic>)
          : null,
      latestSermons: [
        for (final item in rawSermons)
          SermonModel.fromJson(item as Map<String, dynamic>),
      ],
      latestSermonNote: json['latest_sermon_note'] is Map<String, dynamic>
          ? SermonNoteModel.fromJson(json['latest_sermon_note'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [
        language,
        churchInfo,
        upcomingEvents,
        todayDevotional,
        latestSermons,
        latestSermonNote,
      ];
}