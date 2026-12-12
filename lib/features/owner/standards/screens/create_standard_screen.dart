import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/standard_provider.dart';
import 'widgets/staff_selection_dialog.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/presentation/providers/get_staff_controller.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/domain/entities/staff.dart';

class SectionFormData {
  String name = '';
  int capacity = 40;
  bool isActive = true;
  String? classTeacherId;
  List<String> coClassTeacherIds = [];
}

class CreateStandardScreen extends ConsumerStatefulWidget {
  const CreateStandardScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<CreateStandardScreen> createState() => _CreateStandardScreenState();
}

class _CreateStandardScreenState extends ConsumerState<CreateStandardScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _nameController = TextEditingController();
  final _displayOrderController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<SectionFormData> _sections = [SectionFormData()..name = 'A'];

  @override
  void dispose() {
    _nameController.dispose();
    _displayOrderController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _addSection() {
    setState(() {
      final nextChar = String.fromCharCode('A'.codeUnitAt(0) + _sections.length);
      _sections.add(SectionFormData()..name = nextChar);
    });
  }

  void _removeSection(int index) {
    if (_sections.length > 1) {
      setState(() {
        _sections.removeAt(index);
      });
    }
  }

  Future<void> _selectStaff(BuildContext context, SectionFormData section, bool isMulti) async {
    final result = await showDialog<List<String>>(
      context: context,
      builder: (context) => StaffSelectionDialog(
        isMultiSelect: isMulti,
        initialSelectedIds: isMulti 
            ? section.coClassTeacherIds 
            : (section.classTeacherId != null ? [section.classTeacherId!] : []),
      ),
    );

    if (result != null) {
      setState(() {
        if (isMulti) {
          section.coClassTeacherIds = result;
        } else {
          section.classTeacherId = result.isNotEmpty ? result.first : null;
        }
      });
    }
  }

  String _getStaffName(String id, List<Staff> staffs) {
    try {
      return staffs.firstWhere((s) => s.id == id).fullName;
    } catch (e) {
      return 'Unknown';
    }
  }

  void _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final data = {
      "name": _nameController.text.trim(),
      "displayOrder": int.tryParse(_displayOrderController.text.trim()) ?? 1,
      "description": _descriptionController.text.trim(),
      "sections": _sections.map((s) => {
        "name": s.name,
        "capacity": s.capacity,
        "classTeacher": s.classTeacherId,
        "coClassTeachers": s.coClassTeacherIds,
        "isActive": s.isActive,
      }).toList(),
    };

    final success = await ref.read(createStandardProvider.notifier).createStandard(data);

    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Standard created successfully!')),
      );
      ref.refresh(standardsListProvider);
      Navigator.of(context).pop();
    } else if (mounted) {
      final error = ref.read(createStandardProvider).error;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error?.toString() ?? 'Failed to create standard')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final staffs = ref.watch(getStaffsProvider).value ?? [];
    final createState = ref.watch(createStandardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Standard'),
        actions: [
          if (createState.isLoading)
            const Center(child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)),
            ))
          else
            IconButton(
              icon: const Icon(Icons.check),
              onPressed: _submit,
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Standard Name (e.g., Class 10)'),
              validator: (v) => v == null || v.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _displayOrderController,
              decoration: const InputDecoration(labelText: 'Display Order (e.g., 10)'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: 'Description'),
              maxLines: 2,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Sections', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: _addSection,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Section'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ..._sections.asMap().entries.map((entry) {
              final index = entry.key;
              final section = entry.value;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Section ${index + 1}', style: const TextStyle(fontWeight: FontWeight.bold)),
                          if (_sections.length > 1)
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeSection(index),
                            ),
                        ],
                      ),
                      TextFormField(
                        initialValue: section.name,
                        decoration: const InputDecoration(labelText: 'Section Name (e.g., A)'),
                        onChanged: (v) => section.name = v,
                        validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        initialValue: section.capacity.toString(),
                        decoration: const InputDecoration(labelText: 'Capacity (e.g., 40)'),
                        keyboardType: TextInputType.number,
                        onChanged: (v) => section.capacity = int.tryParse(v) ?? 40,
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        title: const Text('Is Active'),
                        value: section.isActive,
                        onChanged: (val) {
                          setState(() {
                            section.isActive = val;
                          });
                        },
                        contentPadding: EdgeInsets.zero,
                      ),
                      const SizedBox(height: 8),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Class Teacher'),
                        subtitle: Text(
                          section.classTeacherId != null
                              ? _getStaffName(section.classTeacherId!, staffs)
                              : 'None selected',
                        ),
                        trailing: const Icon(Icons.edit),
                        onTap: () => _selectStaff(context, section, false),
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Co-Class Teachers'),
                        subtitle: Text(
                          section.coClassTeacherIds.isNotEmpty
                              ? section.coClassTeacherIds.map((id) => _getStaffName(id, staffs)).join(', ')
                              : 'None selected',
                        ),
                        trailing: const Icon(Icons.edit),
                        onTap: () => _selectStaff(context, section, true),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }
}
