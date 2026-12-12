import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../domain/entities/admission.dart';
import '../../providers/admission_form_provider.dart';

class AddressMedicalStep extends ConsumerWidget {
  const AddressMedicalStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(studentFormStateProvider);
    final notifier = ref.read(studentFormStateProvider.notifier);
    final textTheme = Theme.of(context).textTheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- ADDRESS SECTION ---
          Text("Address Information", style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          _buildAddressForm(
            context: context,
            title: "Current Address*",
            address: formState.currentAddress,
            onChanged: (Address val) => notifier.state = formState.copyWith(currentAddress: val),
          ),

          const SizedBox(height: 8),

          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text("Permanent address is same as current"),
            value: formState.sameAsCurrentAddress,
            onChanged: (val) {
              notifier.state = formState.copyWith(
                sameAsCurrentAddress: val,
                // If true, automatically copy current to permanent
                permanentAddress: val ? formState.currentAddress : formState.permanentAddress,
              );
            },
          ),

          if (!formState.sameAsCurrentAddress) ...[
            const SizedBox(height: 8),
            _buildAddressForm(
              context: context,
              title: "Permanent Address*",
              address: formState.permanentAddress,
              onChanged: (Address val) => notifier.state = formState.copyWith(permanentAddress: val),
            ),
          ],

          const Divider(height: 40),

          // --- MEDICAL SECTION ---
          Text("Medical Information", style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            initialValue: formState.medicalInfo.bloodGroup?.isEmpty ?? true ? null : formState.medicalInfo.bloodGroup,
            decoration: const InputDecoration(labelText: "Blood Group", border: OutlineInputBorder()),
            items: ["A+", "A-", "B+", "B-", "O+", "O-", "AB+", "AB-"]
                .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                .toList(),
            onChanged: (val) {
              final newMedical = formState.medicalInfo.copyWith(bloodGroup: val);
              notifier.state = formState.copyWith(medicalInfo: newMedical);
            },
          ),

          const SizedBox(height: 16),

          TextFormField(
            initialValue: formState.medicalInfo.allergies?.join(', '),
            decoration: const InputDecoration(
              labelText: "Allergies",
              hintText: "e.g. Peanuts, Penicillin (Comma separated)",
              border: OutlineInputBorder(),
            ),
            onChanged: (val) {
              final newMedical = formState.medicalInfo.copyWith(
                allergies: val.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
              );
              notifier.state = formState.copyWith(medicalInfo: newMedical);
            },
          ),

          const SizedBox(height: 16),

          TextFormField(
            initialValue: formState.medicalInfo.medicalConditions?.join(', '),
            decoration: const InputDecoration(
              labelText: "Medical Conditions",
              hintText: "e.g. Asthma, Diabetes (Comma separated)",
              border: OutlineInputBorder(),
            ),
            maxLines: 2,
            onChanged: (val) {
              final newMedical = formState.medicalInfo.copyWith(
                conditions: val.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
              );
              notifier.state = formState.copyWith(medicalInfo: newMedical);
            },
          ),
          const SizedBox(height: 16),

          const SizedBox(height: 16),

          TextFormField(
            initialValue: formState.medicalInfo.medicalNotes,
            decoration: const InputDecoration(
              labelText: "Medical Notes",
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
            onChanged: (val) {
              final newMedical = formState.medicalInfo.copyWith(medicalNotes: val);
              notifier.state = formState.copyWith(medicalInfo: newMedical);
            },
          ),

          const SizedBox(height: 100), // Space for FAB/Bottom Bar
        ],
      ),
    );
  }

  Widget _buildAddressForm({
    required BuildContext context,
    required String title,
    required Address address,
    required ValueChanged<Address> onChanged,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          TextFormField(
            initialValue: address.street,
            decoration: const InputDecoration(labelText: "Street", border: OutlineInputBorder()),
            onChanged: (val) => onChanged(address.copyWith(street: val)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: address.area,
                  decoration: const InputDecoration(labelText: "Area", border: OutlineInputBorder()),
                  onChanged: (val) => onChanged(address.copyWith(area: val)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: address.city,
                  decoration: const InputDecoration(labelText: "City", border: OutlineInputBorder()),
                  onChanged: (val) => onChanged(address.copyWith(city: val)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: address.district,
                  decoration: const InputDecoration(labelText: "District", border: OutlineInputBorder()),
                  onChanged: (val) => onChanged(address.copyWith(district: val)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: address.state,
                  decoration: const InputDecoration(labelText: "State", border: OutlineInputBorder()),
                  onChanged: (val) => onChanged(address.copyWith(state: val)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: address.pincode,
                  decoration: const InputDecoration(labelText: "Pincode", border: OutlineInputBorder()),
                  onChanged: (val) => onChanged(address.copyWith(pincode: val)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: address.homePhone,
                  decoration: const InputDecoration(labelText: "Home Phone", border: OutlineInputBorder()),
                  onChanged: (val) => onChanged(address.copyWith(homePhone: val)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}