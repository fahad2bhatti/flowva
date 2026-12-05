import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Helpers — small shared utilities used across screens and widgets.
class Helpers {
  Helpers._();

  static const List<String> _imageExtensions = [
    'jpg',
    'jpeg',
    'png',
    'gif',
    'webp',
    'bmp',
    'svg',
  ];

  /// Up to 2 initials from a display name, e.g. "Fahad Saeed" -> "FS".
  static String initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts[1][0]).toUpperCase();
  }

  /// "hello world" -> "Hello world"
  static String capitalize(String value) {
    if (value.isEmpty) return value;
    return value[0].toUpperCase() + value.substring(1);
  }

  /// Shortens [value] to at most [max] characters, adding "…" at the end.
  static String truncate(String value, int max) {
    if (max <= 0) return '';
    if (value.length <= max) return value;
    if (max <= 1) return '…';
    return '${value.substring(0, max - 1).trimRight()}…';
  }

  /// Parses '#RRGGBB' (or 'RRGGBB' / '#AARRGGBB') into a [Color].
  /// Falls back to [AppColors.accent] for anything unparseable.
  static Color colorFromHex(String hex) {
    var cleaned = hex.trim().replaceAll('#', '');
    if (cleaned.length == 6) {
      cleaned = 'FF$cleaned';
    }
    if (cleaned.length != 8) return AppColors.accent;
    final value = int.tryParse(cleaned, radix: 16);
    if (value == null) return AppColors.accent;
    return Color(value);
  }

  /// The lowercase file extension of a path or URL, without the dot.
  /// Returns '' when there is no extension. Query strings are ignored.
  static String fileExtension(String pathOrUrl) {
    final path = pathOrUrl.split('?').first.split('#').first;
    final lastSlash = path.lastIndexOf('/');
    final fileName = lastSlash >= 0 ? path.substring(lastSlash + 1) : path;
    final lastDot = fileName.lastIndexOf('.');
    if (lastDot < 0 || lastDot == fileName.length - 1) return '';
    return fileName.substring(lastDot + 1).toLowerCase();
  }

  /// True when [url] points at an image file (jpg, png, gif, webp, …).
  static bool isImageUrl(String url) {
    if (url.trim().isEmpty) return false;
    return _imageExtensions.contains(fileExtension(url));
  }
}

/// Shows a Flowva-styled floating SnackBar.
///
/// Red ([AppColors.error]) when [isError] is true, green
/// ([AppColors.success]) otherwise — matching the SnackBar styling
/// already used in the auth screens.
void showFlowvaSnackBar(
  BuildContext context,
  String message, {
  bool isError = false,
}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        message,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontSize: 14,
          fontFamily: 'Inter',
        ),
      ),
      backgroundColor: isError ? AppColors.error : AppColors.success,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      margin: const EdgeInsets.all(16),
      duration: const Duration(seconds: 3),
    ),
  );
}
