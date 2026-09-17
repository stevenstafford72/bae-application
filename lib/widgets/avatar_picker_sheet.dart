import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';

Future<XFile?> showAvatarPickerSheet(BuildContext context) async {
  return showModalBottomSheet<XFile?>(
    context: context,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Choose a photo',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
              ),
              const SizedBox(height: 20),

              ListTile(
                leading: const Icon(Icons.photo_library_outlined, color: AppColors.textPrimary),
                title: const Text('Choose from Library', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () async {
                  final picker = ImagePicker();
                  final picked = await picker.pickImage(source: ImageSource.gallery);
                  if (sheetContext.mounted) Navigator.pop(sheetContext, picked);
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined, color: AppColors.textPrimary),
                title: const Text('Take Photo', style: TextStyle(color: AppColors.textPrimary)),
                onTap: () async {
                  final picker = ImagePicker();
                  final picked = await picker.pickImage(source: ImageSource.camera);
                  if (sheetContext.mounted) Navigator.pop(sheetContext, picked);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}