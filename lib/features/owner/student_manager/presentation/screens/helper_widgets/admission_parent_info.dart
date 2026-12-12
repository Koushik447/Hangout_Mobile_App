import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/admission.dart';
import '../../providers/admission_form_provider.dart';

class ParentInfoStep extends ConsumerWidget {
  const ParentInfoStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(studentFormStateProvider);
    final notifier = ref.read(studentFormStateProvider.notifier);
    final colorScheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Parent/Guardian Details",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              TextButton.icon(
                onPressed: () => _addNewParent(ref),
                icon: const Icon(Icons.add),
                label: const Text("Add"),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (formState.parents.isEmpty)
            _buildEmptyState(colorScheme)
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: formState.parents.length,
              separatorBuilder: (context, index) => const SizedBox(height: 16),
              itemBuilder: (context, index) {
                return _ParentFormCard(
                  index: index,
                  parent: formState.parents[index],
                  onDelete: () => _removeParent(ref, index),
                  onUpdate: (updatedParent) => _updateParent(ref, index, updatedParent),
                );
              },
            ),
          const SizedBox(height: 80), // Space for bottom actions
        ],
      ),
    );
  }

  // --- Helper Methods to Manage List State ---

  void _addNewParent(WidgetRef ref) {
    final currentForm = ref.read(studentFormStateProvider);
    final isFirst = currentForm.parents.isEmpty;
    final isSecond = currentForm.parents.length == 1;
    
    final newParent = ParentEntity(
      firstName: '',
      lastName: '',
      phone: '',
      gender: isFirst ? 'Male' : (isSecond ? 'Female' : 'Other'),
      relationship: isFirst ? 'Father' : (isSecond ? 'Mother' : 'Guardian'),
      isPrimary: isFirst, // First one is primary
      isEmergencyContact: isFirst,
    );

    ref.read(studentFormStateProvider.notifier).state = currentForm.copyWith(
      parents: [...currentForm.parents, newParent],
    );
  }

  void _removeParent(WidgetRef ref, int index) {
    final currentForm = ref.read(studentFormStateProvider);
    final newList = [...currentForm.parents]..removeAt(index);
    ref.read(studentFormStateProvider.notifier).state = currentForm.copyWith(parents: newList);
  }

  void _updateParent(WidgetRef ref, int index, ParentEntity updatedParent) {
    final currentForm = ref.read(studentFormStateProvider);
    final newList = [...currentForm.parents];
    newList[index] = updatedParent;
    ref.read(studentFormStateProvider.notifier).state = currentForm.copyWith(parents: newList);
  }

  Widget _buildEmptyState(ColorScheme colorScheme) {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text("No parents added yet. Please add at least one primary contact."),
      ),
    );
  }
}

class _ParentFormCard extends StatelessWidget {
  final int index;
  final ParentEntity parent;
  final VoidCallback onDelete;
  final Function(ParentEntity) onUpdate;

  const _ParentFormCard({
    required this.index,
    required this.parent,
    required this.onDelete,
    required this.onUpdate,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header: Number and Delete
            Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  child: Text("${index + 1}", style: const TextStyle(fontSize: 12)),
                ),
                const SizedBox(width: 12),
                Text(
                  "${parent.relationship} Details",
                  style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                ),
                const Spacer(),
                if (index > 0) // Don't allow deleting the first parent if required
                  IconButton(
                    onPressed: onDelete,
                    icon: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
                  ),
              ],
            ),
            const Divider(height: 24),

            // First Name and Last Name
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: parent.firstName,
                    decoration: const InputDecoration(labelText: "First Name*", border: OutlineInputBorder()),
                    onChanged: (val) => onUpdate(parent.copyWith(firstName: val)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: parent.lastName,
                    decoration: const InputDecoration(labelText: "Last Name*", border: OutlineInputBorder()),
                    onChanged: (val) => onUpdate(parent.copyWith(lastName: val)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Phone & Relationship
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: parent.phone,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(labelText: "Phone*", border: OutlineInputBorder()),
                    onChanged: (val) => onUpdate(parent.copyWith(phone: val)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: parent.relationship,
                    decoration: const InputDecoration(labelText: "Relation*", border: OutlineInputBorder()),
                    items: ['Father', 'Mother', 'Guardian', 'Grandfather', 'Grandmother', 'Uncle', 'Aunt', 'Other']
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => onUpdate(parent.copyWith(relationship: val ?? '')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Email & Aadhaar
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: parent.email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: "Email", border: OutlineInputBorder()),
                    onChanged: (val) => onUpdate(parent.copyWith(email: val)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: parent.aadhaarNumber,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Aadhaar No.", border: OutlineInputBorder()),
                    onChanged: (val) => onUpdate(parent.copyWith(aadhaarNumber: val)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Education & Occupation
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: parent.education,
                    decoration: const InputDecoration(labelText: "Education", border: OutlineInputBorder()),
                    onChanged: (val) => onUpdate(parent.copyWith(education: val)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    initialValue: parent.occupation,
                    decoration: const InputDecoration(labelText: "Occupation", border: OutlineInputBorder()),
                    onChanged: (val) => onUpdate(parent.copyWith(occupation: val)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Annual Income & Gender
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    initialValue: parent.annualIncome,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: "Annual Income", prefixText: "₹", border: OutlineInputBorder()),
                    onChanged: (val) => onUpdate(parent.copyWith(annualIncome: val)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: parent.gender,
                    decoration: const InputDecoration(labelText: "Gender*", border: OutlineInputBorder()),
                    items: ["Male", "Female", "Other"]
                        .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                        .toList(),
                    onChanged: (val) => onUpdate(parent.copyWith(gender: val ?? 'Male')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Toggles: Primary and Emergency
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Set as Primary Contact"),
              value: parent.isPrimary,
              onChanged: (val) => onUpdate(parent.copyWith(isPrimary: val)),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text("Emergency Contact"),
              value: parent.isEmergencyContact,
              onChanged: (val) => onUpdate(parent.copyWith(isEmergencyContact: val)),
            ),
          ],
        ),
      ),
    );
  }
}