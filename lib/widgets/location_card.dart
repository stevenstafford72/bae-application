import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';

class LocationCard extends StatelessWidget {
  final bool mySharing;
  final bool partnerSharing;
  final double? distanceMiles;
  final VoidCallback onShareTap;
  final VoidCallback onNavigateTap;

  const LocationCard({
    super.key,
    required this.mySharing,
    required this.partnerSharing,
    required this.distanceMiles,
    required this.onShareTap,
    required this.onNavigateTap,
  });

  @override
  Widget build(BuildContext context) {
    if (!mySharing) {
      return GestureDetector(
        onTap: onShareTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.location_on_outlined, size: 16, color: AppColors.textPrimary),
              SizedBox(width: 6),
              Text('Share Location', style: TextStyle(fontSize: 13, color: AppColors.textPrimary)),
            ],
          ),
        ),
      );
    }

    if (!partnerSharing) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Text(
          'Waiting for partner to share',
          style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
        ),
      );
    }

    final miles = distanceMiles ?? 0;
    final estimatedMinutes = ((miles / 40) * 60).round();

    return GestureDetector(
      onTap: onNavigateTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: AppColors.glassBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${miles.toStringAsFixed(1)} mi', style: const TextStyle(fontSize: 15, color: AppColors.textPrimary)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Text('|', style: TextStyle(color: AppColors.textSecondary)),
            ),
            Text('~$estimatedMinutes min drive', style: const TextStyle(fontSize: 15, color: AppColors.textPrimary)),
          ],
        ),
      ),
    );
  }
}