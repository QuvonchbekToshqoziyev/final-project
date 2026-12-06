import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Color-coded status pill badge used across bookings, requests, and presence indicators.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.tone,
  });

  final String label;
  final StatusTone tone;

  factory StatusBadge.fromStatus(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'accepted':
      case 'available':
        return StatusBadge(label: _titleCase(status), tone: StatusTone.success);
      case 'checked_in':
      case 'completed':
        return StatusBadge(
          label: status == 'checked_in' ? 'Checked In' : 'Completed',
          tone: StatusTone.info,
        );
      case 'pending':
      case 'in_meeting':
        return StatusBadge(
          label: status == 'in_meeting' ? 'In Meeting' : 'Pending',
          tone: StatusTone.warning,
        );
      case 'cancelled':
      case 'declined':
      case 'away':
        return StatusBadge(label: _titleCase(status), tone: StatusTone.danger);
      default:
        return StatusBadge(label: _titleCase(status), tone: StatusTone.neutral);
    }
  }

  static String _titleCase(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg) = switch (tone) {
      StatusTone.success => (AppTheme.emeraldSuccess.withValues(alpha: 0.14), AppTheme.emeraldSuccess),
      StatusTone.warning => (AppTheme.amberWarning.withValues(alpha: 0.14), AppTheme.amberWarning),
      StatusTone.danger => (AppTheme.crimsonDanger.withValues(alpha: 0.14), AppTheme.crimsonDanger),
      StatusTone.info => (AppTheme.skyAccent.withValues(alpha: 0.14), AppTheme.skyAccent),
      StatusTone.neutral => (Colors.grey.withValues(alpha: 0.15), Colors.grey.shade700),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

enum StatusTone { success, warning, danger, info, neutral }
