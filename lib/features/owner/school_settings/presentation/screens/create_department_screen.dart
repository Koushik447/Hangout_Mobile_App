import 'package:acadion_mobile_app/features/owner/school_settings/presentation/providers/create_department_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/helper/app_banner.dart';
import '../../../../../core/helper/snack_bar_helper.dart';
import '../../domain/entities/department.dart';

class CreateDepartment extends ConsumerStatefulWidget {
  const CreateDepartment({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() =>
      _CreateDepartmentState();
}

class _CreateDepartmentState extends ConsumerState<CreateDepartment> {
  final formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController codeController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();

  bool isAcademic = false;
  bool isDefault = false;
  bool isActive = true;

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void _createDepartment() {
    if (formKey.currentState!.validate()) {
      final department = Department(
        name: nameController.text.trim(),
        code: codeController.text.trim().toUpperCase(),
        description: descriptionController.text.trim(),
        isAcademic: isAcademic,
        isDefault: isDefault,
        isActive: isActive,
        school: '',
      );
      ref
          .read(createDepartmentControllerProvider.notifier)
          .createDepartment(department);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final createDepartmentController = ref.watch(
      createDepartmentControllerProvider,
    );
    final isLoading = createDepartmentController.isLoading;

    ref.listen(createDepartmentControllerProvider, (previous, next) {
      next.whenOrNull(
        data: (_) {
          AppSnackBar.success(context, "Department created successfully");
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
          'New Department',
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
                label: 'Department Name',
                hint: 'e.g. Computer Science',
                icon: Icons.account_balance_outlined,
                textCapitalization: TextCapitalization.words,
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),
              const SizedBox(height: 14),

              _buildTextField(
                controller: codeController,
                label: 'Department Code',
                hint: 'e.g. CS',
                icon: Icons.tag_rounded,
                textCapitalization: TextCapitalization.characters,
                maxLength: 10,
                // validator: (v) =>
                //     (v == null || v.trim().isEmpty) ? 'Code is required' : null,
              ),
              const SizedBox(height: 14),

              _buildTextField(
                controller: descriptionController,
                label: 'Description',
                hint: 'Briefly describe this department…',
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
                title: 'Academic Department',
                subtitle: 'Offers courses and is part of academic programmes',
                icon: Icons.school_outlined,
                value: isAcademic,
                onChanged: (v) => setState(() => isAcademic = v),
              ),

              _buildToggleTile(
                title: 'Set as Default',
                subtitle: 'Newly added students are placed here automatically',
                icon: Icons.push_pin_outlined,
                value: isDefault,
                onChanged: (v) => setState(() => isDefault = v),
              ),

              _buildToggleTile(
                title: 'Active',
                subtitle: 'Department is visible and operational',
                icon: Icons.toggle_on_outlined,
                value: isActive,
                onChanged: (v) => setState(() => isActive = v),
                activeColor: Colors.green,
              ),

              const SizedBox(height: 36),

              // ── Submit Button ────────────────────────────────────────
              FilledButton(
                onPressed: isLoading ? null : _createDepartment,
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
                        'Create Department',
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
  }) {
    return TextFormField(
      controller: controller,
      validator: validator,
      maxLines: maxLines,
      maxLength: maxLength,
      textCapitalization: textCapitalization,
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
