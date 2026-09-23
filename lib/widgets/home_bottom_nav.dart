import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';

class HomeBottomNav extends StatefulWidget {
  final int selectedIndex;
  final void Function(int) onTabSelected;
  final VoidCallback onCameraTap;
  final bool isMessageLoading;
  final bool isPlannerActive;

  const HomeBottomNav({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
    required this.onCameraTap,
    this.isMessageLoading = false,
    this.isPlannerActive = false,
  });

  @override
  State<HomeBottomNav> createState() => _HomeBottomNavState();
}

class _HomeBottomNavState extends State<HomeBottomNav> with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  static const List<IconData> _icons = [
    Icons.home_rounded,
    Icons.favorite_border_rounded,
    Icons.message_outlined,
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    if (widget.isMessageLoading) _pulseController.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(HomeBottomNav oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isMessageLoading && !oldWidget.isMessageLoading) {
      _pulseController.repeat(reverse: true);
    } else if (!widget.isMessageLoading && oldWidget.isMessageLoading) {
      _pulseController.stop();
      _pulseController.value = 0;
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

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
                      alignment: Alignment(-1 + widget.selectedIndex.toDouble(), 0),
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
                        final isSelected = widget.selectedIndex == index;
                        final isMessageIcon = index == 2;

                        return Expanded(
                          child: GestureDetector(
                            onTap: () => widget.onTabSelected(index),
                            behavior: HitTestBehavior.opaque,
                            child: SizedBox(
                              height: 64,
                              child: isMessageIcon
                                  ? AnimatedBuilder(
                                      animation: _pulseController,
                                      builder: (context, child) {
                                        final scale = 1.0 + (_pulseController.value * 0.25);
                                        return Transform.scale(
                                          scale: scale,
                                          child: child,
                                        );
                                      },
                                      child: Icon(
                                        _icons[index],
                                        size: 24,
                                        color: isSelected ? AppColors.textPrimary : AppColors.textSecondary,
                                      ),
                                    )
                                  : Icon(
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
              onTap: widget.onCameraTap,
              child: Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.transparent,
                  border: Border.all(color: AppColors.glassBorder),
                ),
                child: Icon(
                  widget.isPlannerActive ? Icons.add : Icons.camera_alt_outlined,
                  color: AppColors.textPrimary,
                  size: 26,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}