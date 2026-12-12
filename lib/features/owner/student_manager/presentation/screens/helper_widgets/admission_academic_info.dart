import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:intl/intl.dart';

import '../../../domain/entities/admission.dart'; // newly added import
import '../../providers/admission_form_provider.dart';

class AcademicStep extends ConsumerWidget {
  const AcademicStep({super.key});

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
          Text(
            "Admission Details",
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          // --- Admission Class & Date Row ---
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: formState.admissionClass,
                  decoration: const InputDecoration(
                    labelText: "Admission Class*",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      notifier.state = formState.copyWith(admissionClass: val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: formState.admissionDate,
                      firstDate: DateTime(2020),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      notifier.state = formState.copyWith(
                        admissionDate: picked,
                      );
                    }
                  },
                  child: IgnorePointer(
                    child: TextFormField(
                      key: ValueKey(
                        formState.admissionDate,
                      ), // Rebuild when date changes
                      initialValue: DateFormat(
                        'yyyy-MM-dd',
                      ).format(formState.admissionDate),
                      decoration: const InputDecoration(
                        labelText: "Admission Date*",
                        suffixIcon: Icon(Icons.calendar_today),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // --- Standard ID & Academic Year ID ---
          // Note: In a real app, these would likely be dropdowns fetched from an API
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: formState.currentStandard,
                  decoration: const InputDecoration(
                    labelText: "Standard ID*",
                    hintText: "Class ID",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      notifier.state = formState.copyWith(currentStandard: val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: formState.academicYear,
                  decoration: const InputDecoration(
                    labelText: "Academic Year ID*",
                    hintText: "Year ID",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      notifier.state = formState.copyWith(academicYear: val),
                ),
              ),
            ],
          ),

          const Divider(height: 40),

          // --- TRANSFER STUDENT SECTION ---
          Text(
            "Transfer Information",
            style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),

          TextFormField(
            initialValue: formState.previousSchool?.name,
            decoration: const InputDecoration(
              labelText: "Previous School Name*",
              border: OutlineInputBorder(),
            ),
            onChanged: (val) => _updateSchool(notifier, formState, name: val),
          ),
          const SizedBox(height: 16),
          TextFormField(
            initialValue: formState.previousSchool?.address,
            decoration: const InputDecoration(
              labelText: "School Address",
              border: OutlineInputBorder(),
            ),
            onChanged: (val) =>
                _updateSchool(notifier, formState, address: val),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: formState.previousSchool?.board,
                  decoration: const InputDecoration(
                    labelText: "Board (e.g. CBSE)",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      _updateSchool(notifier, formState, board: val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: formState.previousSchool?.lastClassAttended,
                  decoration: const InputDecoration(
                    labelText: "Last Class",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) => _updateSchool(
                    notifier,
                    formState,
                    lastClassAttended: val,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: formState.previousSchool?.yearOfPassing,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "Year of Passing",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      _updateSchool(notifier, formState, yearOfPassing: val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  initialValue: formState.previousSchool?.reasonForLeaving,
                  decoration: const InputDecoration(
                    labelText: "Reason for leaving",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      _updateSchool(notifier, formState, reasonForLeaving: val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: formState.previousSchool?.tcNumber,
                  decoration: const InputDecoration(
                    labelText: "TC Number",
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (val) =>
                      _updateSchool(notifier, formState, tcNumber: val),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null) {
                      _updateSchool(
                        notifier,
                        formState,
                        tcDate: DateFormat('yyyy-MM-dd').format(picked),
                      );
                    }
                  },
                  child: IgnorePointer(
                    child: TextFormField(
                      key: ValueKey(formState.previousSchool?.tcDate),
                      initialValue: formState.previousSchool?.tcDate,
                      decoration: const InputDecoration(
                        labelText: "TC Date",
                        suffixIcon: Icon(Icons.calendar_today),
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  void _updateSchool(
    StateController<StudentRegistration> notifier,
    StudentRegistration formState, {
    String? name,
    String? address,
    String? board,
    String? lastClassAttended,
    String? yearOfPassing,
    String? reasonForLeaving,
    String? tcNumber,
    String? tcDate,
  }) {
    final currentSchool = formState.previousSchool ?? PreviousSchool();
    notifier.state = formState.copyWith(
      previousSchool: currentSchool.copyWith(
        name: name,
        address: address,
        board: board,
        lastClassAttended: lastClassAttended,
        yearOfPassing: yearOfPassing,
        reasonForLeaving: reasonForLeaving,
        tcNumber: tcNumber,
        tcDate: tcDate,
      ),
    );
  }
}
