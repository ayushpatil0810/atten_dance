import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../utils/analytics_engine.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';

class RecoveryPage extends StatefulWidget {
  const RecoveryPage({super.key});

  @override
  State<RecoveryPage> createState() => _RecoveryPageState();
}

class _RecoveryPageState extends State<RecoveryPage> {
  double _targetPct = 75.0;
  bool _targetInitialized = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Recovery Planner', style: theme.textTheme.titleLarge),
      ),
      body: Consumer<SemesterProvider>(
        builder: (context, provider, _) {
          final semester = provider.activeSemester;
          final subjects = provider.activeSubjects;

          if (semester == null) {
            return const Center(child: Text('No active semester.'));
          }

          // Init target to semester threshold on first load
          if (!_targetInitialized) {
            _targetPct = semester.attendanceThreshold;
            _targetInitialized = true;
          }

          final overall = provider.getOverallAnalytics();
          final threshold = semester.attendanceThreshold;

          // Gather overall lecture/lab totals for combination calc
          int lecAtt = 0, lecTotal = 0, labAtt = 0, labTotal = 0;
          bool hasAnyLec = false, hasAnyLab = false;
          for (final sub in subjects) {
            final sessions = provider.getAttendanceForSubject(sub.id);
            if (sub.hasLectures) {
              hasAnyLec = true;
              lecAtt += sessions.where((s) => s.isLecture && s.isPresent).length;
              lecTotal += sessions.where((s) => s.isLecture).length;
            }
            if (sub.hasLabs) {
              hasAnyLab = true;
              labAtt += sessions.where((s) => !s.isLecture && s.isPresent).length;
              labTotal += sessions.where((s) => !s.isLecture).length;
            }
          }

          final alreadyAbove = overall.overallPercentage >= _targetPct;

          final combos = alreadyAbove
              ? <RecoveryCombo>[]
              : AnalyticsEngine.getRecoveryCombinations(
                  lecAtt: lecAtt,
                  lecTotal: lecTotal,
                  labAtt: labAtt,
                  labTotal: labTotal,
                  hasLectures: hasAnyLec,
                  hasLabs: hasAnyLab,
                  targetPct: _targetPct,
                  maxCombinations: 5,
                );

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
            children: [
              // ── Current stats ──
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Current',
                                style: theme.textTheme.bodyMedium),
                            Text(
                              '${overall.overallPercentage.toStringAsFixed(1)}%',
                              style: theme.textTheme.displaySmall?.copyWith(
                                  color: overall.isSafe
                                      ? AppTheme.safeColor
                                      : AppTheme.dangerColor),
                            ),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Required',
                                style: theme.textTheme.bodyMedium),
                            Text('${threshold.toInt()}%',
                                style: theme.textTheme.displaySmall),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Target slider & presets
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Recovery Target',
                            style: theme.textTheme.titleMedium),
                        Text('${_targetPct.toInt()}%',
                            style: theme.textTheme.titleMedium?.copyWith(
                                color: AppTheme.primaryAccent,
                                fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [75, 80, 85, 90].map((t) {
                        final isSel = _targetPct.toInt() == t;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _targetPct = t.toDouble());
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 150),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: isSel
                                    ? AppTheme.primaryAccent
                                    : AppTheme.primaryAccent
                                        .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '$t%',
                                style: TextStyle(
                                  color: isSel
                                      ? Colors.white
                                      : AppTheme.primaryAccent,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    Slider(
                      value: _targetPct,
                      min: 50,
                      max: 100,
                      divisions: 50,
                      onChanged: (v) {
                        if (v.toInt() != _targetPct.toInt()) {
                          HapticFeedback.selectionClick();
                        }
                        setState(() => _targetPct = v);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Result ──
              if (alreadyAbove) ...[
                _TargetAchievedCard(
                    currentPct: overall.overallPercentage,
                    targetPct: _targetPct),
              ] else ...[
                _RecoveryOptions(
                  combos: combos,
                  hasLectures: hasAnyLec,
                  hasLabs: hasAnyLab,
                  targetPct: _targetPct,
                ),
                const SizedBox(height: 16),
                Text('Per Subject', style: theme.textTheme.titleLarge),
                const SizedBox(height: 12),
                ...subjects.map((sub) {
                  final a = provider.getSubjectAnalytics(sub.id);
                  if (a.isSafe) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _SubjectRecoveryCard(
                      name: sub.name,
                      analytics: a,
                      threshold: threshold,
                    ),
                  );
                }),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _TargetAchievedCard extends StatelessWidget {
  final double currentPct;
  final double targetPct;
  const _TargetAchievedCard(
      {required this.currentPct, required this.targetPct});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              color: AppTheme.safeColor, size: 40),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Target Achieved!', style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(
                  'Your attendance (${currentPct.toStringAsFixed(1)}%) is already above ${targetPct.toInt()}%.',
                  style: theme.textTheme.bodyMedium),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecoveryOptions extends StatelessWidget {
  final List<RecoveryCombo> combos;
  final bool hasLectures;
  final bool hasLabs;
  final double targetPct;

  const _RecoveryOptions({
    required this.combos,
    required this.hasLectures,
    required this.hasLabs,
    required this.targetPct,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recovery Options to reach ${targetPct.toInt()}%',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          if (combos.isEmpty) ...[
            Row(children: [
              const Icon(Icons.block, color: AppTheme.dangerColor, size: 18),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                'Recovery to ${targetPct.toInt()}% is not possible with the current attendance.',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppTheme.dangerColor),
              )),
            ]),
          ] else
            ...combos.asMap().entries.map((e) {
              final i = e.key;
              final combo = e.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryAccent.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Center(
                          child: Text('${i + 1}',
                              style: const TextStyle(
                                  color: AppTheme.primaryAccent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12))),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _comboLabel(combo, hasLectures, hasLabs),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                    Text(
                      '-> ${combo.projectedPct.toStringAsFixed(1)}%',
                      style: const TextStyle(
                          color: AppTheme.safeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  String _comboLabel(RecoveryCombo combo, bool hasL, bool hasB) {
    if (hasL && hasB) {
      if (combo.lectures > 0 && combo.labs > 0) {
        return 'Attend ${combo.lectures} lecture(s) + ${combo.labs} lab(s)';
      } else if (combo.lectures > 0) {
        return 'Attend ${combo.lectures} lecture(s) only';
      } else {
        return 'Attend ${combo.labs} lab(s) only';
      }
    } else if (hasL) {
      return 'Attend ${combo.lectures} lecture(s)';
    } else {
      return 'Attend ${combo.labs} lab(s)';
    }
  }
}

class _SubjectRecoveryCard extends StatelessWidget {
  final String name;
  final dynamic analytics;
  final double threshold;
  const _SubjectRecoveryCard(
      {required this.name, required this.analytics, required this.threshold});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name,
              style: theme.textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
          const SizedBox(height: 8),
          if (analytics.lecture != null && !analytics.lecture!.isSafe)
            Text(
                'Lectures: attend ${analytics.lecture!.toRecover} more',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppTheme.dangerColor)),
          if (analytics.lab != null && !analytics.lab!.isSafe)
            Text('Labs: attend ${analytics.lab!.toRecover} more',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppTheme.dangerColor)),
          if ((analytics.lecture == null || analytics.lecture!.isSafe) &&
              (analytics.lab == null || analytics.lab!.isSafe) &&
              !analytics.isSafe)
            Text(
                'Attend ${analytics.overallToRecover} more class(es)',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppTheme.dangerColor)),
        ],
      ),
    );
  }
}
