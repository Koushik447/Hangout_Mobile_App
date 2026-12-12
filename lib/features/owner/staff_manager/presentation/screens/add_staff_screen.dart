import 'package:acadion_mobile_app/features/owner/dashboard/presentation/providers/active_school_controller.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/data/models/staff_create_model.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/presentation/providers/create_staff_controller.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/providers/get_designation_controller.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/providers/get_department_controller.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/presentation/providers/get_roles_controller.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../core/helper/app_banner.dart';
import '../../../../../core/helper/snack_bar_helper.dart';

enum EmploymentType {
  regular('Regular'),
  contract('Contract'),
  partTime('Part-Time'),
  visiting('Visiting');

  final String label;
  const EmploymentType(this.label);
}

class AddStaffScreen extends ConsumerStatefulWidget {
  const AddStaffScreen({super.key});

  @override
  ConsumerState<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends ConsumerState<AddStaffScreen> {
  final _formKey = GlobalKey<FormState>();

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  String? _selectedDesignation;
  String? _selectedDepartment;
  String? _selectedRoleId;

  String _selectedGender = 'Male';
  EmploymentType _selectedEmploymentType = EmploymentType.regular;

  DateTime? _dob;
  DateTime? _joiningDate;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context, bool isDob) async {
    final initialDate = isDob
        ? (_dob ?? DateTime.now().subtract(const Duration(days: 365 * 20)))
        : (_joiningDate ?? DateTime.now());
    final firstDate = isDob ? DateTime(1900) : DateTime(2000);
    final lastDate = isDob ? DateTime.now() : DateTime(2100);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      setState(() {
        if (isDob) {
          _dob = picked;
        } else {
          _joiningDate = picked;
        }
      });
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dob == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Date of Birth')),
      );
      return;
    }
    if (_joiningDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select Joining Date')),
      );
      return;
    }

    final activeSchool = ref.read(activeSchoolControllerProvider);
    final schoolId = activeSchool?.id;
    if (schoolId == null || schoolId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Active school not selected')),
      );
      return;
    }

    final staffModel = StaffCreateModel(
      schoolId: schoolId,
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      gender: _selectedGender,
      dob: _dob!,
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      joiningDate: _joiningDate!,
      designation: _selectedDesignation ?? '',
      department: _selectedDepartment ?? '',
      employmentType: _selectedEmploymentType.label,
      roleId: _selectedRoleId ?? '',
    );

    try {
      await ref.read(staffCreateControllerProvider.notifier).createStaff(staffModel);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final createStaffState = ref.watch(staffCreateControllerProvider);
    final isLoading = createStaffState is AsyncLoading;

    final designationsAsync = ref.watch(getDesignationControllerProvider);
    final departmentsAsync = ref.watch(getDepartmentProvider);
    final rolesAsync = ref.watch(getRolesControllerProvider);

    ref.listen(staffCreateControllerProvider, (previous, next){
      next.whenOrNull(
        data: (_) {
          AppSnackBar.success(context, "Staff added successfully");
          Navigator.pop(context);
        },
        error: (error, _) {
          AppBanner.warning(context, error.toString());
        },
      );
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Staff'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _firstNameController,
                decoration: const InputDecoration(labelText: 'First Name'),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _lastNameController,
                decoration: const InputDecoration(labelText: 'Last Name'),
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: const InputDecoration(labelText: 'Gender'),
                items: ['Male', 'Female', 'Other']
                    .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setState(() => _selectedGender = val);
                },
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Date of Birth'),
                subtitle: Text(_dob != null ? DateFormat.yMMMd().format(_dob!) : 'Select Date'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(context, true),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
                keyboardType: TextInputType.phone,
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                decoration: const InputDecoration(labelText: 'Email'),
                keyboardType: TextInputType.emailAddress,
                validator: (val) => val == null || val.isEmpty ? 'Required' : null,
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Joining Date'),
                subtitle: Text(_joiningDate != null ? DateFormat.yMMMd().format(_joiningDate!) : 'Select Date'),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _pickDate(context, false),
              ),
              const SizedBox(height: 16),
              designationsAsync.when(
                data: (list) => DropdownButtonFormField<String>(
                  value: _selectedDesignation,
                  decoration: const InputDecoration(labelText: 'Designation'),
                  items: list
                      .map((d) => DropdownMenuItem(value: d.id, child: Text(d.name)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedDesignation = val);
                  },
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                loading: () => const _DropdownPlaceholder(label: 'Designation (Loading...)'),
                error: (err, _) => _DropdownPlaceholder(label: 'Designation (Error: $err)'),
              ),
              const SizedBox(height: 16),
              departmentsAsync.when(
                data: (list) => DropdownButtonFormField<String>(
                  value: _selectedDepartment,
                  decoration: const InputDecoration(labelText: 'Department'),
                  items: list
                      .map((d) => DropdownMenuItem(value: d.id, child: Text(d.name)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedDepartment = val);
                  },
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                loading: () => const _DropdownPlaceholder(label: 'Department (Loading...)'),
                error: (err, _) => _DropdownPlaceholder(label: 'Department (Error: $err)'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<EmploymentType>(
                value: _selectedEmploymentType,
                decoration: const InputDecoration(labelText: 'Employment Type'),
                items: EmploymentType.values
                    .map((t) => DropdownMenuItem(value: t, child: Text(t.label)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedEmploymentType = val);
                  }
                },
              ),
              const SizedBox(height: 16),
              rolesAsync.when(
                data: (list) => DropdownButtonFormField<String>(
                  value: _selectedRoleId,
                  decoration: const InputDecoration(labelText: 'Role'),
                  items: list
                      .map((r) => DropdownMenuItem(value: r.id, child: Text(r.name)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedRoleId = val);
                  },
                  validator: (val) => val == null || val.isEmpty ? 'Required' : null,
                ),
                loading: () => const _DropdownPlaceholder(label: 'Role (Loading...)'),
                error: (err, _) => _DropdownPlaceholder(label: 'Role (Error: $err)'),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: isLoading ? null : _submit,
                child: isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Save Staff'),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _DropdownPlaceholder extends StatelessWidget {
  final String label;
  const _DropdownPlaceholder({required this.label});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: const SizedBox(
          width: 20,
          height: 20,
          child: Padding(
            padding: EdgeInsets.all(12.0),
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      items: const [],
      onChanged: null,
    );
  }
}
