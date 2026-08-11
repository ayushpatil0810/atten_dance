import 'dart:math';

/// Stats for a single attendance category (lecture-only or lab-only).
class CategoryStat {
  final int total;
  final int attended;
  final double percentage;
  final int safeSkips;
  final int toRecover;
  final bool isSafe;

  /// True when the student is still above the threshold but has zero safe skips.
  final bool isOnThinIce;

  const CategoryStat({
    required this.total,
    required this.attended,
    required this.percentage,
    required this.safeSkips,
    required this.toRecover,
    required this.isSafe,
    required this.isOnThinIce,
  });
}

/// Full analytics for a subject (or the whole semester treated as one entity).
class SubjectAnalytics {
  /// Null when the subject/semester has no lectures.
  final CategoryStat? lecture;

  /// Null when the subject/semester has no labs.
  final CategoryStat? lab;

  /// Per spec §20: (lecPct + labPct) / 2  when both exist; single category pct otherwise.
  /// Returns 100.0 when no sessions exist yet.
  final double overallPercentage;

  /// Conservative safe skips = min(lectureSafeSkips, labSafeSkips).
  final int overallSafeSkips;

  /// Classes still needed to reach the threshold.
  final int overallToRecover;

  final bool isSafe;

  /// Above threshold but zero safe skips — one more skip is dangerous.
  final bool isOnThinIce;

  const SubjectAnalytics({
    this.lecture,
    this.lab,
    required this.overallPercentage,
    required this.overallSafeSkips,
    required this.overallToRecover,
    required this.isSafe,
    required this.isOnThinIce,
  });
}

class AnalyticsEngine {
  // ── Internal single-category calculation ──────────────────────────────────

  static CategoryStat _calcCategory(
      int attended, int total, double thresholdPct) {
    if (total == 0) {
      return const CategoryStat(
        total: 0,
        attended: 0,
        percentage: 100.0,
        safeSkips: 0,
        toRecover: 0,
        isSafe: true,
        isOnThinIce: false,
      );
    }

    final threshold = thresholdPct / 100.0;
    final percentage = (attended / total) * 100.0;
    final isSafe = percentage >= thresholdPct;
    int safeSkips = 0;
    int toRecover = 0;

    if (isSafe) {
      if (threshold > 0) {
        safeSkips = ((attended / threshold) - total).floor();
        if (safeSkips < 0) safeSkips = 0;
      } else {
        safeSkips = 999; // Effectively unlimited when threshold is 0
      }
    } else {
      if (threshold < 1.0) {
        toRecover =
            ((threshold * total - attended) / (1 - threshold)).ceil();
        if (toRecover < 0) toRecover = 0;
      } else {
        toRecover = 999; // 100% threshold & already missed → impossible
      }
    }

    final isOnThinIce = isSafe && safeSkips == 0;

    return CategoryStat(
      total: total,
      attended: attended,
      percentage: percentage,
      safeSkips: safeSkips,
      toRecover: toRecover,
      isSafe: isSafe,
      isOnThinIce: isOnThinIce,
    );
  }

  // ── Public API ─────────────────────────────────────────────────────────────

  /// Main calculation entry point.
  ///
  /// [hasLectures] / [hasLabs] indicate whether the subject/semester is
  /// configured with that category, regardless of whether any sessions exist.
  static SubjectAnalytics calculate({
    required int lectureAttended,
    required int lectureTotal,
    required int labAttended,
    required int labTotal,
    required bool hasLectures,
    required bool hasLabs,
    required double thresholdPercent,
  }) {
    CategoryStat? lectureStat;
    CategoryStat? labStat;

    if (hasLectures) {
      lectureStat =
          _calcCategory(lectureAttended, lectureTotal, thresholdPercent);
    }
    if (hasLabs) {
      labStat = _calcCategory(labAttended, labTotal, thresholdPercent);
    }

    // ── Overall percentage (per spec §20) ──
    double overallPercentage;
    if (lectureStat != null && labStat != null) {
      overallPercentage =
          (lectureStat.percentage + labStat.percentage) / 2.0;
    } else if (lectureStat != null) {
      overallPercentage = lectureStat.percentage;
    } else if (labStat != null) {
      overallPercentage = labStat.percentage;
    } else {
      overallPercentage = 100.0;
    }

    final isSafe = overallPercentage >= thresholdPercent;

    // ── Combined safe skips / recovery ──
    int overallSafeSkips;
    int overallToRecover;

    if (lectureStat != null && labStat != null) {
      overallSafeSkips =
          min(lectureStat.safeSkips, labStat.safeSkips);
      overallToRecover =
          max(lectureStat.toRecover, labStat.toRecover);
    } else if (lectureStat != null) {
      overallSafeSkips = lectureStat.safeSkips;
      overallToRecover = lectureStat.toRecover;
    } else if (labStat != null) {
      overallSafeSkips = labStat.safeSkips;
      overallToRecover = labStat.toRecover;
    } else {
      overallSafeSkips = 0;
      overallToRecover = 0;
    }

    final hasAnyData = lectureTotal > 0 || labTotal > 0;
    final isOnThinIce = isSafe && overallSafeSkips == 0 && hasAnyData;

    return SubjectAnalytics(
      lecture: lectureStat,
      lab: labStat,
      overallPercentage: overallPercentage,
      overallSafeSkips: overallSafeSkips,
      overallToRecover: overallToRecover,
      isSafe: isSafe,
      isOnThinIce: isOnThinIce,
    );
  }

  /// Generate recovery combinations for reaching [targetPct].
  ///
  /// Returns a sorted list of (lectures_to_attend, labs_to_attend, projected%)
  /// ordered by fewest total classes required.
  static List<RecoveryCombo> getRecoveryCombinations({
    required int lecAtt,
    required int lecTotal,
    required int labAtt,
    required int labTotal,
    required bool hasLectures,
    required bool hasLabs,
    required double targetPct,
    int maxCombinations = 5,
  }) {
    final results = <RecoveryCombo>[];

    if (!hasLectures && !hasLabs) return results;

    const maxSearch = 40;

    for (int l = 0; l <= (hasLectures ? maxSearch : 0); l++) {
      for (int b = 0; b <= (hasLabs ? maxSearch : 0); b++) {
        if (l == 0 && b == 0) continue;

        double overall;

        if (hasLectures && hasLabs) {
          final lecPct = ((lecAtt + l) / max(1, lecTotal + l)) * 100;
          final labPct = ((labAtt + b) / max(1, labTotal + b)) * 100;
          overall = (lecPct + labPct) / 2;
        } else if (hasLectures) {
          if (b > 0) continue;
          overall = ((lecAtt + l) / max(1, lecTotal + l)) * 100;
        } else {
          if (l > 0) continue;
          overall = ((labAtt + b) / max(1, labTotal + b)) * 100;
        }

        if (overall >= targetPct) {
          results.add(RecoveryCombo(lectures: l, labs: b, projectedPct: overall));
          if (results.length >= maxCombinations * 4) break;
        }
      }
      if (results.length >= maxCombinations * 4) break;
    }

    // Sort by total classes (fewer is better)
    results.sort((a, b) =>
        (a.lectures + a.labs) - (b.lectures + b.labs));

    // Deduplicate and take top N
    final seen = <String>{};
    final filtered = <RecoveryCombo>[];
    for (final r in results) {
      final key = '${r.lectures}:${r.labs}';
      if (seen.add(key)) {
        filtered.add(r);
        if (filtered.length >= maxCombinations) break;
      }
    }

    return filtered;
  }
}

class RecoveryCombo {
  final int lectures;
  final int labs;
  final double projectedPct;

  const RecoveryCombo({
    required this.lectures,
    required this.labs,
    required this.projectedPct,
  });
}
