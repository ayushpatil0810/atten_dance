import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../utils/analytics_engine.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/animated_scale_button.dart';

class PredictorPage extends StatefulWidget {
  const PredictorPage({super.key});

  @override
  State<PredictorPage> createState() => _PredictorPageState();
}

class _PredictorPageState extends State<PredictorPage> {
  bool _subjectMode = false;

  // Overall mode
  int _overallLecAttend = 0;
  int _overallLecBunk = 0;
  int _overallLabAttend = 0;
  int _overallLabBunk = 0;

  // Subject mode: map subjectId → {lecAttend, lecBunk, labAttend, labBunk}
  final Map<String, Map<String, int>> _subjectDeltas = {};

  void _reset() {
    HapticFeedback.mediumImpact();
    setState(() {
      _overallLecAttend = 0;
      _overallLecBunk = 0;
      _overallLabAttend = 0;
      _overallLabBunk = 0;
      _subjectDeltas.clear();
    });
  }

  Map<String, int> _deltaFor(String subjectId) {
    return _subjectDeltas.putIfAbsent(subjectId, () => {
          'lecAttend': 0,
          'lecBunk': 0,
          'labAttend': 0,
          'labBunk': 0,
        });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Predictor', style: theme.textTheme.titleLarge),
        actions: [
          TextButton(
            onPressed: _reset,
            child: const Text('Reset',
                style: TextStyle(color: AppTheme.primaryAccent)),
          ),
        ],
      ),
      body: Consumer<SemesterProvider>(
        builder: (context, provider, _) {
          final semester = provider.activeSemester;
          final subjects = provider.activeSubjects;

          if (semester == null) {
            return const Center(child: Text('No active semester.'));
          }

          final overall = provider.getOverallAnalytics();

          // Compute predicted overall
          SubjectAnalytics projected;
          double predictedPct;

          if (!_subjectMode) {
            // Overall mode
            int lecAtt = 0, lecTotal = 0, labAtt = 0, labTotal = 0;
            bool hasL = false, hasB = false;
            for (final sub in subjects) {
              final sessions = provider.getAttendanceForSubject(sub.id);
              if (sub.hasLectures) {
                hasL = true;
                lecAtt += sessions.where((s) => s.isLecture && s.isPresent).length;
                lecTotal += sessions.where((s) => s.isLecture).length;
              }
              if (sub.hasLabs) {
                hasB = true;
                labAtt += sessions.where((s) => !s.isLecture && s.isPresent).length;
                labTotal += sessions.where((s) => !s.isLecture).length;
              }
            }
            projected = AnalyticsEngine.calculate(
              lectureAttended: lecAtt + _overallLecAttend,
              lectureTotal: lecTotal + _overallLecAttend + _overallLecBunk,
              labAttended: labAtt + _overallLabAttend,
              labTotal: labTotal + _overallLabAttend + _overallLabBunk,
              hasLectures: hasL,
              hasLabs: hasB,
              thresholdPercent: semester.attendanceThreshold,
            );
            predictedPct = projected.overallPercentage;
          } else {
            // Subject mode
            double totalPct = 0;
            int count = 0;
            for (final sub in subjects) {
              final delta = _deltaFor(sub.id);
              final sessions = provider.getAttendanceForSubject(sub.id);
              final lecAtt = sessions.where((s) => s.isLecture && s.isPresent).length;
              final lecTotal = sessions.where((s) => s.isLecture).length;
              final labAtt = sessions.where((s) => !s.isLecture && s.isPresent).length;
              final labTotal = sessions.where((s) => !s.isLecture).length;

              final a = AnalyticsEngine.calculate(
                lectureAttended: lecAtt + delta['lecAttend']!,
                lectureTotal: lecTotal + delta['lecAttend']! + delta['lecBunk']!,
                labAttended: labAtt + delta['labAttend']!,
                labTotal: labTotal + delta['labAttend']! + delta['labBunk']!,
                hasLectures: sub.hasLectures,
                hasLabs: sub.hasLabs,
                thresholdPercent: semester.attendanceThreshold,
              );
              totalPct += a.overallPercentage;
              count++;
            }
            predictedPct = count > 0 ? totalPct / count : 100.0;
            projected = overall;
          }

          final delta = predictedPct - overall.overallPercentage;
          final deltaStr =
              '${delta >= 0 ? '+' : ''}${delta.toStringAsFixed(1)}%';
          final deltaColor =
              delta >= 0 ? AppTheme.safeColor : AppTheme.dangerColor;

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
            children: [
              // ── Predicted result card ──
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
                            Text('Predicted',
                                style: theme.textTheme.bodyMedium),
                            Text('${predictedPct.toStringAsFixed(1)}%',
                                style: theme.textTheme.displaySmall?.copyWith(
                                    color: predictedPct >=
                                            semester.attendanceThreshold
                                        ? AppTheme.safeColor
                                        : AppTheme.dangerColor)),
                          ],
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text('Current',
                                style: theme.textTheme.bodyMedium),
                            Text(
                                '${overall.overallPercentage.toStringAsFixed(1)}%',
                                style: theme.textTheme.displaySmall),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 4),
                        decoration: BoxDecoration(
                          color: deltaColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(deltaStr,
                            style: TextStyle(
                                color: deltaColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 16)),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Mode toggle ──
              GlassCard(
                padding: const EdgeInsets.all(6),
                child: Row(
                  children: [
                    _ModeBtn(
                      label: 'Overall',
                      active: !_subjectMode,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _subjectMode = false);
                      },
                    ),
                    _ModeBtn(
                      label: 'Per Subject',
                      active: _subjectMode,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _subjectMode = true);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ── Controls ──
              if (!_subjectMode) ...[
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Quick Simulation Presets',
                              style: theme.textTheme.titleMedium),
                          const Icon(Icons.bolt_rounded,
                              color: AppTheme.warningColor, size: 18),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _PresetChip(
                            label: '+1 Class',
                            color: AppTheme.safeColor,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _overallLecAttend += 1);
                            },
                          ),
                          _PresetChip(
                            label: '+3 Classes',
                            color: AppTheme.safeColor,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _overallLecAttend += 3);
                            },
                          ),
                          _PresetChip(
                            label: '+5 Classes',
                            color: AppTheme.safeColor,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _overallLecAttend += 5);
                            },
                          ),
                          _PresetChip(
                            label: 'Skip 1',
                            color: AppTheme.dangerColor,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _overallLecBunk += 1);
                            },
                          ),
                          _PresetChip(
                            label: 'Skip 3',
                            color: AppTheme.dangerColor,
                            onTap: () {
                              HapticFeedback.lightImpact();
                              setState(() => _overallLecBunk += 3);
                            },
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Text('Lectures', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      _Stepper(
                          label: 'Attend',
                          value: _overallLecAttend,
                          color: AppTheme.safeColor,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            setState(() => _overallLecAttend = v);
                          }),
                      _Stepper(
                          label: 'Skip',
                          value: _overallLecBunk,
                          color: AppTheme.dangerColor,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            setState(() => _overallLecBunk = v);
                          }),
                      const SizedBox(height: 8),
                      Text('Labs', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 8),
                      _Stepper(
                          label: 'Attend',
                          value: _overallLabAttend,
                          color: AppTheme.safeColor,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            setState(() => _overallLabAttend = v);
                          }),
                      _Stepper(
                          label: 'Skip',
                          value: _overallLabBunk,
                          color: AppTheme.dangerColor,
                          onChanged: (v) {
                            HapticFeedback.selectionClick();
                            setState(() => _overallLabBunk = v);
                          }),
                    ],
                  ),
                ),
              ] else ...[
                ...subjects.map((sub) {
                  final deltaMap = _deltaFor(sub.id);
                  final base = provider.getSubjectAnalytics(sub.id);
                  final sessions = provider.getAttendanceForSubject(sub.id);
                  final lecAtt = sessions.where((s) => s.isLecture && s.isPresent).length;
                  final lecTotal = sessions.where((s) => s.isLecture).length;
                  final labAtt = sessions.where((s) => !s.isLecture && s.isPresent).length;
                  final labTotal = sessions.where((s) => !s.isLecture).length;

                  final projA = AnalyticsEngine.calculate(
                    lectureAttended: lecAtt + deltaMap['lecAttend']!,
                    lectureTotal: lecTotal + deltaMap['lecAttend']! + deltaMap['lecBunk']!,
                    labAttended: labAtt + deltaMap['labAttend']!,
                    labTotal: labTotal + deltaMap['labAttend']! + deltaMap['labBunk']!,
                    hasLectures: sub.hasLectures,
                    hasLabs: sub.hasLabs,
                    thresholdPercent: semester.attendanceThreshold,
                  );

                  final subDelta = projA.overallPercentage - base.overallPercentage;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(sub.name,
                                    style: theme.textTheme.titleMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                      '${projA.overallPercentage.toStringAsFixed(1)}%',
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                              color: projA.isSafe
                                                  ? AppTheme.safeColor
                                                  : AppTheme.dangerColor)),
                                  Text(
                                      '${subDelta >= 0 ? '+' : ''}${subDelta.toStringAsFixed(1)}%',
                                      style: TextStyle(
                                          color: subDelta >= 0
                                              ? AppTheme.safeColor
                                              : AppTheme.dangerColor,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text('Current: ${base.overallPercentage.toStringAsFixed(1)}%',
                              style: theme.textTheme.bodyMedium),
                          const SizedBox(height: 8),
                          if (sub.hasLectures)
                            Row(children: [
                              Expanded(
                                  child: _Stepper(
                                      label: '+ Lecture',
                                      value: deltaMap['lecAttend']!,
                                      color: AppTheme.safeColor,
                                      onChanged: (v) {
                                        HapticFeedback.selectionClick();
                                        setState(() => deltaMap['lecAttend'] = v);
                                      })),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: _Stepper(
                                      label: '- Lecture',
                                      value: deltaMap['lecBunk']!,
                                      color: AppTheme.dangerColor,
                                      onChanged: (v) {
                                        HapticFeedback.selectionClick();
                                        setState(() => deltaMap['lecBunk'] = v);
                                      })),
                            ]),
                          if (sub.hasLabs) ...[
                            const SizedBox(height: 4),
                            Row(children: [
                              Expanded(
                                  child: _Stepper(
                                      label: '+ Lab',
                                      value: deltaMap['labAttend']!,
                                      color: AppTheme.safeColor,
                                      onChanged: (v) {
                                        HapticFeedback.selectionClick();
                                        setState(() => deltaMap['labAttend'] = v);
                                      })),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: _Stepper(
                                      label: '- Lab',
                                      value: deltaMap['labBunk']!,
                                      color: AppTheme.dangerColor,
                                      onChanged: (v) {
                                        HapticFeedback.selectionClick();
                                        setState(() => deltaMap['labBunk'] = v);
                                      })),
                            ]),
                          ],
                        ],
                      ),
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

class _ModeBtn extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _ModeBtn(
      {required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? AppTheme.primaryAccent
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(label,
              style: TextStyle(
                  color: active ? Colors.white : AppTheme.textSecondary,
                  fontWeight: FontWeight.w600,
                  fontSize: 13),
              textAlign: TextAlign.center),
        ),
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final ValueChanged<int> onChanged;
  const _Stepper(
      {required this.label,
      required this.value,
      required this.color,
      required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary)),
        Row(children: [
          GestureDetector(
            onTap: value > 0 ? () => onChanged(value - 1) : null,
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.remove,
                  size: 16,
                  color: value > 0
                      ? AppTheme.textSecondary
                      : AppTheme.textSecondary.withValues(alpha: 0.3)),
            ),
          ),
          SizedBox(
            width: 36,
            child: Text('$value',
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color)),
          ),
          GestureDetector(
            onTap: () => onChanged(value + 1),
            child: Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.add, size: 16, color: color),
            ),
          ),
        ]),
      ],
    );
  }
}

class _PresetChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _PresetChip({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScaleButton(
      onPressed: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

