import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../ui/theme.dart';
import '../widgets/animated_scale_button.dart';
import 'analytics_page.dart';
import 'safe_skips_page.dart';
import 'recovery_page.dart';
import 'predictor_page.dart';

class InsightsPage extends StatelessWidget {
  const InsightsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final items = [
      _InsightItem(
        icon: Icons.bar_chart_rounded,
        color: AppTheme.primaryAccent,
        title: 'Analytics',
        subtitle: 'Subject breakdown, trends & details',
        page: const AnalyticsPage(),
      ),
      _InsightItem(
        icon: Icons.skip_next_rounded,
        color: AppTheme.safeColor,
        title: 'Safe Skips',
        subtitle: 'How many classes can you miss?',
        page: const SafeSkipsPage(),
      ),
      _InsightItem(
        icon: Icons.healing_rounded,
        color: AppTheme.dangerColor,
        title: 'Recovery Planner',
        subtitle: 'How many classes must you attend?',
        page: const RecoveryPage(),
      ),
      _InsightItem(
        icon: Icons.batch_prediction_rounded,
        color: AppTheme.warningColor,
        title: 'Predictor',
        subtitle: 'What-if attendance simulator',
        page: const PredictorPage(),
      ),
    ];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Insights', style: theme.textTheme.displaySmall),
                const SizedBox(height: 8),
                Text('Understand your attendance better',
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 28),
                ...items.map((item) => _InsightTile(item: item)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InsightItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget page;
  const _InsightItem(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.page});
}

class _InsightTile extends StatelessWidget {
  final _InsightItem item;
  const _InsightTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark ? AppTheme.cardColor : AppTheme.lightCard;
    final border = isDark ? AppTheme.cardBorder : AppTheme.lightCardBorder;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: AnimatedScaleButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          Navigator.push(
              context, MaterialPageRoute(builder: (_) => item.page));
        },
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(item.icon, color: item.color),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.title, style: theme.textTheme.titleMedium),
                    const SizedBox(height: 2),
                    Text(item.subtitle, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right,
                  color: AppTheme.textSecondary, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
