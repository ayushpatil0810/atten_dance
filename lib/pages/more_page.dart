import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/animated_scale_button.dart';
import 'history_page.dart';
import 'semester_management_page.dart';
import 'settings_page.dart';
import 'export_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final items = [
      _MoreItem(
        icon: Icons.history_rounded,
        color: AppTheme.primaryAccent,
        title: 'History',
        subtitle: 'View and manage past attendance',
        page: const HistoryPage(),
      ),
      _MoreItem(
        icon: Icons.school_rounded,
        color: AppTheme.warningColor,
        title: 'Semesters',
        subtitle: 'Switch, edit or create semesters',
        page: const SemesterManagementPage(),
      ),
      _MoreItem(
        icon: Icons.settings_rounded,
        color: AppTheme.textSecondary,
        title: 'Settings',
        subtitle: 'Theme, appearance',
        page: const SettingsPage(),
      ),
      _MoreItem(
        icon: Icons.ios_share_rounded,
        color: AppTheme.safeColor,
        title: 'Export Data',
        subtitle: 'Backup your attendance as JSON',
        page: const ExportPage(),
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
                Text('More', style: theme.textTheme.displaySmall),
                const SizedBox(height: 8),
                Consumer<SemesterProvider>(
                  builder: (_, provider, child) => Text(
                    provider.activeSemester?.name ?? 'No active semester',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: AppTheme.primaryAccent),
                  ),
                ),
                const SizedBox(height: 28),
                ...items.map((item) => _MoreTile(item: item)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MoreItem {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final Widget page;
  const _MoreItem(
      {required this.icon,
      required this.color,
      required this.title,
      required this.subtitle,
      required this.page});
}

class _MoreTile extends StatelessWidget {
  final _MoreItem item;
  const _MoreTile({required this.item});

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
