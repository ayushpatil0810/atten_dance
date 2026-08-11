import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/animated_scale_button.dart';

class AddSubjectBottomSheet extends StatefulWidget {
  const AddSubjectBottomSheet({super.key});

  @override
  State<AddSubjectBottomSheet> createState() => _AddSubjectBottomSheetState();
}

class _AddSubjectBottomSheetState extends State<AddSubjectBottomSheet> {
  final _nameController = TextEditingController();
  bool _hasLectures = true;
  bool _hasLabs = false;

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    if (!_hasLectures && !_hasLabs) return;

    final provider = context.read<SemesterProvider>();
    final activeSemester = provider.activeSemester;
    
    if (activeSemester == null) return;

    HapticFeedback.mediumImpact();

    final subject = Subject(
      id: const Uuid().v4(),
      semesterId: activeSemester.id,
      name: name,
      hasLectures: _hasLectures,
      hasLabs: _hasLabs,
    );

    provider.addSubject(subject);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final sheetBg = isDark ? AppTheme.cardColor : AppTheme.lightCard;
    final fieldBg = isDark ? AppTheme.background : AppTheme.lightBackground;
    final handleColor = isDark
        ? Colors.white.withValues(alpha: 0.2)
        : Colors.black.withValues(alpha: 0.2);

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: sheetBg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(
          color: isDark ? AppTheme.cardBorder : AppTheme.lightCardBorder,
          width: 0.5,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 5,
              decoration: BoxDecoration(
                color: handleColor,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text('Add Subject', style: theme.textTheme.displaySmall),
          const SizedBox(height: 20),
          TextField(
            controller: _nameController,
            style: theme.textTheme.bodyLarge,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: 'e.g., Operating Systems',
              hintStyle: theme.textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: fieldBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
          const SizedBox(height: 20),
          Text('Includes', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: CheckboxListTile(
                  value: _hasLectures,
                  title: const Text('Lectures'),
                  activeColor: AppTheme.primaryAccent,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onChanged: (val) {
                    HapticFeedback.selectionClick();
                    setState(() => _hasLectures = val ?? true);
                  },
                ),
              ),
              Expanded(
                child: CheckboxListTile(
                  value: _hasLabs,
                  title: const Text('Labs'),
                  activeColor: AppTheme.primaryAccent,
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onChanged: (val) {
                    HapticFeedback.selectionClick();
                    setState(() => _hasLabs = val ?? false);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          SizedBox(
            width: double.infinity,
            height: 54,
            child: AnimatedScaleButton(
              onPressed: _save,
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.primaryAccent,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: const Text('Add Subject', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
