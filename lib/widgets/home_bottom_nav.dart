import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';

class HomeBottomNav extends StatelessWidget {
  final int selectedIndex;
  final void Function(int) onTabSelected;
  final VoidCallback onCameraTap;

  const HomeBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onCameraTap,
  });

  static const List<IconData> _icons = [
    Icons.home_rounded,
    Icons.favorite_border_rounded,
    Icons.message_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                height: 64,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(32),
                  color: Colors.transparent,
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Stack(
                  children: [
                    AnimatedAlign(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      alignment: Alignment(-1 + selectedIndex.toDouble(), 0),
                      child: FractionallySizedBox(
                        widthFactor: 1 / _icons.length,
                        child: Container(
                          margin: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.glassHighlight,
                            borderRadius: BorderRadius.circular(26),
                            border: Border.all(color: AppColors.glassBorder),
                          ),
                        ),
                      ),
                    ),
                    Row(
                      children: List.generate(_icons.length, (index) {
                        final isSelected = selectedIndex == index;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => onTabSelected(index),
                            behavior: HitTestBehavior.opaque,
                            child: SizedBox(
                              height: 64,
                              child: Icon(
                                _icons[index],
                                size: 24,
                                color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: GestureDetector(
              onTap: onCameraTap,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: const Icon(Icons.camera_alt_outlined, color: AppColors.textPrimary, size: 26),
              ),
            ),
          ),
        ),
      ],
    );
  }
}