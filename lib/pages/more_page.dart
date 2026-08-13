import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/animated_scale_button.dart';
import '../widgets/glass_card.dart';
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
        subtitle: 'Past attendance',
        page: const HistoryPage(),
      ),
      _MoreItem(
        icon: Icons.school_rounded,
        color: AppTheme.warningColor,
        title: 'Semesters',
        subtitle: 'Switch or edit',
        page: const SemesterManagementPage(),
      ),
      _MoreItem(
        icon: Icons.settings_rounded,
        color: AppTheme.textSecondary,
        title: 'Settings',
        subtitle: 'Theme & appearance',
        page: const SettingsPage(),
      ),
      _MoreItem(
        icon: Icons.ios_share_rounded,
        color: AppTheme.safeColor,
        title: 'Export',
        subtitle: 'Backup to JSON',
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
                GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: items.map((item) => _MoreTile(item: item)).toList(),
                ),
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

    return AnimatedScaleButton(
      onPressed: () {
        HapticFeedback.lightImpact();
        Navigator.push(
            context, MaterialPageRoute(builder: (_) => item.page));
      },
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            const Spacer(),
            Text(item.title, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 4),
            Text(item.subtitle, style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}
