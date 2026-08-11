import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';

class SafeSkipsPage extends StatelessWidget {
  const SafeSkipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Safe Skips', style: theme.textTheme.titleLarge),
      ),
      body: Consumer<SemesterProvider>(
        builder: (context, provider, _) {
          final semester = provider.activeSemester;
          final subjects = provider.activeSubjects;

          if (semester == null) {
            return const Center(child: Text('No active semester.'));
          }

          final overall = provider.getOverallAnalytics();
          final threshold = semester.attendanceThreshold;

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
            children: [
              // ── Overall summary card ──
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Overall Safe Skips',
                            style: theme.textTheme.titleMedium),
                        Text('Required ${threshold.toInt()}%',
                            style: theme.textTheme.bodyMedium),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (!overall.isSafe)
                      _AtRiskBanner(toRecover: overall.overallToRecover)
                    else if (overall.isOnThinIce)
                      _ThinIceBanner()
                    else
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${overall.overallSafeSkips}',
                            style: theme.textTheme.displayLarge?.copyWith(
                                fontSize: 48, color: AppTheme.safeColor),
                          ),
                          const SizedBox(width: 8),
                          Text('safe skips',
                              style: theme.textTheme.bodyLarge),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Text('By Subject', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),

              // ── Per-subject safe skips ──
              ...subjects.map((sub) {
                final a = provider.getSubjectAnalytics(sub.id);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SubjectSkipsCard(
                    subjectName: sub.name,
                    hasLectures: sub.hasLectures,
                    hasLabs: sub.hasLabs,
                    analytics: a,
                    threshold: threshold,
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

class _SubjectSkipsCard extends StatelessWidget {
  final String subjectName;
  final bool hasLectures;
  final bool hasLabs;
  final dynamic analytics;
  final double threshold;

  const _SubjectSkipsCard({
    required this.subjectName,
    required this.hasLectures,
    required this.hasLabs,
    required this.analytics,
    required this.threshold,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(subjectName,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              if (!analytics.isSafe)
                _Chip(
                    label: '⚠ At Risk',
                    color: AppTheme.dangerColor)
              else if (analytics.isOnThinIce)
                _Chip(
                    label: '🧊 Thin Ice',
                    color: AppTheme.thinIceColor)
              else
                _Chip(
                    label: '✓ Safe',
                    color: AppTheme.safeColor),
            ],
          ),
          const SizedBox(height: 12),
          if (!analytics.isSafe) ...[
            Text(
                'Attend ${analytics.overallToRecover} more class(es) to recover',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppTheme.dangerColor)),
          ] else if (analytics.isOnThinIce) ...[
            Text(
                'You have 0 safe skips — next skip may drop below ${threshold.toInt()}%',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppTheme.thinIceColor)),
          ] else ...[
            Row(
              children: [
                if (hasLectures && analytics.lecture != null)
                  Expanded(
                    child: _SkipRow(
                      label: 'Lectures',
                      skips: analytics.lecture!.safeSkips,
                      thinIce: analytics.lecture!.isOnThinIce,
                    ),
                  ),
                if (hasLectures && hasLabs) const SizedBox(width: 12),
                if (hasLabs && analytics.lab != null)
                  Expanded(
                    child: _SkipRow(
                      label: 'Labs',
                      skips: analytics.lab!.safeSkips,
                      thinIce: analytics.lab!.isOnThinIce,
                    ),
                  ),
              ],
            ),
            if (hasLectures && hasLabs) ...[
              const SizedBox(height: 10),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.shield_rounded,
                      color: AppTheme.safeColor, size: 16),
                  const SizedBox(width: 6),
                  Text(
                      'Combined safe skips: ${analytics.overallSafeSkips}',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: AppTheme.safeColor, fontSize: 13)),
                ],
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SkipRow extends StatelessWidget {
  final String label;
  final int skips;
  final bool thinIce;
  const _SkipRow(
      {required this.label, required this.skips, required this.thinIce});

  @override
  Widget build(BuildContext context) {
    final color = thinIce ? AppTheme.thinIceColor : AppTheme.safeColor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 4),
        Text('$skips ${thinIce ? "⚠" : ""}',
            style: TextStyle(
                color: color, fontSize: 22, fontWeight: FontWeight.bold)),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(label,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }
}

class _AtRiskBanner extends StatelessWidget {
  final int toRecover;
  const _AtRiskBanner({required this.toRecover});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.warning_amber_rounded,
            color: AppTheme.dangerColor, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text('Attend $toRecover more class(es) to reach the threshold',
              style: const TextStyle(
                  color: AppTheme.dangerColor, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

class _ThinIceBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Icon(Icons.ac_unit_rounded, color: AppTheme.thinIceColor, size: 20),
        SizedBox(width: 8),
        Expanded(
          child: Text('On Thin Ice — 0 safe skips overall',
              style: TextStyle(
                  color: AppTheme.thinIceColor, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}
