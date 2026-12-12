import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/domain/entities/staff.dart';
import 'package:acadion_mobile_app/features/owner/staff_manager/presentation/providers/get_staff_controller.dart';

class StaffSelectionDialog extends ConsumerStatefulWidget {
  final bool isMultiSelect;
  final List<String> initialSelectedIds;

  const StaffSelectionDialog({
    Key? key,
    this.isMultiSelect = false,
    this.initialSelectedIds = const [],
  }) : super(key: key);

  @override
  ConsumerState<StaffSelectionDialog> createState() => _StaffSelectionDialogState();
}

class _StaffSelectionDialogState extends ConsumerState<StaffSelectionDialog> {
  String _searchQuery = '';
  late List<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = List.from(widget.initialSelectedIds);
  }

  @override
  Widget build(BuildContext context) {
    final staffsAsyncValue = ref.watch(getStaffsProvider);

    return AlertDialog(
      title: const Text('Select Staff'),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              decoration: const InputDecoration(
                hintText: 'Search by first name or last name',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
            ),
            const SizedBox(height: 10),
            Expanded(
              child: staffsAsyncValue.when(
                data: (staffs) {
                  final filteredStaffs = staffs.where((staff) {
                    final fullName = staff.fullName.toLowerCase();
                    return fullName.contains(_searchQuery);
                  }).toList();

                  if (filteredStaffs.isEmpty) {
                    return const Center(child: Text('No staff found.'));
                  }

                  return ListView.builder(
                    itemCount: filteredStaffs.length,
                    itemBuilder: (context, index) {
                      final staff = filteredStaffs[index];
                      final isSelected = _selectedIds.contains(staff.id);
                      
                      final departmentName = staff.departmentData?.name ?? staff.department;
                      final roleName = staff.roleData?.name ?? staff.role;

                      return ListTile(
                        leading: widget.isMultiSelect
                            ? Checkbox(
                                value: isSelected,
                                onChanged: (value) {
                                  setState(() {
                                    if (value == true) {
                                      _selectedIds.add(staff.id);
                                    } else {
                                      _selectedIds.remove(staff.id);
                                    }
                                  });
                                },
                              )
                            : null,
                        title: Text(staff.fullName),
                        subtitle: Text('$roleName - $departmentName'),
                        trailing: !widget.isMultiSelect && isSelected
                            ? const Icon(Icons.check, color: Colors.blue)
                            : null,
                        onTap: () {
                          if (widget.isMultiSelect) {
                            setState(() {
                              if (isSelected) {
                                _selectedIds.remove(staff.id);
                              } else {
                                _selectedIds.add(staff.id);
                              }
                            });
                          } else {
                            Navigator.of(context).pop([staff.id]);
                          }
                        },
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => const Center(child: Text('Error loading staff')),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (widget.isMultiSelect)
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(_selectedIds),
            child: const Text('Done'),
          ),
      ],
    );
  }
}
