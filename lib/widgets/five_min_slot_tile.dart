import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/office_slot.dart';

/// Interactive tile representing one 5-minute office-hour slot.
class FiveMinSlotTile extends StatelessWidget {
  const FiveMinSlotTile({
    super.key,
    required this.slot,
    required this.isSelected,
    required this.onTap,
  });

  final OfficeSlot slot;
  final bool isSelected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final disabled = slot.isBooked;
    final bgColor = disabled
        ? scheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : isSelected
            ? scheme.primary
            : scheme.surfaceContainerLow;
    final borderColor = disabled
        ? scheme.outlineVariant
        : isSelected
            ? scheme.primary
            : AppTheme.skyAccent.withValues(alpha: 0.55);
    final textColor = disabled
        ? scheme.onSurfaceVariant
        : isSelected
            ? scheme.onPrimary
            : scheme.onSurface;
    final subColor = disabled
        ? scheme.onSurfaceVariant
        : isSelected
            ? scheme.onPrimary.withValues(alpha: 0.8)
            : AppTheme.emeraldSuccess;

    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: disabled ? null : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                slot.startTime,
                style: TextStyle(
                  color: textColor,
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                  decoration: disabled ? TextDecoration.lineThrough : null,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    disabled
                        ? Icons.lock_outline
                        : isSelected
                            ? Icons.check_circle
                            : Icons.circle,
                    size: disabled || isSelected ? 11 : 7,
                    color: subColor,
                  ),
                  const SizedBox(width: 3),
                  Text(
                    disabled ? 'Booked' : '5 min',
                    style: TextStyle(
                      color: subColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
