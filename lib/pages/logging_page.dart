import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/animated_scale_button.dart';
import 'create_semester_page.dart';

class LoggingPage extends StatefulWidget {
  final DateTime? initialDate;
  const LoggingPage({super.key, this.initialDate});

  @override
  State<LoggingPage> createState() => _LoggingPageState();
}

class _LoggingPageState extends State<LoggingPage> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedDate = _stripTime(widget.initialDate ?? DateTime.now());
  }

  @override
  void didUpdateWidget(LoggingPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialDate != null &&
        widget.initialDate != oldWidget.initialDate) {
      setState(() => _selectedDate = _stripTime(widget.initialDate!));
    }
  }

  DateTime _stripTime(DateTime d) => DateTime(d.year, d.month, d.day);

  bool get _isToday {
    final now = DateTime.now();
    return _selectedDate.year == now.year &&
        _selectedDate.month == now.month &&
        _selectedDate.day == now.day;
  }

  void _changeDate(int offset) {
    final next = _selectedDate.add(Duration(days: offset));
    if (next.isAfter(_stripTime(DateTime.now()))) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedDate = next);
  }

  Future<void> _pickDate() async {
    HapticFeedback.selectionClick();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      HapticFeedback.selectionClick();
      setState(() => _selectedDate = _stripTime(picked));
    }
  }

  String _formatDate(DateTime d) {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    const days = ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'];
    return '${days[d.weekday - 1]}, ${months[d.month - 1]} ${d.day}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Consumer<SemesterProvider>(
          builder: (context, provider, _) {
            final semester = provider.activeSemester;
            final subjects = provider.activeSubjects;

            if (semester == null) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('No semester active.',
                        style: theme.textTheme.bodyLarge),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        HapticFeedback.lightImpact();
                        Navigator.push(context,
                            MaterialPageRoute(builder: (_) => const CreateSemesterPage()));
                      },
                      style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryAccent,
                          foregroundColor: Colors.white),
                      child: const Text('Create Semester'),
                    ),
                  ],
                ),
              );
            }

            final sessions = provider.getAttendanceForDate(_selectedDate);

            return Column(
              children: [
                // ── Header & Date Selector ──────────────────────────────
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Log Attendance',
                          style: theme.textTheme.displaySmall),
                      const SizedBox(height: 20),
                      GlassCard(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 8),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.chevron_left,
                                  color: AppTheme.primaryAccent),
                              onPressed: () => _changeDate(-1),
                            ),
                            Expanded(
                              child: GestureDetector(
                                onTap: _pickDate,
                                child: Column(
                                  children: [
                                    Text(
                                      _isToday
                                          ? 'Today'
                                          : _formatDate(_selectedDate),
                                      style: theme.textTheme.titleMedium,
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      sessions.isEmpty
                                          ? 'Tap date to change'
                                          : '${sessions.length} sessions logged',
                                      style: theme.textTheme.bodyMedium
                                          ?.copyWith(fontSize: 12),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            IconButton(
                              icon: Icon(Icons.chevron_right,
                                  color: _isToday
                                      ? AppTheme.textSecondary
                                      : AppTheme.primaryAccent),
                              onPressed:
                                  _isToday ? null : () => _changeDate(1),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ── Bulk action row ──────────────────────────────
                      _BulkActionBar(
                        date: _selectedDate,
                        provider: provider,
                        onChanged: () => setState(() {}),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // ── Subject list ──────────────────────────────────────
                Expanded(
                  child: subjects.isEmpty
                      ? Center(
                          child: Text('No subjects — add them on Dashboard.',
                              style: theme.textTheme.bodyMedium,
                              textAlign: TextAlign.center))
                      : ListView(
                          physics: const BouncingScrollPhysics(),
                          padding:
                              const EdgeInsets.fromLTRB(24, 0, 24, 80),
                          children: [
                            // Lectures section
                            if (subjects.any((s) => s.hasLectures)) ...[
                              _SectionHeader(label: 'LECTURES'),
                              const SizedBox(height: 8),
                              ...subjects
                                  .where((s) => s.hasLectures)
                                  .map((s) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 10),
                                        child: _SubjectRow(
                                          subjectId: s.id,
                                          title: s.name,
                                          isLecture: true,
                                          date: _selectedDate,
                                          provider: provider,
                                          onChanged: () => setState(() {}),
                                        ),
                                      )),
                              const SizedBox(height: 8),
                            ],

                            // Labs section
                            if (subjects.any((s) => s.hasLabs)) ...[
                              _SectionHeader(label: 'LABS'),
                              const SizedBox(height: 8),
                              ...subjects
                                  .where((s) => s.hasLabs)
                                  .map((s) => Padding(
                                        padding:
                                            const EdgeInsets.only(bottom: 10),
                                        child: _SubjectRow(
                                          subjectId: s.id,
                                          title: '${s.name} Lab',
                                          isLecture: false,
                                          date: _selectedDate,
                                          provider: provider,
                                          onChanged: () => setState(() {}),
                                        ),
                                      )),
                            ],
                          ],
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

// ── Bulk Action Bar ───────────────────────────────────────────────────────────

class _BulkActionBar extends StatelessWidget {
  final DateTime date;
  final SemesterProvider provider;
  final VoidCallback onChanged;

  const _BulkActionBar(
      {required this.date, required this.provider, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _BulkBtn(
            label: '✓ All Lectures',
            color: AppTheme.safeColor,
            onTap: () async {
              HapticFeedback.mediumImpact();
              await provider.markAllForDate(
                  date: date, isLecture: true, isPresent: true);
              onChanged();
            },
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _BulkBtn(
            label: '✗ All Lectures',
            color: AppTheme.dangerColor,
            onTap: () async {
              HapticFeedback.mediumImpact();
              await provider.markAllForDate(
                  date: date, isLecture: true, isPresent: false);
              onChanged();
            },
          ),
        ),
        const SizedBox(width: 8),
        _BulkBtn(
          label: 'Reset',
          color: AppTheme.textSecondary,
          onTap: () async {
            HapticFeedback.mediumImpact();
            await provider.resetAllForDate(date);
            onChanged();
          },
          compact: true,
        ),
      ],
    );
  }
}

class _BulkBtn extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;
  final bool compact;
  const _BulkBtn(
      {required this.label,
      required this.color,
      required this.onTap,
      this.compact = false});

  @override
  Widget build(BuildContext context) {
    return AnimatedScaleButton(
      onPressed: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 8, vertical: 9),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w600),
            textAlign: TextAlign.center),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  const _SectionHeader({required this.label});

  @override
  Widget build(BuildContext context) {
    return Text(label,
        style: TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.2,
        ));
  }
}

// ── Per-subject row ───────────────────────────────────────────────────────────

class _SubjectRow extends StatelessWidget {
  final String subjectId;
  final String title;
  final bool isLecture;
  final DateTime date;
  final SemesterProvider provider;
  final VoidCallback onChanged;

  const _SubjectRow({
    required this.subjectId,
    required this.title,
    required this.isLecture,
    required this.date,
    required this.provider,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sessions = provider
        .getAttendanceForDate(date)
        .where((s) => s.subjectId == subjectId && s.isLecture == isLecture)
        .toList();

    final hasLogs = sessions.isNotEmpty;
    final firstSession = hasLogs ? sessions.first : null;
    final isPresentActive = firstSession?.isPresent == true;
    final isBunkedActive = firstSession?.isPresent == false;
    final isUnmarked = !hasLogs;

    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (sessions.length > 1)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${sessions.length} Classes',
                    style: const TextStyle(
                      color: AppTheme.primaryAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),

          // ── Segmented Toggle Control ([ Present | Bunked | No Class ]) ──
          if (sessions.length <= 1)
            _SegmentedControl(
              isPresentActive: isPresentActive,
              isBunkedActive: isBunkedActive,
              isUnmarked: isUnmarked,
              onPresent: () async {
                HapticFeedback.lightImpact();
                await provider.toggleAttendanceStatus(
                  subjectId: subjectId,
                  date: date,
                  isLecture: isLecture,
                  targetIsPresent: true,
                );
                onChanged();
              },
              onBunked: () async {
                HapticFeedback.lightImpact();
                await provider.toggleAttendanceStatus(
                  subjectId: subjectId,
                  date: date,
                  isLecture: isLecture,
                  targetIsPresent: false,
                );
                onChanged();
              },
              onUnmark: () async {
                HapticFeedback.lightImpact();
                if (firstSession != null) {
                  await provider.deleteAttendance(firstSession.id);
                  onChanged();
                }
              },
            ),

          // ── Multiple Sessions UI ──
          if (sessions.length > 1) ...[
            ...sessions.asMap().entries.map((entry) {
              final idx = entry.key;
              final session = entry.value;
              final label = isLecture ? 'Class ${idx + 1}' : 'Lab ${idx + 1}';
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: 60,
                      child: Text(label,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                    Expanded(
                      child: _SegmentedControl(
                        isPresentActive: session.isPresent,
                        isBunkedActive: !session.isPresent,
                        isUnmarked: false,
                        onPresent: () async {
                          HapticFeedback.lightImpact();
                          await provider.toggleAttendanceStatus(
                            subjectId: subjectId,
                            date: date,
                            isLecture: isLecture,
                            targetIsPresent: true,
                            sessionId: session.id,
                          );
                          onChanged();
                        },
                        onBunked: () async {
                          HapticFeedback.lightImpact();
                          await provider.toggleAttendanceStatus(
                            subjectId: subjectId,
                            date: date,
                            isLecture: isLecture,
                            targetIsPresent: false,
                            sessionId: session.id,
                          );
                          onChanged();
                        },
                        onUnmark: () async {
                          HapticFeedback.lightImpact();
                          await provider.deleteAttendance(session.id);
                          onChanged();
                        },
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],

          const SizedBox(height: 8),
          // Add Extra Class Session Button
          Align(
            alignment: Alignment.centerRight,
            child: GestureDetector(
              onTap: () async {
                HapticFeedback.lightImpact();
                await provider.addExtraSession(
                  subjectId: subjectId,
                  date: date,
                  isLecture: isLecture,
                  isPresent: true,
                );
                onChanged();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_circle_outline_rounded,
                        size: 15, color: AppTheme.primaryAccent),
                    const SizedBox(width: 4),
                    Text(
                      hasLogs ? 'Add 2nd Class Today' : 'Add Multiple Classes',
                      style: const TextStyle(
                        color: AppTheme.primaryAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Segmented Control Widget ──────────────────────────────────────────────────

class _SegmentedControl extends StatelessWidget {
  final bool isPresentActive;
  final bool isBunkedActive;
  final bool isUnmarked;
  final VoidCallback onPresent;
  final VoidCallback onBunked;
  final VoidCallback onUnmark;

  const _SegmentedControl({
    required this.isPresentActive,
    required this.isBunkedActive,
    required this.isUnmarked,
    required this.onPresent,
    required this.onBunked,
    required this.onUnmark,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final containerBg = isDark
        ? Colors.black.withValues(alpha: 0.3)
        : Colors.black.withValues(alpha: 0.05);
    final border = isDark ? AppTheme.cardBorder : AppTheme.lightCardBorder;

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: containerBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 0.5),
      ),
      child: Row(
        children: [
          // Present Segment
          Expanded(
            child: _SegmentTab(
              label: 'Present',
              icon: Icons.check_rounded,
              isActive: isPresentActive,
              activeColor: AppTheme.safeColor,
              onTap: onPresent,
            ),
          ),
          const SizedBox(width: 3),
          // Bunked Segment
          Expanded(
            child: _SegmentTab(
              label: 'Bunked',
              icon: Icons.close_rounded,
              isActive: isBunkedActive,
              activeColor: AppTheme.dangerColor,
              onTap: onBunked,
            ),
          ),
          const SizedBox(width: 3),
          // No Class / Unmark Segment
          Expanded(
            child: _SegmentTab(
              label: 'No Class',
              icon: Icons.remove_circle_outline_rounded,
              isActive: isUnmarked,
              activeColor: AppTheme.textSecondary,
              onTap: onUnmark,
            ),
          ),
        ],
      ),
    );
  }
}

class _SegmentTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isActive;
  final Color activeColor;
  final VoidCallback onTap;

  const _SegmentTab({
    required this.label,
    required this.icon,
    required this.isActive,
    required this.activeColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    Color bg;
    Color textColor;
    Color iconColor;

    if (isActive) {
      if (label == 'No Class') {
        bg = isDark ? const Color(0xFF2C2C2E) : Colors.white;
        textColor = isDark ? Colors.white : Colors.black87;
        iconColor = AppTheme.textSecondary;
      } else {
        bg = activeColor;
        textColor = Colors.white;
        iconColor = Colors.white;
      }
    } else {
      bg = Colors.transparent;
      textColor = isDark ? AppTheme.textSecondary : AppTheme.lightTextSecond;
      iconColor = isDark ? AppTheme.textSecondary : AppTheme.lightTextSecond;
    }

    return AnimatedScaleButton(
      onPressed: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(11),
          boxShadow: isActive && label != 'No Class'
              ? [
                  BoxShadow(
                    color: activeColor.withValues(alpha: 0.3),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: iconColor),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
