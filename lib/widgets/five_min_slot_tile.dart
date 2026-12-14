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
    final disabled = slot.isBooked;
    final bgColor = disabled
        ? Colors.grey.withValues(alpha: 0.15)
        : isSelected
            ? AppTheme.navyPrimary
            : Colors.white;
    final borderColor = disabled
        ? Colors.grey.shade300
        : isSelected
            ? AppTheme.navyPrimary
            : AppTheme.skyAccent.withValues(alpha: 0.45);
    final textColor = disabled
        ? Colors.grey
        : isSelected
            ? Colors.white
            : AppTheme.navyPrimary;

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
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                disabled ? 'Booked' : '5 min',
                style: TextStyle(
                  color: disabled
                      ? Colors.grey
                      : isSelected
                          ? Colors.white70
                          : AppTheme.emeraldSuccess,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
