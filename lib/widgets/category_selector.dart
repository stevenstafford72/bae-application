import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';

class CategorySelector extends StatelessWidget {
  final String month;
  final int selectedIndex;
  final void Function(int) onCategorySelected;

  const CategorySelector({
    super.key,
    required this.month,
    required this.selectedIndex,
    required this.onCategorySelected,
  });

  static const List<String> _categories = ['Events', 'Dates', 'Reminder'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            month,
            style: const TextStyle(
              fontSize: 16,
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: AppColors.glassBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(_categories.length * 2 - 1, (i) {
              if (i.isOdd) {
                return Container(
                  height: 18,
                  width: 1,
                  color: AppColors.glassBorder,
                );
              }
              final index = i ~/ 2;
              final isSelected = selectedIndex == index;
              return GestureDetector(
                onTap: () => onCategorySelected(index),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: Text(
                    _categories[index],
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}