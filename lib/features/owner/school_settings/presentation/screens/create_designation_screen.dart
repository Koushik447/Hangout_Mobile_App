import 'package:acadion_mobile_app/features/owner/school_settings/presentation/providers/create_designation_controller.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/providers/get_department_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/helper/app_banner.dart';
import '../../../../../core/helper/snack_bar_helper.dart';
import '../../../dashboard/presentation/providers/owner_profile_controller.dart';
import '../../../dashboard/presentation/providers/active_school_controller.dart';
import '../../domain/entities/designation.dart';

class CreateDesignationScreen extends ConsumerStatefulWidget {
  const CreateDesignationScreen({super.key});

  @override
  ConsumerState<CreateDesignationScreen> createState() =>
      _CreateDesignationScreenState();
}

class _CreateDesignationScreenState extends ConsumerState<CreateDesignationScreen> {
  final formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController levelController = TextEditingController(text: '1');

  String? selectedDepartmentId;

  bool isTeachingStaff = false;
  bool isDefault = false;
  bool isActive = true;

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    descriptionController.dispose();
    levelController.dispose();
    super.dispose();
  }

  void _createDesignation() {
    if (formKey.currentState!.validate()) {
      if (selectedDepartmentId == null) {
        AppBanner.warning(context, "Please select a department");
        return;
      }

      final activeSchool = ref.read(activeSchoolControllerProvider);
      final schoolId = activeSchool?.id ?? '';

      final departmentsAsync = ref.read(getDepartmentProvider);
      final departments = departmentsAsync.value ?? [];
      final selectedDept = departments.firstWhere(
        (dept) => dept.id == selectedDepartmentId,
        orElse: () => departments.first,
      );

      final designation = Designation(
        id: '',
        schoolId: schoolId,
        globalSourceId: '',
        departmentId: selectedDept.id,
        departmentName: selectedDept.name,
        departmentCode: selectedDept.code,
        name: nameController.text.trim(),
        code: codeController.text.trim().toUpperCase(),
        description: descriptionController.text.trim(),
        level: int.tryParse(levelController.text.trim()) ?? 1,
        isTeachingStaff: isTeachingStaff,
        isDefault: isDefault,
        isCustom: true,
        sortOrder: 0,
        isActive: isActive,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      ref
          .read(createDesignationControllerProvider.notifier)
          .createDesignation(designation);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final createDesignationState = ref.watch(createDesignationControllerProvider);
    final isLoading = createDesignationState.isLoading;

    final departmentsAsync = ref.watch(getDepartmentProvider);

    ref.listen(createDesignationControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (_) {
          AppSnackBar.success(context, "Designation created successfully");
          Navigator.pop(context);
        },
        error: (error, _) {
          AppBanner.warning(context, error.toString());
        },
      );
    });

    return Scaffold(
      backgroundColor: colorScheme.surface,
      appBar: AppBar(
        backgroundColor: colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
        ),
        title: const Text(
          'New Designation',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        centerTitle: false,
      ),
      body: GestureDetector(
        onTap: () => FocusScope.of(context).unfocus(),
        child: Form(
          key: formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            children: [
              // ── Section: Basic Info ─────────────────────────────────
              _SectionLabel(label: 'Basic Information'),
              const SizedBox(height: 12),

              _buildTextField(
                controller: nameController,
                label: 'Designation Name',
                hint: 'e.g. Senior Teacher',
                icon: Icons.badge_outlined,
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 14),

              _buildTextField(
                controller: codeController,
                label: 'Designation Code',
                hint: 'e.g. TCH-SR',
                icon: Icons.tag_rounded,
                textCapitalization: TextCapitalization.characters,
                maxLength: 10,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Code is required' : null,
              ),
              const SizedBox(height: 14),

              departmentsAsync.when(
                data: (departments) {
                  if (departments.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        "Please create a department first before creating a designation",
                        style: TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    );
                  }
                  return DropdownButtonFormField<String>(
                    value: selectedDepartmentId,
                    decoration: InputDecoration(
                      labelText: 'Department',
                      prefixIcon: const Icon(Icons.business_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      filled: true,
                    ),
                    items: departments.map((dept) {
                      return DropdownMenuItem<String>(
                        value: dept.id,
                        child: Text(dept.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setState(() {
                        selectedDepartmentId = val;
                      });
                    },
                    validator: (v) => v == null ? 'Department is required' : null,
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, _) => Text('Error loading departments: $err', style: const TextStyle(color: Colors.red)),
              ),
              const SizedBox(height: 14),

              _buildTextField(
                controller: levelController,
                label: 'Rank Level (Numerical hierarchy)',
                hint: 'e.g. 1 (High rank/level)',
                icon: Icons.format_list_numbered,
                keyboardType: TextInputType.number,
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Level is required';
                  if (int.tryParse(v) == null) return 'Please enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 14),

              _buildTextField(
                controller: descriptionController,
                label: 'Description',
                hint: 'Briefly describe this designation…',
                icon: Icons.notes_rounded,
                maxLines: 3,
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Description is required'
                    : null,
              ),

              const SizedBox(height: 28),
              // ── Section: Options ─────────────────────────────────────
              _SectionLabel(label: 'Options'),
              const SizedBox(height: 8),

              _buildToggleTile(
                title: 'Teaching Staff',
                subtitle: 'This designation is assigned to academic teaching staff',
                icon: Icons.school_outlined,
                value: isTeachingStaff,
                onChanged: (v) => setState(() => isTeachingStaff = v),
              ),

              _buildToggleTile(
                title: 'Set as Default',
                subtitle: 'Newly added staff are assigned this designation automatically',
                icon: Icons.push_pin_outlined,
                value: isDefault,
                onChanged: (v) => setState(() => isDefault = v),
              ),

              _buildToggleTile(
                title: 'Active',
                subtitle: 'Designation is visible and operational',
                icon: Icons.toggle_on_outlined,
                value: isActive,
                onChanged: (v) => setState(() => isActive = v),
                activeColor: Colors.green,
              ),

              const SizedBox(height: 36),

              // ── Submit Button ────────────────────────────────────────
              FilledButton(
                onPressed: isLoading ? null : _createDesignation,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Create Designation',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    String? Function(String?)? validator,
    int maxLines = 1,
    int? maxLength,
    TextCapitalization textCapitalization = TextCapitalization.none,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildToggleTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
    Color? activeColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: value
              ? (activeColor ?? colorScheme.primary).withOpacity(0.4)
              : colorScheme.outlineVariant,
        ),
        color: value
            ? (activeColor ?? colorScheme.primary).withOpacity(0.06)
            : colorScheme.surfaceContainerLowest,
      ),
      child: SwitchListTile(
        value: value,
        onChanged: onChanged,
        activeColor: activeColor ?? colorScheme.primary,
        secondary: Icon(
          icon,
          color: value
              ? (activeColor ?? colorScheme.primary)
              : colorScheme.onSurfaceVariant,
          size: 22,
        ),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: value
                ? (activeColor ?? colorScheme.primary)
                : colorScheme.onSurface,
            fontSize: 14,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel({required this.label});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      label.toUpperCase(),
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.1,
        color: colorScheme.onSurfaceVariant,
      ),
    );
  }
}
