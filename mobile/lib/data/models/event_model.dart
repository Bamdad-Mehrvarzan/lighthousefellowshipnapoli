import 'package:equatable/equatable.dart';

enum EventCategory {
  service('service'),
  study('study'),
  community('community');

  const EventCategory(this.apiValue);
  final String apiValue;

  static EventCategory fromApi(String? value) {
    return EventCategory.values.firstWhere(
      (c) => c.apiValue == value,
      orElse: () => EventCategory.community,
    );
  }
}

enum EventScope {
  upcoming('upcoming'),
  past('past'),
  all('all');

  const EventScope(this.apiValue);
  final String apiValue;
}

final class EventModel extends Equatable {
  const EventModel({
    required this.uuid,
    required this.category,
    required this.startsAt,
    this.endsAt,
    required this.locationName,
    required this.locationAddress,
    required this.isRecurring,
    required this.isFeatured,
    this.coverImageUrl,
    required this.title,
    required this.shortDescription,
    required this.description,
    required this.recurrenceLabel,
    required this.resolvedLanguage,
  });

  final String uuid;
  final EventCategory category;
  final DateTime startsAt;
  final DateTime? endsAt;
  final String locationName;
  final String locationAddress;
  final bool isRecurring;
  final bool isFeatured;
  final String? coverImageUrl;
  final String title;
  final String shortDescription;
  final String description;
  final String recurrenceLabel;
  final String resolvedLanguage;

  factory EventModel.fromJson(Map<String, dynamic> json) {
    final rawEnds = json['ends_at'] as String?;
    return EventModel(
      uuid: json['uuid'] as String? ?? '',
      category: EventCategory.fromApi(json['category'] as String?),
      startsAt: DateTime.parse(json['starts_at'] as String).toLocal(),
      endsAt: rawEnds != null ? DateTime.parse(rawEnds).toLocal() : null,
      locationName: json['location_name'] as String? ?? '',
      locationAddress: json['location_address'] as String? ?? '',
      isRecurring: json['is_recurring'] as bool? ?? false,
      isFeatured: json['is_featured'] as bool? ?? false,
      coverImageUrl: json['cover_image_url'] as String?,
      title: json['title'] as String? ?? '',
      shortDescription: json['short_description'] as String? ?? '',
      description: json['description'] as String? ?? '',
      recurrenceLabel: json['recurrence_label'] as String? ?? '',
      resolvedLanguage: json['resolved_language'] as String? ?? 'en',
    );
  }

  @override
  List<Object?> get props => [uuid, startsAt, title, resolvedLanguage];
}