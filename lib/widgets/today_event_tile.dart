import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';
import 'package:steve_flutter_project/services/shared_items_service.dart';

class TodayEventTile extends StatelessWidget {
  final SharedItem item;
  final VoidCallback onTap;

  const TodayEventTile({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          children: [
            const Icon(Icons.event, color: AppColors.textPrimary, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(item.title, style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w500)),
            ),
            if (item.timeRange != null && item.timeRange!.isNotEmpty)
              Text(item.timeRange!, style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}