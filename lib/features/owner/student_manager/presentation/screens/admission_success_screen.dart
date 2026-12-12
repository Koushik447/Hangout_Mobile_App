import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/router/app_router.dart';

import '../providers/admission_form_provider.dart';
import 'admission_screen.dart';

class AdmissionSuccessScreen extends ConsumerWidget {
  final String studentName;

  const AdmissionSuccessScreen({
    super.key,
    required this.studentName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // --- ANIMATED CHECKMARK ---
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: Colors.green,
                  size: 80,
                ),
              ),

              const SizedBox(height: 32),

              // --- SUCCESS TEXT ---
              Text(
                "Admission Successful!",
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Student $studentName has been successfully enrolled in your school.",
                textAlign: TextAlign.center,
                style: textTheme.bodyLarge?.copyWith(
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),

              const SizedBox(height: 40),

              // --- ADMISSION DETAILS CARD ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceVariant.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: _buildDetailRow("Status", "Active / Enrolled", textTheme, isStatus: true),
              ),

              const SizedBox(height: 60),

              // --- ACTIONS ---
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Reset the form state for the next student
                    ref.invalidate(studentFormStateProvider);
                    // Go back to dashboard (or use pushNamedAndRemoveUntil)
                    context.go(AppRouter.dashboard);
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Back to Dashboard"),
                ),
              ),

              const SizedBox(height: 16),

              TextButton.icon(
                onPressed: () {
                  // Reset form and go back to the first step of registration
                  ref.invalidate(studentFormStateProvider);
                  context.pushReplacement(AppRouter.admission);
                },
                icon: const Icon(Icons.person_add_alt_1),
                label: const Text("Add Another Student"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, TextTheme textTheme, {bool isStatus = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        Text(
          value,
          style: textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: isStatus ? Colors.green : null,
          ),
        ),
      ],
    );
  }
}