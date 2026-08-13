import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_animate/flutter_animate.dart';

class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Analytics', style: theme.textTheme.titleLarge),
      ),
      body: Consumer<SemesterProvider>(
        builder: (context, provider, _) {
          final semester = provider.activeSemester;
          final subjects = provider.activeSubjects;

          if (semester == null) {
            return const Center(child: Text('No active semester.'));
          }

          final overall = provider.getOverallAnalytics();

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
            children: [
              // ── Overall summary ──
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Semester Overall',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    _BigPercent(
                        pct: overall.overallPercentage,
                        threshold: semester.attendanceThreshold),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        if (overall.lecture != null)
                          Expanded(
                              child: _CategoryBlock(
                                  label: 'Lectures',
                                  stat: overall.lecture!,
                                  threshold: semester.attendanceThreshold)),
                        if (overall.lecture != null && overall.lab != null)
                          const SizedBox(width: 12),
                        if (overall.lab != null)
                          Expanded(
                              child: _CategoryBlock(
                                  label: 'Labs',
                                  stat: overall.lab!,
                                  threshold: semester.attendanceThreshold)),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              
              if (subjects.isNotEmpty) ...[
                Text('Subject Performance', style: theme.textTheme.titleLarge),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
                  child: SizedBox(
                    height: 200,
                    child: BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: 100,
                        barTouchData: BarTouchData(enabled: false),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                if (value.toInt() >= 0 && value.toInt() < subjects.length) {
                                  final name = subjects[value.toInt()].name;
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8.0),
                                    child: Text(
                                      name.length > 3 ? name.substring(0, 3).toUpperCase() : name.toUpperCase(),
                                      style: const TextStyle(
                                        color: AppTheme.textSecondary,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                if (value % 25 == 0) {
                                  return Text(
                                    '${value.toInt()}',
                                    style: const TextStyle(
                                      color: AppTheme.textSecondary,
                                      fontSize: 10,
                                    ),
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                          ),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 25,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: AppTheme.cardBorder.withValues(alpha: 0.5),
                            strokeWidth: 1,
                            dashArray: [5, 5],
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: subjects.asMap().entries.map((e) {
                          final i = e.key;
                          final sub = e.value;
                          final a = provider.getSubjectAnalytics(sub.id);
                          final color = a.isSafe ? AppTheme.safeColor : AppTheme.dangerColor;
                          return BarChartGroupData(
                            x: i,
                            barRods: [
                              BarChartRodData(
                                toY: a.overallPercentage,
                                color: color,
                                width: 16,
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: 100,
                                  color: AppTheme.cardBorder.withValues(alpha: 0.3),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ).animate().scale(duration: 600.ms, curve: Curves.easeOutBack),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              Text('Detailed Breakdown', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),

              // ── Per-subject analytics ──
              ...subjects.map((sub) {
                final a = provider.getSubjectAnalytics(sub.id);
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
                            _StatusBadge(analytics: a),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Progress bar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: a.overallPercentage / 100,
                            minHeight: 6,
                            backgroundColor: AppTheme.textSecondary
                                .withValues(alpha: 0.15),
                            valueColor: AlwaysStoppedAnimation(
                                a.isSafe
                                    ? AppTheme.safeColor
                                    : AppTheme.dangerColor),
                          ),
                        ),
                        const SizedBox(height: 12),
                        // Lecture & Lab breakdown
                        Row(
                          children: [
                            if (a.lecture != null)
                              Expanded(
                                  child: _SubStat(
                                      label: 'Lectures',
                                      attended: a.lecture!.attended,
                                      total: a.lecture!.total,
                                      pct: a.lecture!.percentage,
                                      threshold:
                                          semester.attendanceThreshold)),
                            if (a.lecture != null && a.lab != null)
                              const SizedBox(width: 12),
                            if (a.lab != null)
                              Expanded(
                                  child: _SubStat(
                                      label: 'Labs',
                                      attended: a.lab!.attended,
                                      total: a.lab!.total,
                                      pct: a.lab!.percentage,
                                      threshold:
                                          semester.attendanceThreshold)),
                          ],
                        ),
                        const Divider(height: 20),
                        // Safe skips / recovery
                        if (a.isSafe)
                          Row(
                            children: [
                              const Icon(Icons.check_circle_rounded,
                                  color: AppTheme.safeColor, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                  a.isOnThinIce
                                      ? 'On Thin Ice — 0 safe skips'
                                      : '${a.overallSafeSkips} safe skips remaining',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                      color: a.isOnThinIce
                                          ? AppTheme.thinIceColor
                                          : AppTheme.safeColor)),
                            ],
                          )
                        else
                          Row(
                            children: [
                              const Icon(Icons.warning_amber_rounded,
                                  color: AppTheme.dangerColor, size: 16),
                              const SizedBox(width: 6),
                              Text(
                                  'Attend ${a.overallToRecover} more class(es)',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                      color: AppTheme.dangerColor)),
                            ],
                          ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

// ── Helpers ───────────────────────────────────────────────────────────────────

class _BigPercent extends StatelessWidget {
  final double pct;
  final double threshold;
  const _BigPercent({required this.pct, required this.threshold});

  @override
  Widget build(BuildContext context) {
    final color = pct >= threshold ? AppTheme.safeColor : AppTheme.dangerColor;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(pct.toStringAsFixed(1),
            style: Theme.of(context)
                .textTheme
                .displayLarge
                ?.copyWith(fontSize: 44, color: color)),
        Text('%',
            style: const TextStyle(
                color: AppTheme.textSecondary, fontSize: 20)),
      ],
    );
  }
}

class _CategoryBlock extends StatelessWidget {
  final String label;
  final dynamic stat;
  final double threshold;
  const _CategoryBlock(
      {required this.label, required this.stat, required this.threshold});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color =
        stat.percentage >= threshold ? AppTheme.safeColor : AppTheme.dangerColor;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11)),
          const SizedBox(height: 4),
          Text('${stat.percentage.toStringAsFixed(1)}%',
              style: theme.textTheme.titleMedium?.copyWith(color: color)),
          Text('${stat.attended}/${stat.total}',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}

class _SubStat extends StatelessWidget {
  final String label;
  final int attended;
  final int total;
  final double pct;
  final double threshold;
  const _SubStat(
      {required this.label,
      required this.attended,
      required this.total,
      required this.pct,
      required this.threshold});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color =
        pct >= threshold ? AppTheme.safeColor : AppTheme.dangerColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 11)),
        const SizedBox(height: 2),
        Text('$attended/$total',
            style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12)),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(3),
          child: LinearProgressIndicator(
            value: total == 0 ? 1.0 : attended / total,
            minHeight: 4,
            backgroundColor: color.withValues(alpha: 0.15),
            valueColor: AlwaysStoppedAnimation(color),
          ),
        ),
        const SizedBox(height: 2),
        Text('${pct.toStringAsFixed(1)}%',
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final dynamic analytics;
  const _StatusBadge({required this.analytics});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;
    if (!analytics.isSafe) {
      color = AppTheme.dangerColor;
      text = 'At Risk';
    } else if (analytics.isOnThinIce) {
      color = AppTheme.thinIceColor;
      text = 'Thin Ice';
    } else {
      color = AppTheme.safeColor;
      text = 'Safe';
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}
