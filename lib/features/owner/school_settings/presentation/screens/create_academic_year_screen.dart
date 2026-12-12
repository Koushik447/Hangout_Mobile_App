import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/create_academic_year.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dashboard/presentation/providers/owner_profile_controller.dart';
import '../../../dashboard/presentation/providers/active_school_controller.dart';
import '../providers/academic_year_controller.dart';

class CreateAcademicYearScreen extends ConsumerStatefulWidget {
  const CreateAcademicYearScreen({super.key});

  @override
  ConsumerState<CreateAcademicYearScreen> createState() =>
      _CreateAcademicYearScreenState();
}

class _CreateAcademicYearScreenState
    extends ConsumerState<CreateAcademicYearScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;

  bool _isCurrent = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickStartDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _startDate = pickedDate;
      });
    }
  }

  Future<void> _pickEndDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _startDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        _endDate = pickedDate;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    if (_startDate == null) {
      _showMessage('Please select start date');
      return;
    }

    if (_endDate == null) {
      _showMessage('Please select end date');
      return;
    }

    if (_endDate!.isBefore(_startDate!)) {
      _showMessage('End date cannot be before start date');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final activeSchool = ref.read(activeSchoolControllerProvider);
    final schoolId = activeSchool?.id;

    if (schoolId == null || schoolId.isEmpty) {
      _showMessage('No active school selected');
      setState(() {
        _isLoading = false;
      });
      return;
    }

    final academicYear = AcademicYear(
      name: _nameController.text.trim(),
      startDate: _startDate!,
      endDate: _endDate!,
      isCurrent: _isCurrent,
      schoolId: schoolId,
    );

    final response = await ref
        .read(academicYearProvider.notifier)
        .createAcademicYear(academicYear);

    setState(() {
      _isLoading = false;
    });

    if (response.success) {
      _showMessage('Academic year created successfully');
      Navigator.pop(context);
    } else {
      _showMessage(response.message ?? 'Something went wrong');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select Date';

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final width = size.width;

    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1024;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Academic Year'),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isTablet ? 700 : 500,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 16 : 24,
                vertical: 20,
              ),
              child: Card(
                elevation: 2,
                child: Padding(
                  padding: EdgeInsets.all(isMobile ? 16 : 24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Academic Year Details',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge,
                        ),

                        const SizedBox(height: 24),

                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Academic Year Name',
                            border: OutlineInputBorder(),
                            hintText: '2025-2026',
                          ),
                          validator: (value) {
                            if (value == null ||
                                value.trim().isEmpty) {
                              return 'Please enter academic year name';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 20),

                        LayoutBuilder(
                          builder: (context, constraints) {
                            final isWide = constraints.maxWidth > 500;

                            if (isWide) {
                              return Row(
                                children: [
                                  Expanded(
                                    child: _DateField(
                                      label: 'Start Date',
                                      value: _formatDate(_startDate),
                                      onTap: _pickStartDate,
                                    ),
                                  ),

                                  const SizedBox(width: 16),

                                  Expanded(
                                    child: _DateField(
                                      label: 'End Date',
                                      value: _formatDate(_endDate),
                                      onTap: _pickEndDate,
                                    ),
                                  ),
                                ],
                              );
                            }

                            return Column(
                              children: [
                                _DateField(
                                  label: 'Start Date',
                                  value: _formatDate(_startDate),
                                  onTap: _pickStartDate,
                                ),

                                const SizedBox(height: 16),

                                _DateField(
                                  label: 'End Date',
                                  value: _formatDate(_endDate),
                                  onTap: _pickEndDate,
                                ),
                              ],
                            );
                          },
                        ),

                        const SizedBox(height: 12),

                        SwitchListTile(
                          value: _isCurrent,
                          onChanged: (value) {
                            setState(() {
                              _isCurrent = value;
                            });
                          },
                          title: const Text(
                            'Set as Current Academic Year',
                          ),
                          contentPadding: EdgeInsets.zero,
                        ),

                        const SizedBox(height: 30),

                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed:
                            _isLoading ? null : _submit,
                            child: _isLoading
                                ? const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                              CircularProgressIndicator(
                                strokeWidth: 2,
                              ),
                            )
                                : const Text(
                              'Create Academic Year',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DateField extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateField({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Text(value),
      ),
    );
  }
}