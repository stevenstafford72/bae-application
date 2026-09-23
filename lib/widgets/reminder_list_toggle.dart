import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';

class ReminderListToggle extends StatelessWidget {
  final bool viewingMine;
  final String partnerName;
  final VoidCallback onToggle;

  const ReminderListToggle({
    super.key,
    required this.viewingMine,
    required this.partnerName,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.swap_horiz, size: 16, color: AppColors.textSecondary),
            const SizedBox(width: 6),
            Text(
              viewingMine ? 'My List' : "$partnerName's List",
              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}