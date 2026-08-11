class Semester {
  final String id;
  final String name;
  final double attendanceThreshold;

  const Semester({
    required this.id,
    required this.name,
    this.attendanceThreshold = 75.0,
  });

  Semester copyWith({String? name, double? attendanceThreshold}) {
    return Semester(
      id: id,
      name: name ?? this.name,
      attendanceThreshold: attendanceThreshold ?? this.attendanceThreshold,
    );
  }

  factory Semester.fromJson(Map<String, dynamic> json) {
    return Semester(
      id: json['id'] as String,
      name: json['name'] as String,
      attendanceThreshold:
          (json['attendanceThreshold'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'attendanceThreshold': attendanceThreshold,
      };
}

class Subject {
  final String id;
  final String semesterId;
  final String name;
  final bool hasLectures;
  final bool hasLabs;

  const Subject({
    required this.id,
    required this.semesterId,
    required this.name,
    this.hasLectures = true,
    this.hasLabs = false,
  });

  Subject copyWith({String? name, bool? hasLectures, bool? hasLabs}) {
    return Subject(
      id: id,
      semesterId: semesterId,
      name: name ?? this.name,
      hasLectures: hasLectures ?? this.hasLectures,
      hasLabs: hasLabs ?? this.hasLabs,
    );
  }

  factory Subject.fromJson(Map<String, dynamic> json) {
    return Subject(
      id: json['id'] as String,
      semesterId: json['semesterId'] as String,
      name: json['name'] as String,
      hasLectures: json['hasLectures'] as bool? ?? true,
      hasLabs: json['hasLabs'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'semesterId': semesterId,
        'name': name,
        'hasLectures': hasLectures,
        'hasLabs': hasLabs,
      };
}

class AttendanceSession {
  final String id;
  final String subjectId;
  final DateTime date;

  /// true = Lecture, false = Lab
  final bool isLecture;
  final bool isPresent;

  const AttendanceSession({
    required this.id,
    required this.subjectId,
    required this.date,
    this.isLecture = true,
    required this.isPresent,
  });

  factory AttendanceSession.fromJson(Map<String, dynamic> json) {
    return AttendanceSession(
      id: json['id'] as String,
      subjectId: json['subjectId'] as String,
      date: DateTime.parse(json['date'] as String),
      isLecture: json['isLecture'] as bool? ?? true,
      isPresent: json['isPresent'] as bool,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'date': date.toIso8601String(),
        'isLecture': isLecture,
        'isPresent': isPresent,
      };
}
