import 'package:equatable/equatable.dart';

final class DevotionalModel extends Equatable {
  const DevotionalModel({
    required this.uuid,
    required this.devotionalDate,
    required this.verseReference,
    this.coverImageUrl,
    required this.title,
    required this.excerpt,
    required this.verseText,
    required this.body,
    required this.prayerPrompt,
    required this.resolvedLanguage,
  });

  final String uuid;
  final DateTime devotionalDate;
  final String verseReference;
  final String? coverImageUrl;
  final String title;
  final String excerpt;
  final String verseText;
  final String body;
  final String prayerPrompt;
  final String resolvedLanguage;

  factory DevotionalModel.fromJson(Map<String, dynamic> json) {
    return DevotionalModel(
      uuid: json['uuid'] as String? ?? '',
      devotionalDate: DateTime.parse(json['devotional_date'] as String),
      verseReference: json['verse_reference'] as String? ?? '',
      coverImageUrl: json['cover_image_url'] as String?,
      title: json['title'] as String? ?? '',
      excerpt: json['excerpt'] as String? ?? '',
      verseText: json['verse_text'] as String? ?? '',
      body: json['body'] as String? ?? '',
      prayerPrompt: json['prayer_prompt'] as String? ?? '',
      resolvedLanguage: json['resolved_language'] as String? ?? 'en',
    );
  }

  @override
  List<Object?> get props => [uuid, devotionalDate, title, resolvedLanguage];
}