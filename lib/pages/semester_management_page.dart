import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../providers/semester_provider.dart';
import '../services/sharing_service.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';
import 'create_semester_page.dart';

class SemesterManagementPage extends StatelessWidget {
  const SemesterManagementPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Semesters', style: theme.textTheme.titleLarge),
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: AppTheme.primaryAccent),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CreateSemesterPage())),
          ),
        ],
      ),
      body: Consumer<SemesterProvider>(
        builder: (context, provider, _) {
          final semesters = provider.semesters;
          final active = provider.activeSemester;

          return ListView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
            children: [
              // Import section
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Import from Friend',
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 8),
                    Text('Enter the share code your friend gave you.',
                        style: theme.textTheme.bodyMedium),
                    const SizedBox(height: 12),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Enter Share Code'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryAccent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => _showImportDialog(context, provider),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              if (semesters.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      children: [
                        const Icon(Icons.school_outlined,
                            size: 64, color: AppTheme.textSecondary),
                        const SizedBox(height: 12),
                        Text('No semesters yet.',
                            style: theme.textTheme.bodyLarge),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => const CreateSemesterPage())),
                          style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.primaryAccent,
                              foregroundColor: Colors.white),
                          child: const Text('Create Semester'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Text('Your Semesters', style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),

              ...semesters.reversed.map((sem) {
                final isActive = active?.id == sem.id;
                final subjects = provider.semesters.isNotEmpty
                    ? _subjectCount(provider, sem.id)
                    : 0;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _SemesterCard(
                    semester: sem,
                    isActive: isActive,
                    subjectCount: subjects,
                    onActivate: () => provider.setActiveSemester(sem),
                    onEdit: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (_) => EditSemesterPage(semester: sem))),
                    onShare: () => _showShareDialog(context, provider, sem),
                    onDelete: () =>
                        _confirmDelete(context, provider, sem),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  int _subjectCount(SemesterProvider provider, String semesterId) {
    return provider.semesters
        .where((s) => s.id == semesterId)
        .length; // approximation — subjects loaded for active sem only
  }

  void _showShareDialog(
      BuildContext context, SemesterProvider provider, Semester sem) {
    final subjects = sem.id == provider.activeSemester?.id
        ? provider.activeSubjects
        : <Subject>[];
    final code = SharingService.generateShareCode(sem, subjects);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Share Semester'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Send this code to your friend:'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(code,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: code));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('Code copied to clipboard!')));
            },
            child: const Text('Copy'),
          ),
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close')),
        ],
      ),
    );
  }

  void _showImportDialog(BuildContext context, SemesterProvider provider) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Import Semester'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Paste the share code from your friend:'),
            const SizedBox(height: 12),
            TextField(
              controller: ctrl,
              decoration: const InputDecoration(
                hintText: 'Paste code here...',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryAccent,
                foregroundColor: Colors.white),
            onPressed: () async {
              final data = SharingService.decodeShareCode(ctrl.text);
              if (data == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Invalid share code.')));
                return;
              }
              Navigator.pop(context);
              await _importFromData(context, provider, data);
            },
            child: const Text('Import'),
          ),
        ],
      ),
    );
  }

  Future<void> _importFromData(BuildContext context, SemesterProvider provider,
      Map<String, dynamic> data) async {
    const uuid = Uuid();
    final sem = Semester(
      id: uuid.v4(),
      name: '${data['n']} (Imported)',
      attendanceThreshold: (data['t'] as num).toDouble(),
    );
    await provider.createSemester(sem);

    final subjectsData = data['s'] as List<dynamic>;
    for (final s in subjectsData) {
      final sub = Subject(
        id: uuid.v4(),
        semesterId: sem.id,
        name: s['n'] as String,
        hasLectures: s['l'] as bool,
        hasLabs: s['b'] as bool,
      );
      await provider.addSubject(sub);
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Imported "${sem.name}" successfully!')));
  }

  void _confirmDelete(
      BuildContext context, SemesterProvider provider, Semester sem) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete "${sem.name}"?'),
        content: const Text(
            'This will permanently delete all subjects and attendance records for this semester. This cannot be undone.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.dangerColor,
                foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              await provider.deleteSemester(sem.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ── Semester Card ─────────────────────────────────────────────────────────────

class _SemesterCard extends StatelessWidget {
  final Semester semester;
  final bool isActive;
  final int subjectCount;
  final VoidCallback onActivate;
  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  const _SemesterCard({
    required this.semester,
    required this.isActive,
    required this.subjectCount,
    required this.onActivate,
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (isActive)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Active',
                      style: TextStyle(
                          color: AppTheme.primaryAccent,
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
              if (isActive) const SizedBox(width: 8),
              Expanded(
                child: Text(semester.name,
                    style: theme.textTheme.titleMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text('Threshold: ${semester.attendanceThreshold.toInt()}%',
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          Row(
            children: [
              if (!isActive)
                _ActionBtn(
                  label: 'Activate',
                  color: AppTheme.primaryAccent,
                  icon: Icons.check_circle_outline_rounded,
                  onTap: onActivate,
                ),
              if (!isActive) const SizedBox(width: 8),
              _ActionBtn(
                label: 'Edit',
                color: AppTheme.warningColor,
                icon: Icons.edit_rounded,
                onTap: onEdit,
              ),
              const SizedBox(width: 8),
              _ActionBtn(
                label: 'Share',
                color: AppTheme.safeColor,
                icon: Icons.share_rounded,
                onTap: onShare,
              ),
              const Spacer(),
              _ActionBtn(
                label: 'Delete',
                color: AppTheme.dangerColor,
                icon: Icons.delete_rounded,
                onTap: onDelete,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;
  final VoidCallback onTap;
  const _ActionBtn(
      {required this.label,
      required this.color,
      required this.icon,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
            Text(label,
                style: TextStyle(
                    color: color,
                    fontSize: 12,
                    fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}

// ── Edit Semester ─────────────────────────────────────────────────────────────

class EditSemesterPage extends StatefulWidget {
  final Semester semester;
  const EditSemesterPage({super.key, required this.semester});

  @override
  State<EditSemesterPage> createState() => _EditSemesterPageState();
}

class _EditSemesterPageState extends State<EditSemesterPage> {
  late TextEditingController _nameCtrl;
  late double _threshold;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.semester.name);
    _threshold = widget.semester.attendanceThreshold;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.read<SemesterProvider>();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Edit Semester', style: theme.textTheme.titleLarge),
        actions: [
          TextButton(
            onPressed: () async {
              final name = _nameCtrl.text.trim();
              if (name.isEmpty) return;
              final updated = widget.semester
                  .copyWith(name: name, attendanceThreshold: _threshold);
              await provider.updateSemester(updated);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Save',
                style: TextStyle(color: AppTheme.primaryAccent)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GlassCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Semester Name', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                TextField(
                  controller: _nameCtrl,
                  style: theme.textTheme.bodyLarge,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: 'e.g., Semester 5',
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Required Attendance',
                        style: theme.textTheme.titleMedium),
                    Text('${_threshold.toInt()}%',
                        style: theme.textTheme.titleMedium
                            ?.copyWith(color: AppTheme.primaryAccent)),
                  ],
                ),
                Slider(
                  value: _threshold,
                  min: 50,
                  max: 100,
                  divisions: 50,
                  onChanged: (v) => setState(() => _threshold = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Subject list for this semester
          _SubjectEditor(semesterId: widget.semester.id),
        ],
      ),
    );
  }
}

class _SubjectEditor extends StatelessWidget {
  final String semesterId;
  const _SubjectEditor({required this.semesterId});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final provider = context.watch<SemesterProvider>();

    // Only show subjects if this is the active semester
    if (provider.activeSemester?.id != semesterId) {
      return GlassCard(
        child: Text(
            'Activate this semester to manage subjects.',
            style: theme.textTheme.bodyMedium),
      );
    }

    final subjects = provider.activeSubjects;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Subjects', style: theme.textTheme.titleLarge),
            TextButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add'),
              style: TextButton.styleFrom(
                  foregroundColor: AppTheme.primaryAccent),
              onPressed: () => _showAddSubjectDialog(context, provider),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...subjects.map((sub) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GlassCard(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(sub.name, style: theme.textTheme.titleMedium),
                          Text(
                            [
                              if (sub.hasLectures) 'Lectures',
                              if (sub.hasLabs) 'Labs',
                            ].join(' & '),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: AppTheme.dangerColor),
                      onPressed: () => _confirmDeleteSubject(context, provider, sub),
                    ),
                  ],
                ),
              ),
            )),
      ],
    );
  }

  void _showAddSubjectDialog(
      BuildContext context, SemesterProvider provider) {
    final ctrl = TextEditingController();
    bool hasLectures = true;
    bool hasLabs = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => AlertDialog(
          title: const Text('Add Subject'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(
                    hintText: 'Subject name', border: OutlineInputBorder()),
              ),
              CheckboxListTile(
                value: hasLectures,
                title: const Text('Lectures'),
                onChanged: (v) => setS(() => hasLectures = v ?? true),
              ),
              CheckboxListTile(
                value: hasLabs,
                title: const Text('Labs'),
                onChanged: (v) => setS(() => hasLabs = v ?? false),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryAccent,
                  foregroundColor: Colors.white),
              onPressed: () async {
                final name = ctrl.text.trim();
                if (name.isEmpty) return;
                if (!hasLectures && !hasLabs) return;
                await provider.addSubject(Subject(
                  id: const Uuid().v4(),
                  semesterId: semesterId,
                  name: name,
                  hasLectures: hasLectures,
                  hasLabs: hasLabs,
                ));
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteSubject(
      BuildContext context, SemesterProvider provider, Subject sub) {
    final hasLecAtt = provider.hasLectureAttendance(sub.id);
    final hasLabAtt = provider.hasLabAttendance(sub.id);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Delete "${sub.name}"?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
                'This will permanently delete all attendance records for this subject.'),
            if (hasLecAtt || hasLabAtt) ...[
              const SizedBox(height: 8),
              Row(children: [
                const Icon(Icons.warning_amber_rounded,
                    color: AppTheme.warningColor, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                      'This subject has existing attendance records that will be lost.',
                      style: const TextStyle(color: AppTheme.warningColor)),
                ),
              ]),
            ],
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.dangerColor,
                foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              await provider.deleteSubject(sub.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
