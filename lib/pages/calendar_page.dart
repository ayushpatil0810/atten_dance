import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/animated_scale_button.dart';

class CalendarPage extends StatefulWidget {
  final void Function(DateTime date) onDateSelected;
  const CalendarPage({super.key, required this.onDateSelected});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  late DateTime _viewMonth;
  DateTime? _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _viewMonth = DateTime(now.year, now.month);
    _selected = DateTime(now.year, now.month, now.day);
  }

  void _prevMonth() {
    HapticFeedback.selectionClick();
    setState(() => _viewMonth = DateTime(_viewMonth.year, _viewMonth.month - 1));
  }

  void _nextMonth() {
    final now = DateTime.now();
    final candidate = DateTime(_viewMonth.year, _viewMonth.month + 1);
    if (candidate.year > now.year ||
        (candidate.year == now.year && candidate.month > now.month)) {
      return;
    }
    HapticFeedback.selectionClick();
    setState(() => _viewMonth = candidate);
  }

  bool get _canGoNext {
    final now = DateTime.now();
    return _viewMonth.year < now.year ||
        (_viewMonth.year == now.year && _viewMonth.month < now.month);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Consumer<SemesterProvider>(
          builder: (context, provider, _) {
            if (provider.activeSemester == null) {
              return Center(
                  child: Text('No semester active.',
                      style: theme.textTheme.bodyLarge));
            }

            final loggedDates = provider.getLoggedDates();

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Calendar', style: theme.textTheme.displaySmall),
                    const SizedBox(height: 24),

                    // Month Navigation
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.chevron_left,
                                    color: AppTheme.primaryAccent),
                                onPressed: _prevMonth,
                              ),
                              Text(
                                _monthLabel(_viewMonth),
                                style: theme.textTheme.titleLarge,
                              ),
                              IconButton(
                                icon: Icon(Icons.chevron_right,
                                    color: _canGoNext
                                        ? AppTheme.primaryAccent
                                        : AppTheme.textSecondary),
                                onPressed: _canGoNext ? _nextMonth : null,
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Day-of-week headers
                          Row(
                            children: const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                                .map((d) => Expanded(
                                      child: Center(
                                        child: Text(d,
                                            style: TextStyle(
                                                color: AppTheme.textSecondary,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600)),
                                      ),
                                    ))
                                .toList(),
                          ),
                          const SizedBox(height: 8),

                          // Calendar grid
                          _CalendarGrid(
                            viewMonth: _viewMonth,
                            loggedDates: loggedDates,
                            selected: _selected,
                            onTap: (date) {
                              HapticFeedback.selectionClick();
                              setState(() => _selected = date);
                            },
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Legend
                    Row(
                      children: [
                        _Legend(color: AppTheme.primaryAccent, label: 'Logged'),
                        const SizedBox(width: 16),
                        _Legend(color: AppTheme.textSecondary, label: 'Today'),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Open log button for selected date
                    if (_selected != null)
                      _SelectedDateCard(
                        date: _selected!,
                        loggedDates: loggedDates,
                        provider: provider,
                        onLogTap: () {
                          HapticFeedback.lightImpact();
                          widget.onDateSelected(_selected!);
                        },
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _monthLabel(DateTime d) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[d.month - 1]} ${d.year}';
  }
}

// ── Calendar grid ─────────────────────────────────────────────────────────────

class _CalendarGrid extends StatelessWidget {
  final DateTime viewMonth;
  final Set<DateTime> loggedDates;
  final DateTime? selected;
  final void Function(DateTime) onTap;

  const _CalendarGrid({
    required this.viewMonth,
    required this.loggedDates,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final daysInMonth =
        DateTime(viewMonth.year, viewMonth.month + 1, 0).day;
    final firstWeekday =
        DateTime(viewMonth.year, viewMonth.month, 1).weekday;
    final offset = firstWeekday - 1;
    final totalCells = offset + daysInMonth;
    final rows = (totalCells / 7).ceil();
    final now = DateTime.now();

    return Column(
      children: List.generate(rows, (row) {
        return Row(
          children: List.generate(7, (col) {
            final cellIdx = row * 7 + col;
            if (cellIdx < offset || cellIdx >= offset + daysInMonth) {
              return const Expanded(child: SizedBox(height: 44));
            }
            final day = cellIdx - offset + 1;
            final date = DateTime(viewMonth.year, viewMonth.month, day);
            final isFuture = date.isAfter(DateTime(now.year, now.month, now.day));
            final isLogged = loggedDates.contains(date);
            final isSelected = selected != null &&
                selected!.year == date.year &&
                selected!.month == date.month &&
                selected!.day == date.day;
            final isToday = date.year == now.year &&
                date.month == now.month &&
                date.day == now.day;

            final provider = context.watch<SemesterProvider>();
            final sessions = isLogged ? provider.getAttendanceForDate(date) : [];
            Color dotColor = AppTheme.primaryAccent;
            if (sessions.isNotEmpty) {
              final allAtt = sessions.every((s) => s.isPresent);
              final allBunk = sessions.every((s) => !s.isPresent);
              if (allAtt) {
                dotColor = AppTheme.safeColor;
              } else if (allBunk) {
                dotColor = AppTheme.dangerColor;
              } else {
                dotColor = AppTheme.warningColor;
              }
            }

            return Expanded(
              child: GestureDetector(
                onTap: isFuture ? null : () => onTap(date),
                child: Container(
                  height: 44,
                  margin: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryAccent
                        : isToday
                            ? AppTheme.primaryAccent.withValues(alpha: 0.15)
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$day',
                        style: TextStyle(
                          color: isFuture
                              ? AppTheme.textSecondary
                                  .withValues(alpha: 0.3)
                              : isSelected
                                  ? Colors.white
                                  : null,
                          fontWeight: isToday || isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          fontSize: 14,
                        ),
                      ),
                      if (isLogged && !isSelected)
                        Container(
                          width: 5,
                          height: 5,
                          margin: const EdgeInsets.only(top: 2),
                          decoration: BoxDecoration(
                            color: dotColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      }),
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;
  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
          width: 8, height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
      const SizedBox(width: 6),
      Text(label,
          style:
              const TextStyle(color: AppTheme.textSecondary, fontSize: 12)),
    ]);
  }
}

class _SelectedDateCard extends StatelessWidget {
  final DateTime date;
  final Set<DateTime> loggedDates;
  final SemesterProvider provider;
  final VoidCallback onLogTap;

  const _SelectedDateCard({
    required this.date,
    required this.loggedDates,
    required this.provider,
    required this.onLogTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLogged = loggedDates.contains(date);
    final sessions = provider.getAttendanceForDate(date);
    final attended = sessions.where((s) => s.isPresent).length;
    final bunked = sessions.where((s) => !s.isPresent).length;

    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    final label = '${days[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                if (isLogged)
                  Text('$attended present · $bunked bunked',
                      style: theme.textTheme.bodyMedium)
                else
                  Text('No attendance recorded',
                      style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
          AnimatedScaleButton(
            onPressed: onLogTap,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.primaryAccent,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  const Icon(Icons.edit_calendar_rounded, size: 16, color: Colors.white),
                  const SizedBox(width: 6),
                  Text(isLogged ? 'Edit' : 'Log', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
