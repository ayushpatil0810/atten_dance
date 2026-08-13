import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/add_subject_bottom_sheet.dart';
import '../widgets/animated_scale_button.dart';
import 'create_semester_page.dart';
import 'semester_management_page.dart';
import 'home_navigation.dart';
import 'safe_skips_page.dart';
import 'recovery_page.dart';
import 'predictor_page.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: Consumer<SemesterProvider>(
          builder: (context, provider, _) {
            final semester = provider.activeSemester;
            final subjects = provider.activeSubjects;

            if (semester == null) {
              return _EmptyState(isDark: isDark);
            }

            final overall = provider.getOverallAnalytics();
            int totalSafeSkips = 0;
            int subjectsAtRisk = 0;
            int subjectsOnThinIce = 0;

            for (final sub in subjects) {
              final a = provider.getSubjectAnalytics(sub.id);
              if (!a.isSafe) {
                subjectsAtRisk++;
              } else if (a.isOnThinIce) {
                subjectsOnThinIce++;
              } else {
                totalSafeSkips += a.overallSafeSkips;
              }
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Dashboard',
                                    style: theme.textTheme.displaySmall),
                                const SizedBox(height: 4),
                                GestureDetector(
                                  onTap: () {
                                    HapticFeedback.selectionClick();
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (_) =>
                                                const SemesterManagementPage()));
                                  },
                                  child: Row(
                                    children: [
                                      Text(
                                        semester.name,
                                        style: theme.textTheme.bodyLarge
                                            ?.copyWith(
                                                color: AppTheme.primaryAccent,
                                                fontWeight: FontWeight.w600),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.expand_more,
                                          color: AppTheme.primaryAccent,
                                          size: 18),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: const Icon(Icons.add,
                                  color: AppTheme.primaryAccent),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                showModalBottomSheet(
                                  context: context,
                                  isScrollControlled: true,
                                  backgroundColor: Colors.transparent,
                                  builder: (_) => const AddSubjectBottomSheet(),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        // ── Overall Attendance Card ──
                        _OverallCard(
                                overall: overall,
                                threshold: semester.attendanceThreshold)
                            .animate()
                            .fadeIn(duration: 600.ms, curve: Curves.easeOutQuad)
                            .slideY(begin: 0.1, end: 0),
                        const SizedBox(height: 16),

                        // ── Stats row ──
                        Row(
                          children: [
                            Expanded(
                              child: _StatMini(
                                label: 'Safe Skips',
                                value: '$totalSafeSkips',
                                color: AppTheme.safeColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatMini(
                                label: 'Thin Ice',
                                value: '$subjectsOnThinIce',
                                color: AppTheme.thinIceColor,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _StatMini(
                                label: 'At Risk',
                                value: '$subjectsAtRisk',
                                color: subjectsAtRisk > 0
                                    ? AppTheme.dangerColor
                                    : theme.textTheme.bodyMedium!.color!,
                              ),
                            ),
                          ],
                        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1),
                        const SizedBox(height: 16),

                        // ── Quick Log Today Action Card ──
                        AnimatedScaleButton(
                          onPressed: () {
                            HapticFeedback.lightImpact();
                            context
                                .findAncestorStateOfType<HomeNavigationState>()
                                ?.navigateToLog();
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 18, vertical: 14),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryAccent,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: AppTheme.primaryAccent
                                      .withValues(alpha: 0.3),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.edit_calendar_rounded,
                                        color: Colors.white, size: 20),
                                    SizedBox(width: 12),
                                    Text(
                                      "Log Today's Classes",
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15),
                                    ),
                                  ],
                                ),
                                Icon(Icons.arrow_forward_rounded,
                                    color: Colors.white, size: 18),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // ── Quick Insights Shortcut Bar ──
                        Row(
                          children: [
                            Expanded(
                              child: _ShortcutChip(
                                icon: Icons.skip_next_rounded,
                                label: 'Safe Skips',
                                color: AppTheme.safeColor,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const SafeSkipsPage()));
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ShortcutChip(
                                icon: Icons.healing_rounded,
                                label: 'Recovery',
                                color: AppTheme.dangerColor,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const RecoveryPage()));
                                },
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _ShortcutChip(
                                icon: Icons.batch_prediction_rounded,
                                label: 'Predictor',
                                color: AppTheme.warningColor,
                                onTap: () {
                                  HapticFeedback.lightImpact();
                                  Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                          builder: (_) =>
                                              const PredictorPage()));
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),

                        Text('Subjects', style: theme.textTheme.titleLarge),
                        const SizedBox(height: 12),
                      ],
                    ),
                  ),
                ),

                // ── Subject list ──
                if (subjects.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(40),
                      child: Center(
                        child: Text('No subjects yet — tap + to add one.',
                            style: theme.textTheme.bodyMedium,
                            textAlign: TextAlign.center),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(24, 0, 24, 100),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate(
                        (context, i) {
                          final sub = subjects[i];
                          final a = provider.getSubjectAnalytics(sub.id);
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _SubjectCard(subject: sub, analytics: a,
                                threshold: semester.attendanceThreshold),
                          ).animate(delay: (100 * i).ms).fadeIn().slideX(begin: 0.05);
                        },
                        childCount: subjects.length,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  final bool isDark;
  const _EmptyState({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.school_rounded,
                size: 72,
                color: AppTheme.primaryAccent.withValues(alpha: 0.6)),
            const SizedBox(height: 24),
            Text('No Semester Yet',
                style: theme.textTheme.displaySmall,
                textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
                'Create your first semester to start\ntracking attendance.',
                style: theme.textTheme.bodyLarge
                    ?.copyWith(color: AppTheme.textSecondary),
                textAlign: TextAlign.center),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: AnimatedScaleButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const CreateSemesterPage()));
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.primaryAccent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.add, color: Colors.white),
                      SizedBox(width: 8),
                      Text('Create Semester',
                          style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: AnimatedScaleButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (_) => const SemesterManagementPage()));
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.primaryAccent),
                  ),
                  alignment: Alignment.center,
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.download_rounded,
                          color: AppTheme.primaryAccent),
                      SizedBox(width: 8),
                      Text('Import From Friend',
                          style: TextStyle(
                              color: AppTheme.primaryAccent,
                              fontSize: 16,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OverallCard extends StatelessWidget {
  final dynamic overall;
  final double threshold;
  const _OverallCard({required this.overall, required this.threshold});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (!overall.isSafe) {
      statusColor = AppTheme.dangerColor;
      statusText = 'At Risk';
      statusIcon = Icons.warning_amber_rounded;
    } else if (overall.isOnThinIce) {
      statusColor = AppTheme.thinIceColor;
      statusText = 'On Thin Ice';
      statusIcon = Icons.ac_unit_rounded;
    } else {
      statusColor = AppTheme.safeColor;
      statusText = 'Safe';
      statusIcon = Icons.check_circle_rounded;
    }

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Overall Attendance', style: theme.textTheme.titleMedium),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    Icon(statusIcon, color: statusColor, size: 14),
                    const SizedBox(width: 4),
                    Text(statusText,
                        style: TextStyle(
                            color: statusColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 13)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: 180,
            child: Stack(
              children: [
                PieChart(
                  PieChartData(
                    startDegreeOffset: 270,
                    sectionsSpace: 0,
                    centerSpaceRadius: 65,
                    sections: [
                      PieChartSectionData(
                        value: overall.overallPercentage,
                        color: statusColor,
                        radius: 16,
                        showTitle: false,
                        badgeWidget: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: statusColor, width: 4),
                          ),
                        ),
                        badgePositionPercentageOffset: 1,
                      ),
                      PieChartSectionData(
                        value: (100.0 - overall.overallPercentage).clamp(0.0, 100.0),
                        color: statusColor.withValues(alpha: 0.1),
                        radius: 16,
                        showTitle: false,
                      ),
                    ],
                  ),
                ).animate().scale(duration: 800.ms, curve: Curves.easeOutBack),
                Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        overall.overallPercentage.toStringAsFixed(1),
                        style: theme.textTheme.displayLarge?.copyWith(
                          fontSize: 42,
                          color: statusColor,
                        ),
                      ).animate().fadeIn(delay: 300.ms),
                      Text('PERCENT',
                          style: theme.textTheme.labelSmall?.copyWith(
                              letterSpacing: 2, color: AppTheme.textSecondary)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text('Required Minimum: ${threshold.toInt()}%',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                )),
          ),
        ],
      ),
    );
  }
}

class _StatMini extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatMini(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(fontSize: 11),
              maxLines: 1),
          const SizedBox(height: 6),
          Text(value,
              style: theme.textTheme.titleLarge?.copyWith(color: color)),
        ],
      ),
    );
  }
}

class _SubjectCard extends StatelessWidget {
  final dynamic subject;
  final dynamic analytics;
  final double threshold;
  const _SubjectCard(
      {required this.subject, required this.analytics, required this.threshold});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color statusColor;
    String statusText;

    if (!analytics.isSafe) {
      statusColor = AppTheme.dangerColor;
      statusText = '${analytics.overallToRecover} to recover';
    } else if (analytics.isOnThinIce) {
      statusColor = AppTheme.thinIceColor;
      statusText = 'On Thin Ice';
    } else {
      statusColor = AppTheme.safeColor;
      statusText = '${analytics.overallSafeSkips} safe skips';
    }

    final pct = analytics.overallPercentage;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(subject.name,
                        style: theme.textTheme.titleMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (subject.hasLectures) 'Lecture',
                        if (subject.hasLabs) 'Lab'
                      ].join(' & '),
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('${pct.toStringAsFixed(1)}%',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: statusColor)),
                  const SizedBox(height: 2),
                  Text(statusText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                          color: statusColor, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct / 100,
              backgroundColor: statusColor.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation(statusColor),
              minHeight: 5,
            ),
          ),
          if (subject.hasLectures && subject.hasLabs &&
              analytics.lecture != null && analytics.lab != null) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                _CategoryPill(
                    label: 'L',
                    pct: analytics.lecture!.percentage,
                    threshold: threshold),
                const SizedBox(width: 8),
                _CategoryPill(
                    label: 'Lab',
                    pct: analytics.lab!.percentage,
                    threshold: threshold),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  final String label;
  final double pct;
  final double threshold;
  const _CategoryPill(
      {required this.label, required this.pct, required this.threshold});

  @override
  Widget build(BuildContext context) {
    final color = pct >= threshold ? AppTheme.safeColor : AppTheme.dangerColor;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        '$label ${pct.toStringAsFixed(0)}%',
        style: TextStyle(
            color: color, fontSize: 11, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ShortcutChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _ShortcutChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedScaleButton(
      onPressed: onTap,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

