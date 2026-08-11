import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/models.dart';
import '../providers/semester_provider.dart';
import '../ui/theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/animated_scale_button.dart';

class CreateSemesterPage extends StatefulWidget {
  const CreateSemesterPage({super.key});

  @override
  State<CreateSemesterPage> createState() => _CreateSemesterPageState();
}

class _CreateSemesterPageState extends State<CreateSemesterPage> {
  final _nameController = TextEditingController();
  double _threshold = 75.0;

  void _save() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    HapticFeedback.mediumImpact();

    final semester = Semester(
      id: const Uuid().v4(),
      name: name,
      attendanceThreshold: _threshold,
    );

    context.read<SemesterProvider>().createSemester(semester);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fieldBg = isDark ? AppTheme.background : AppTheme.lightBackground;
    
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('New Semester', style: theme.textTheme.displayMedium),
              const SizedBox(height: 28),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Semester Name', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _nameController,
                      style: theme.textTheme.bodyLarge,
                      textCapitalization: TextCapitalization.words,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'e.g., Semester 5',
                        hintStyle: theme.textTheme.bodyLarge?.copyWith(color: AppTheme.textSecondary),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: fieldBg,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Required Attendance', style: theme.textTheme.titleMedium),
                        Text('${_threshold.toInt()}%', style: theme.textTheme.titleLarge?.copyWith(color: AppTheme.primaryAccent)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Slider(
                      value: _threshold,
                      min: 50,
                      max: 100,
                      divisions: 50,
                      activeColor: AppTheme.primaryAccent,
                      onChanged: (val) {
                        if (val.toInt() != _threshold.toInt()) {
                          HapticFeedback.selectionClick();
                        }
                        setState(() {
                          _threshold = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              const Spacer(),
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
                    child: const Text('Create Semester', style: TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.bold)),
                  ),
                ),
              ),
              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }
}
