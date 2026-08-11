import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('History', style: theme.textTheme.titleLarge),
      ),
      body: Consumer<SemesterProvider>(
        builder: (context, provider, _) {
          final sessions = provider.getAllAttendance();
          final subjects = provider.activeSubjects;

          if (sessions.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history_rounded,
                      size: 64,
                      color: AppTheme.textSecondary.withValues(alpha: 0.4)),
                  const SizedBox(height: 16),
                  Text('No attendance recorded yet.',
                      style: theme.textTheme.bodyLarge),
                  const SizedBox(height: 8),
                  Text('Start logging on the Log tab.',
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            );
          }

          // Build a subject lookup map (safe — won't crash if subject deleted)
          final subjectMap = {for (final s in subjects) s.id: s};

          // Group sessions by date
          final grouped = <DateTime, List<dynamic>>{};
          for (final s in sessions) {
            final day =
                DateTime(s.date.year, s.date.month, s.date.day);
            grouped.putIfAbsent(day, () => []).add(s);
          }
          final days = grouped.keys.toList()
            ..sort((a, b) => b.compareTo(a));

          return ListView.builder(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
            itemCount: days.length,
            itemBuilder: (context, i) {
              final day = days[i];
              final daySessions = grouped[day]!;
              final attended = daySessions.where((s) => s.isPresent).length;
              final bunked = daySessions.where((s) => !s.isPresent).length;

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(_dateLabel(day),
                            style: theme.textTheme.titleMedium),
                        Text('$attended P · $bunked B',
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    GlassCard(
                      padding: const EdgeInsets.all(0),
                      child: Column(
                        children: daySessions.asMap().entries.map((entry) {
                          final idx = entry.key;
                          final session = entry.value;
                          final subject = subjectMap[session.subjectId];
                          final subName = subject?.name ?? 'Deleted Subject';
                          final typeStr =
                              session.isLecture ? 'Lecture' : 'Lab';
                          final isLast =
                              idx == daySessions.length - 1;

                          return Dismissible(
                            key: Key(session.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              decoration: BoxDecoration(
                                color: AppTheme.dangerColor,
                                borderRadius: isLast
                                    ? const BorderRadius.only(
                                        bottomLeft: Radius.circular(20),
                                        bottomRight: Radius.circular(20))
                                    : null,
                              ),
                              child: const Icon(Icons.delete_rounded,
                                  color: Colors.white),
                            ),
                            onDismissed: (_) {
                              HapticFeedback.mediumImpact();
                              provider.deleteAttendance(session.id);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Deleted $subName ($typeStr)'),
                                  action: SnackBarAction(
                                    label: 'Undo',
                                    textColor: AppTheme.primaryAccent,
                                    onPressed: () {
                                      provider.markAttendance(
                                        subjectId: session.subjectId,
                                        date: session.date,
                                        isLecture: session.isLecture,
                                        isPresent: session.isPresent,
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                              child: Row(
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: session.isPresent
                                          ? AppTheme.safeColor
                                          : AppTheme.dangerColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(subName,
                                            style: theme.textTheme.bodyLarge,
                                            maxLines: 1,
                                            overflow:
                                                TextOverflow.ellipsis),
                                        Text(typeStr,
                                            style:
                                                theme.textTheme.bodyMedium
                                                    ?.copyWith(
                                                        fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: (session.isPresent
                                              ? AppTheme.safeColor
                                              : AppTheme.dangerColor)
                                          .withValues(alpha: 0.15),
                                      borderRadius:
                                          BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      session.isPresent
                                          ? 'Present'
                                          : 'Bunked',
                                      style: TextStyle(
                                        color: session.isPresent
                                            ? AppTheme.safeColor
                                            : AppTheme.dangerColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _dateLabel(DateTime d) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    if (d == today) return 'Today';
    if (d == yesterday) return 'Yesterday';
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }
}
