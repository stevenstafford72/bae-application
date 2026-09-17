import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';

class DistancePill extends StatelessWidget {
  final String distance;
  final String travelInfo;

  const DistancePill({
    super.key,
    this.distance = '4.5 mi',
    this.travelInfo = 'Drive 20 mins',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.glassBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(distance, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text('|', style: TextStyle(color: AppColors.textSecondary)),
          ),
          Text(travelInfo, style: const TextStyle(fontSize: 15, color: AppColors.textPrimary)),
        ],
      ),
    );
  }
}