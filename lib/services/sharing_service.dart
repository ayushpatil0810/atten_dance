import 'dart:convert';
import '../models/models.dart';
import 'database_service.dart';

/// Handles semester sharing via a compact base64-encoded JSON code,
/// and data export as formatted JSON.
class SharingService {
  /// Encode the semester structure (no attendance) to a shareable code.
  static String generateShareCode(
      Semester semester, List<Subject> subjects) {
    final data = {
      'v': 1, // version
      'n': semester.name,
      't': semester.attendanceThreshold,
      's': subjects
          .map((s) => {'n': s.name, 'l': s.hasLectures, 'b': s.hasLabs})
          .toList(),
    };
    return base64UrlEncode(utf8.encode(json.encode(data)));
  }

  /// Decode a share code into a raw map. Returns null on any parse error.
  static Map<String, dynamic>? decodeShareCode(String code) {
    try {
      final raw = utf8.decode(base64Url.decode(code.trim()));
      return json.decode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  /// Returns pretty-printed JSON of the entire app database for export.
  static String exportJson() {
    final data = DatabaseService.exportAll();
    return const JsonEncoder.withIndent('  ').convert(data);
  }
}
