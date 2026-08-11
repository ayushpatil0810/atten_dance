import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../services/database_service.dart';
import '../utils/analytics_engine.dart';

class SemesterProvider extends ChangeNotifier {
  List<Semester> _semesters = [];
  Semester? _activeSemester;
  List<Subject> _activeSubjects = [];

  List<Semester> get semesters => _semesters;
  Semester? get activeSemester => _activeSemester;
  List<Subject> get activeSubjects => _activeSubjects;

  SemesterProvider() {
    _loadData();
  }

  // ── Initialization ─────────────────────────────────────────────────────────

  void _loadData() {
    _semesters = DatabaseService.getSemesters();

    // Restore persisted active semester
    final savedId = DatabaseService.getActiveSemesterId();
    if (savedId != null) {
      _activeSemester = _semesters.cast<Semester?>().firstWhere(
            (s) => s!.id == savedId,
            orElse: () => null,
          );
    }
    // Fallback: most-recently added semester
    _activeSemester ??= _semesters.isNotEmpty ? _semesters.last : null;

    _loadSubjects();
    notifyListeners();
  }

  void _loadSubjects() {
    _activeSubjects = _activeSemester != null
        ? DatabaseService.getSubjects(_activeSemester!.id)
        : [];
  }

  // ── Semester CRUD ──────────────────────────────────────────────────────────

  Future<void> createSemester(Semester semester) async {
    await DatabaseService.saveSemester(semester);
    _semesters.add(semester);
    _activeSemester = semester;
    await DatabaseService.saveActiveSemesterId(semester.id);
    _loadSubjects();
    notifyListeners();
  }

  Future<void> updateSemester(Semester updated) async {
    await DatabaseService.saveSemester(updated);
    final idx = _semesters.indexWhere((s) => s.id == updated.id);
    if (idx >= 0) _semesters[idx] = updated;
    if (_activeSemester?.id == updated.id) _activeSemester = updated;
    notifyListeners();
  }

  Future<void> deleteSemester(String semesterId) async {
    await DatabaseService.deleteSemester(semesterId);
    _semesters.removeWhere((s) => s.id == semesterId);

    if (_activeSemester?.id == semesterId) {
      _activeSemester = _semesters.isNotEmpty ? _semesters.last : null;
      await DatabaseService.saveActiveSemesterId(_activeSemester?.id);
      _loadSubjects();
    }
    notifyListeners();
  }

  void setActiveSemester(Semester semester) {
    _activeSemester = semester;
    DatabaseService.saveActiveSemesterId(semester.id);
    _loadSubjects();
    notifyListeners();
  }

  // ── Subject CRUD ───────────────────────────────────────────────────────────

  Future<void> addSubject(Subject subject) async {
    await DatabaseService.saveSubject(subject);
    _activeSubjects.add(subject);
    notifyListeners();
  }

  Future<void> updateSubject(Subject updated) async {
    await DatabaseService.saveSubject(updated);
    final idx = _activeSubjects.indexWhere((s) => s.id == updated.id);
    if (idx >= 0) _activeSubjects[idx] = updated;
    notifyListeners();
  }

  Future<void> deleteSubject(String subjectId) async {
    await DatabaseService.deleteSubject(subjectId);
    _activeSubjects.removeWhere((s) => s.id == subjectId);
    notifyListeners();
  }

  /// Whether any lecture attendance has been recorded for this subject.
  bool hasLectureAttendance(String subjectId) {
    return DatabaseService.getAttendance(subjectId)
        .any((s) => s.isLecture);
  }

  /// Whether any lab attendance has been recorded for this subject.
  bool hasLabAttendance(String subjectId) {
    return DatabaseService.getAttendance(subjectId)
        .any((s) => !s.isLecture);
  }

  // ── Attendance CRUD ────────────────────────────────────────────────────────

  List<AttendanceSession> getAttendanceForSubject(String subjectId) {
    return DatabaseService.getAttendance(subjectId);
  }

  List<AttendanceSession> getAttendanceForDate(DateTime date) {
    if (_activeSemester == null) return [];
    final List<AttendanceSession> sessions = [];
    for (final subject in _activeSubjects) {
      final s = DatabaseService.getAttendance(subject.id);
      sessions.addAll(s.where((a) =>
          a.date.year == date.year &&
          a.date.month == date.month &&
          a.date.day == date.day));
    }
    return sessions;
  }

  /// Set or toggle attendance for a subject on a date.
  /// Mutually exclusive: A single session cannot be both Present and Bunked.
  /// - Tapping the active status unmarks it.
  /// - Tapping the opposite status switches to the opposite status.
  /// - Tapping an unmarked status creates a new session with that status.
  Future<void> toggleAttendanceStatus({
    required String subjectId,
    required DateTime date,
    required bool isLecture,
    required bool targetIsPresent,
    String? sessionId,
  }) async {
    final existingSessions = getAttendanceForDate(date)
        .where((s) => s.subjectId == subjectId && s.isLecture == isLecture)
        .toList();

    if (sessionId != null) {
      final session = existingSessions.cast<AttendanceSession?>().firstWhere(
            (s) => s!.id == sessionId,
            orElse: () => null,
          );
      if (session != null) {
        if (session.isPresent == targetIsPresent) {
          await DatabaseService.deleteAttendance(session.id);
        } else {
          final updated = AttendanceSession(
            id: session.id,
            subjectId: subjectId,
            date: date,
            isLecture: isLecture,
            isPresent: targetIsPresent,
          );
          await DatabaseService.saveAttendance(updated);
        }
      }
    } else {
      if (existingSessions.isEmpty) {
        final session = AttendanceSession(
          id: const Uuid().v4(),
          subjectId: subjectId,
          date: date,
          isLecture: isLecture,
          isPresent: targetIsPresent,
        );
        await DatabaseService.saveAttendance(session);
      } else {
        final session = existingSessions.first;
        if (session.isPresent == targetIsPresent) {
          await DatabaseService.deleteAttendance(session.id);
        } else {
          final updated = AttendanceSession(
            id: session.id,
            subjectId: subjectId,
            date: date,
            isLecture: isLecture,
            isPresent: targetIsPresent,
          );
          await DatabaseService.saveAttendance(updated);
        }
      }
    }
    notifyListeners();
  }

  /// Add an additional class session for subjects occurring more than once on the same day.
  Future<void> addExtraSession({
    required String subjectId,
    required DateTime date,
    required bool isLecture,
    required bool isPresent,
  }) async {
    final session = AttendanceSession(
      id: const Uuid().v4(),
      subjectId: subjectId,
      date: date,
      isLecture: isLecture,
      isPresent: isPresent,
    );
    await DatabaseService.saveAttendance(session);
    notifyListeners();
  }

  Future<void> markAttendance({
    required String subjectId,
    required DateTime date,
    required bool isLecture,
    required bool isPresent,
  }) async {
    await toggleAttendanceStatus(
      subjectId: subjectId,
      date: date,
      isLecture: isLecture,
      targetIsPresent: isPresent,
    );
  }

  Future<void> deleteAttendance(String sessionId) async {
    await DatabaseService.deleteAttendance(sessionId);
    notifyListeners();
  }

  /// Delete all sessions for a subject+date+type combination (for bulk reset).
  Future<void> resetAttendanceForDate(
      String subjectId, DateTime date, {bool? isLecture}) async {
    await DatabaseService.deleteAttendanceForDate(subjectId, date,
        isLecture: isLecture);
    notifyListeners();
  }

  /// Bulk mark ALL subjects for the selected date.
  Future<void> markAllForDate({
    required DateTime date,
    required bool isLecture,
    required bool isPresent,
  }) async {
    for (final subject in _activeSubjects) {
      if (isLecture && !subject.hasLectures) continue;
      if (!isLecture && !subject.hasLabs) continue;
      
      final existing = getAttendanceForDate(date)
          .where((s) => s.subjectId == subject.id && s.isLecture == isLecture)
          .toList();

      if (existing.isEmpty) {
        await DatabaseService.saveAttendance(AttendanceSession(
          id: const Uuid().v4(),
          subjectId: subject.id,
          date: date,
          isLecture: isLecture,
          isPresent: isPresent,
        ));
      } else {
        final updated = AttendanceSession(
          id: existing.first.id,
          subjectId: subject.id,
          date: date,
          isLecture: isLecture,
          isPresent: isPresent,
        );
        await DatabaseService.saveAttendance(updated);
      }
    }
    notifyListeners();
  }

  Future<void> resetAllForDate(DateTime date, {bool? isLecture}) async {
    for (final subject in _activeSubjects) {
      await DatabaseService.deleteAttendanceForDate(subject.id, date,
          isLecture: isLecture);
    }
    notifyListeners();
  }

  List<AttendanceSession> getAllAttendance() {
    final List<AttendanceSession> sessions = [];
    for (final subject in _activeSubjects) {
      sessions.addAll(DatabaseService.getAttendance(subject.id));
    }
    sessions.sort((a, b) => b.date.compareTo(a.date));
    return sessions;
  }

  Set<DateTime> getLoggedDates() {
    if (_activeSemester == null) return {};
    return DatabaseService.getLoggedDates(_activeSemester!.id);
  }

  // ── Analytics ──────────────────────────────────────────────────────────────

  /// Per-subject analytics with correct lecture/lab separation.
  SubjectAnalytics getSubjectAnalytics(String subjectId) {
    final subject = _activeSubjects.cast<Subject?>().firstWhere(
          (s) => s!.id == subjectId,
          orElse: () => null,
        );
    if (subject == null) {
      return AnalyticsEngine.calculate(
        lectureAttended: 0,
        lectureTotal: 0,
        labAttended: 0,
        labTotal: 0,
        hasLectures: true,
        hasLabs: false,
        thresholdPercent: _activeSemester?.attendanceThreshold ?? 75.0,
      );
    }

    final sessions = DatabaseService.getAttendance(subjectId);
    final lectureAttended =
        sessions.where((s) => s.isLecture && s.isPresent).length;
    final lectureTotal = sessions.where((s) => s.isLecture).length;
    final labAttended =
        sessions.where((s) => !s.isLecture && s.isPresent).length;
    final labTotal = sessions.where((s) => !s.isLecture).length;

    return AnalyticsEngine.calculate(
      lectureAttended: lectureAttended,
      lectureTotal: lectureTotal,
      labAttended: labAttended,
      labTotal: labTotal,
      hasLectures: subject.hasLectures,
      hasLabs: subject.hasLabs,
      thresholdPercent: _activeSemester?.attendanceThreshold ?? 75.0,
    );
  }

  /// Semester-level overall analytics: aggregate all lecture & lab sessions
  /// across all subjects, then apply the two-category formula.
  SubjectAnalytics getOverallAnalytics() {
    if (_activeSemester == null) {
      return AnalyticsEngine.calculate(
        lectureAttended: 0,
        lectureTotal: 0,
        labAttended: 0,
        labTotal: 0,
        hasLectures: true,
        hasLabs: false,
        thresholdPercent: 75.0,
      );
    }

    int lecAtt = 0, lecTotal = 0, labAtt = 0, labTotal = 0;
    bool hasAnyLectures = false, hasAnyLabs = false;

    for (final subject in _activeSubjects) {
      final sessions = DatabaseService.getAttendance(subject.id);
      if (subject.hasLectures) {
        hasAnyLectures = true;
        lecAtt += sessions.where((s) => s.isLecture && s.isPresent).length;
        lecTotal += sessions.where((s) => s.isLecture).length;
      }
      if (subject.hasLabs) {
        hasAnyLabs = true;
        labAtt += sessions.where((s) => !s.isLecture && s.isPresent).length;
        labTotal += sessions.where((s) => !s.isLecture).length;
      }
    }

    return AnalyticsEngine.calculate(
      lectureAttended: lecAtt,
      lectureTotal: lecTotal,
      labAttended: labAtt,
      labTotal: labTotal,
      hasLectures: hasAnyLectures,
      hasLabs: hasAnyLabs,
      thresholdPercent: _activeSemester!.attendanceThreshold,
    );
  }
}
