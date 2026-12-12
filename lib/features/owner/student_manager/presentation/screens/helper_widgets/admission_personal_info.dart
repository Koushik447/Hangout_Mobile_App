import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart'; // Add intl to your pubspec.yaml for date formatting
import '../../providers/admission_form_provider.dart';

class PersonalInfoStep extends ConsumerWidget {
  const PersonalInfoStep({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 1. Watch the current form state
    final formState = ref.watch(studentFormStateProvider);
    final notifier = ref.read(studentFormStateProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Personal Details",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          // --- First Name ---
          TextFormField(
            initialValue: formState.firstName,
            decoration: const InputDecoration(
              labelText: "First Name*",
              border: OutlineInputBorder(),
            ),
            onChanged: (val) =>
                notifier.state = formState.copyWith(firstName: val),
          ),
          const SizedBox(height: 16),

          // --- Middle & Last Name ---
          TextFormField(
            initialValue: formState.lastName,
            decoration: const InputDecoration(
              labelText: "Last Name*",
              border: OutlineInputBorder(),
            ),
            onChanged: (val) =>
                notifier.state = formState.copyWith(lastName: val),
          ),

          const SizedBox(height: 16),

          // --- Gender Dropdown ---
          DropdownButtonFormField<String>(
            value: formState.gender,
            decoration: const InputDecoration(
              labelText: "Gender*",
              border: OutlineInputBorder(),
            ),
            items: [
              "Male",
              "Female",
              "Other",
            ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (val) {
              if (val != null) {
                notifier.state = formState.copyWith(gender: val);
              }
            },
          ),
          const SizedBox(height: 16),

          // --- Date of Birth Picker ---
          TextFormField(
            controller: TextEditingController(
              text: DateFormat('yyyy-MM-dd').format(formState.dateOfBirth),
            ),
            decoration: const InputDecoration(
              labelText: "Date of Birth*",
              suffixIcon: Icon(Icons.calendar_month),
              border: OutlineInputBorder(),
            ),
            readOnly: true,
            onTap: () async {
              DateTime? pickedDate = await showDatePicker(
                context: context,
                initialDate: formState.dateOfBirth,
                firstDate: DateTime(1900),
                lastDate: DateTime.now(),
              );
              if (pickedDate != null) {
                notifier.state = formState.copyWith(dateOfBirth: pickedDate);
              }
            },
          ),
          const SizedBox(height: 16),

          // --- Religion & Caste Row ---
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: formState.religion,
                  decoration: const InputDecoration(
                    labelText: "Religion*",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      notifier.state = formState.copyWith(religion: val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: formState.caste,
                  decoration: const InputDecoration(
                    labelText: "Caste",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      notifier.state = formState.copyWith(caste: val),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // --- Category Dropdown ---
          DropdownButtonFormField<String>(
            value: formState.category,
            decoration: const InputDecoration(
              labelText: "Category*",
              border: OutlineInputBorder(),
            ),
            items: ['General', 'OBC', 'SC', 'ST', 'EWS', 'Other'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
            onChanged: (val) {
              if (val != null) {
                notifier.state = formState.copyWith(category: val);
              }
            },
          ),

          const SizedBox(height: 16),

          // --- Identification Documents ---
          TextFormField(
            initialValue: formState.aadhaarNumber,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "Aadhaar Number*",
              border: OutlineInputBorder(),
            ),
            onChanged: (val) =>
                notifier.state = formState.copyWith(aadhaarNumber: val),
          ),

          const SizedBox(height: 16),

          TextFormField(
            initialValue: formState.birthCertificateNumber,
            decoration: const InputDecoration(
              labelText: "Birth Certificate No.",
              border: OutlineInputBorder(),
            ),
            onChanged: (val) => notifier.state = formState.copyWith(
              birthCertificateNumber: val,
            ),
          ),

          const SizedBox(height: 100),
        ],
      ),
    );
  }
}
