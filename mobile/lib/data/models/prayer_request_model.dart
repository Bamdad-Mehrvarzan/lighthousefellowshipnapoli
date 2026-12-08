final class PrayerRequestInput {
  const PrayerRequestInput({
    this.requesterName = '',
    this.requesterEmail = '',
    required this.requestText,
    this.isConfidential = true,
  });

  final String requesterName;
  final String requesterEmail;
  final String requestText;
  final bool isConfidential;

  Map<String, dynamic> toJson() => {
        'requester_name': requesterName.trim(),
        'requester_email': requesterEmail.trim(),
        'request_text': requestText.trim(),
        'is_confidential': isConfidential,
      };
}

final class PrayerRequestReceipt {
  const PrayerRequestReceipt({
    required this.uuid,
    required this.isConfidential,
    required this.submittedLanguage,
    required this.createdAt,
  });

  final String uuid;
  final bool isConfidential;
  final String submittedLanguage;
  final DateTime createdAt;

  factory PrayerRequestReceipt.fromJson(Map<String, dynamic> json) {
    return PrayerRequestReceipt(
      uuid: json['uuid'] as String? ?? '',
      isConfidential: json['is_confidential'] as bool? ?? true,
      submittedLanguage: json['submitted_language'] as String? ?? 'en',
      createdAt: DateTime.parse(json['created_at'] as String).toLocal(),
    );
  }
}