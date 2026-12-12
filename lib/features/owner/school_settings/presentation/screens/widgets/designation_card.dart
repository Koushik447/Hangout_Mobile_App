import 'package:flutter/material.dart';
import 'package:acadion_mobile_app/features/owner/school_settings/domain/entities/designation.dart';

class DesignationCard extends StatelessWidget {
  final Designation designation;
  final VoidCallback? onTap;

  const DesignationCard({
    super.key,
    required this.designation,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colorScheme.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        splashColor: colorScheme.primary.withOpacity(.08),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: colorScheme.onSurface.withOpacity(.07),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              /// Header
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colorScheme.onSurface.withOpacity(.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.badge_outlined,
                      color: colorScheme.onSurface,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          designation.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 2),

                        Text(
                          'Code: ${designation.code}  •  Level: ${designation.level}',
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurface.withOpacity(.45),
                            letterSpacing: .4,
                          ),
                        ),
                      ],
                    ),
                  ),

                  _StatusBadge(
                    isActive: designation.isActive,
                  ),
                ],
              ),

              if (designation.description.isNotEmpty) ...[
                const SizedBox(height: 14),

                Text(
                  designation.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface.withOpacity(.65),
                    height: 1.4,
                  ),
                ),
              ],

              const SizedBox(height: 14),

              Row(
                children: [
                  if (designation.departmentName.isNotEmpty) ...[
                    _InfoChip(
                      label: designation.departmentName,
                      icon: Icons.business_outlined,
                    ),
                    const SizedBox(width: 8),
                  ],

                  _InfoChip(
                    label: designation.isTeachingStaff ? 'Teaching' : 'Non-Teaching',
                    icon: designation.isTeachingStaff ? Icons.school_outlined : Icons.corporate_fare_outlined,
                  ),

                  if (designation.isDefault) ...[
                    const SizedBox(width: 8),
                    const _InfoChip(
                      label: 'Default',
                      icon: Icons.push_pin_outlined,
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isActive;

  const _StatusBadge({
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.withOpacity(.10)
            : Colors.red.withOpacity(.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: isActive ? Colors.green : Colors.red,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;
  final IconData? icon;

  const _InfoChip({
    required this.label,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: colorScheme.onSurface.withOpacity(.05),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(
              icon,
              size: 13,
              color: colorScheme.onSurface.withOpacity(.55),
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: colorScheme.onSurface.withOpacity(.7),
            ),
          ),
        ],
      ),
    );
  }
}
