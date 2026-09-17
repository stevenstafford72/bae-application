import 'dart:io';
import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';

class PartnerAvatarCard extends StatelessWidget {
  final int batteryPercent;
  final File? imageFile;
  final VoidCallback onTap;

  const PartnerAvatarCard({
    super.key,
    this.batteryPercent = 79,
    this.imageFile,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 180,
        height: 200,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.surface,
                image: imageFile != null
                    ? DecorationImage(image: FileImage(imageFile!), fit: BoxFit.cover)
                    : null,
              ),
              child: imageFile == null
                  ? Icon(Icons.add_a_photo_outlined, size: 40, color: AppColors.textSecondary)
                  : null,
            ),
            Positioned(
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.shade600,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.background, width: 2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.bolt, color: Colors.white, size: 16),
                    const SizedBox(width: 2),
                    Text(
                      '$batteryPercent%',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}