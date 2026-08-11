import 'package:hive_flutter/hive_flutter.dart';
import '../models/models.dart';

class DatabaseService {
  static const String _semestersBoxName = 'semesters';
  static const String _subjectsBoxName = 'subjects';
  static const String _attendanceBoxName = 'attendance';
  static const String _settingsBoxName = 'settings';

  static const String _activeSemesterKey = 'activeSemesterId';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox(_semestersBoxName);
    await Hive.openBox(_subjectsBoxName);
    await Hive.openBox(_attendanceBoxName);
    await Hive.openBox(_settingsBoxName);
  }

  // ── Settings ───────────────────────────────────────────────────────────────

  static dynamic getSetting(String key, {dynamic defaultValue}) {
    final box = Hive.box(_settingsBoxName);
    return box.get(key, defaultValue: defaultValue);
  }

  static Future<void> saveSetting(String key, dynamic value) async {
    final box = Hive.box(_settingsBoxName);
    await box.put(key, value);
  }

  // ── Active semester ────────────────────────────────────────────────────────

  static String? getActiveSemesterId() {
    return getSetting(_activeSemesterKey) as String?;
  }

  static Future<void> saveActiveSemesterId(String? id) async {
    if (id == null) {
      await Hive.box(_settingsBoxName).delete(_activeSemesterKey);
    } else {
      await saveSetting(_activeSemesterKey, id);
    }
  }

  // ── Semesters ──────────────────────────────────────────────────────────────

  static List<Semester> getSemesters() {
    final box = Hive.box(_semestersBoxName);
    return box.values
        .map((e) => Semester.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  static Future<void> saveSemester(Semester semester) async {
    final box = Hive.box(_semestersBoxName);
    await box.put(semester.id, semester.toJson());
  }

  static Future<void> deleteSemester(String semesterId) async {
    // Delete semester record
    await Hive.box(_semestersBoxName).delete(semesterId);

    // Delete all subjects for this semester
    final subjectsBox = Hive.box(_subjectsBoxName);
    final subjectIds = subjectsBox.values
        .map((e) => Subject.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((s) => s.semesterId == semesterId)
        .map((s) => s.id)
        .toList();

    for (final sid in subjectIds) {
      await subjectsBox.delete(sid);
      // Delete attendance for each subject too
      await deleteAttendanceForSubject(sid);
    }

    // Clear active semester if it was this one
    if (getActiveSemesterId() == semesterId) {
      await saveActiveSemesterId(null);
    }
  }

  // ── Subjects ───────────────────────────────────────────────────────────────

  static List<Subject> getSubjects(String semesterId) {
    final box = Hive.box(_subjectsBoxName);
    return box.values
        .map((e) => Subject.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((s) => s.semesterId == semesterId)
        .toList();
  }

  static Future<void> saveSubject(Subject subject) async {
    final box = Hive.box(_subjectsBoxName);
    await box.put(subject.id, subject.toJson());
  }

  static Future<void> deleteSubject(String subjectId) async {
    await Hive.box(_subjectsBoxName).delete(subjectId);
    await deleteAttendanceForSubject(subjectId);
  }

  // ── Attendance ─────────────────────────────────────────────────────────────

  static List<AttendanceSession> getAttendance(String subjectId) {
    final box = Hive.box(_attendanceBoxName);
    return box.values
        .map((e) =>
            AttendanceSession.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((a) => a.subjectId == subjectId)
        .toList();
  }

  static List<AttendanceSession> getAttendanceForDate(
      String semesterId, DateTime date) {
    final subjectIds = getSubjects(semesterId).map((s) => s.id).toSet();
    final box = Hive.box(_attendanceBoxName);
    return box.values
        .map((e) =>
            AttendanceSession.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((a) =>
            subjectIds.contains(a.subjectId) &&
            a.date.year == date.year &&
            a.date.month == date.month &&
            a.date.day == date.day)
        .toList();
  }

  static Future<void> saveAttendance(AttendanceSession session) async {
    final box = Hive.box(_attendanceBoxName);
    await box.put(session.id, session.toJson());
  }

  static Future<void> deleteAttendance(String sessionId) async {
    await Hive.box(_attendanceBoxName).delete(sessionId);
  }

  static Future<void> deleteAttendanceForSubject(String subjectId) async {
    final box = Hive.box(_attendanceBoxName);
    final keysToDelete = box.keys
        .where((k) {
          final entry = box.get(k);
          if (entry == null) return false;
          final session = AttendanceSession.fromJson(
              Map<String, dynamic>.from(entry as Map));
          return session.subjectId == subjectId;
        })
        .toList();
    for (final k in keysToDelete) {
      await box.delete(k);
    }
  }

  /// Returns all dates (year/month/day only) for which any session exists
  /// in the given semester.
  static Set<DateTime> getLoggedDates(String semesterId) {
    final subjectIds = getSubjects(semesterId).map((s) => s.id).toSet();
    final box = Hive.box(_attendanceBoxName);
    return box.values
        .map((e) =>
            AttendanceSession.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((a) => subjectIds.contains(a.subjectId))
        .map((a) => DateTime(a.date.year, a.date.month, a.date.day))
        .toSet();
  }

  /// Delete all sessions for a specific subject on a specific date.
  static Future<void> deleteAttendanceForDate(
      String subjectId, DateTime date, {bool? isLecture}) async {
    final box = Hive.box(_attendanceBoxName);
    final keysToDelete = box.keys
        .where((k) {
          final entry = box.get(k);
          if (entry == null) return false;
          final session = AttendanceSession.fromJson(
              Map<String, dynamic>.from(entry as Map));
          return session.subjectId == subjectId &&
              session.date.year == date.year &&
              session.date.month == date.month &&
              session.date.day == date.day &&
              (isLecture == null || session.isLecture == isLecture);
        })
        .toList();
    for (final k in keysToDelete) {
      await box.delete(k);
    }
  }

  /// Export all data as a structured map.
  static Map<String, dynamic> exportAll() {
    final semesters = getSemesters();
    final semesterData = <Map<String, dynamic>>[];

    for (final sem in semesters) {
      final subjects = getSubjects(sem.id);
      final subjectData = <Map<String, dynamic>>[];
      for (final sub in subjects) {
        final sessions = getAttendance(sub.id);
        subjectData.add({
          ...sub.toJson(),
          'sessions': sessions.map((s) => s.toJson()).toList(),
        });
      }
      semesterData.add({
        ...sem.toJson(),
        'subjects': subjectData,
      });
    }

    return {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'semesters': semesterData,
    };
  }
}
