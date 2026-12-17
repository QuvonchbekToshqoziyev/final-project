import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_constants.dart';
import '../../core/validators.dart';
import '../../models/student_profile.dart';
import '../../state/app_settings_provider.dart';
import '../../state/instructors_provider.dart';
import '../../state/profile_provider.dart';
import '../../widgets/kiwi_app_bar.dart';

/// Screen 3: Validated student profile setup persisted in SharedPreferences.
class StudentSetupScreen extends ConsumerStatefulWidget {
  const StudentSetupScreen({super.key});

  @override
  ConsumerState<StudentSetupScreen> createState() => _StudentSetupScreenState();
}

class _StudentSetupScreenState extends ConsumerState<StudentSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _idCtrl;
  late final TextEditingController _emailCtrl;
  late String _selectedCohort;

  @override
  void initState() {
    super.initState();
    final current = ref.read(studentProfileProvider);
    _nameCtrl = TextEditingController(text: current.fullName);
    _idCtrl = TextEditingController(text: current.studentId);
    _emailCtrl = TextEditingController(text: current.email);
    _selectedCohort = current.cohort;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _idCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final profile = StudentProfile(
      fullName: _nameCtrl.text.trim(),
      studentId: _idCtrl.text.trim(),
      cohort: _selectedCohort,
      email: _emailCtrl.text.trim(),
      defaultSlotMinutes: 5,
    );
    await ref.read(studentProfileProvider.notifier).saveProfile(profile);
    await ref.read(appSettingsProvider.notifier).completeOnboarding();
    ref.read(selectedCohortProvider.notifier).select(_selectedCohort);
    if (!mounted) return;
    if (context.canPop()) {
      context.pop();
    } else {
      context.goNamed(AppRoutes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: KiwiAppBar(title: 'Student Profile Setup'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: Theme.of(context).brightness == Brightness.dark
                        ? [
                            Theme.of(context).colorScheme.surfaceContainerHigh,
                            Theme.of(context).colorScheme.surfaceContainer,
                          ]
                        : const [Color(0xFFEAF0FF), Color(0xFFF3F6FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Theme.of(context).colorScheme.outlineVariant
                        : const Color(0xFFD6E2FF),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFF121F3D),
                      child: Icon(Icons.person_outline, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Tell us your cohort so we show your instructors first. Meeting duration defaults to 5 min and can be adjusted per booking.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(labelText: 'Full Name'),
                validator: (v) => AppValidators.requiredField(v, fieldName: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _idCtrl,
                decoration: const InputDecoration(labelText: 'Student ID (IDSS)'),
                validator: AppValidators.studentId,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _emailCtrl,
                decoration: const InputDecoration(labelText: 'University Email'),
                keyboardType: TextInputType.emailAddress,
                validator: AppValidators.universityEmail,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _selectedCohort,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Cohort'),
                items: AppConstants.studentCohorts
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _selectedCohort = v);
                },
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _submit,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Save & Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
