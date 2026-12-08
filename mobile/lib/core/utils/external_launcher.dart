import 'dart:io';

import 'package:url_launcher/url_launcher.dart';

abstract final class ExternalLauncher {
  static Future<bool> openUrl(String url) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return false;
    final uri = Uri.tryParse(trimmed);
    if (uri == null) return false;
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openMaps({
    required double latitude,
    required double longitude,
    required String label,
  }) async {
    final encodedLabel = Uri.encodeComponent(label);
    final Uri uri = Platform.isIOS
        ? Uri.parse('https://maps.apple.com/?ll=$latitude,$longitude&q=$encodedLabel')
        : Uri.parse('https://www.google.com/maps/search/?api=1&query=$latitude,$longitude');
    return launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  static Future<bool> openPhone(String phoneNumber) async {
    final clean = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    if (clean.isEmpty) return false;
    return launchUrl(Uri(scheme: 'tel', path: clean));
  }

  static Future<bool> openEmail(String email) async {
    final clean = email.trim();
    if (clean.isEmpty) return false;
    return launchUrl(Uri(scheme: 'mailto', path: clean));
  }

  static Future<bool> openWhatsApp(String phoneNumber) async {
    final digits = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return false;
    return launchUrl(
      Uri.parse('https://wa.me/$digits'),
      mode: LaunchMode.externalApplication,
    );
  }
}