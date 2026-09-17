import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    const maroon = Color(0xFF6B2C3E);

    return Row(
      children: [
        Expanded(
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTab(icon: Icons.home_rounded, label: 'Home', index: 0),
                _buildTab(icon: Icons.circle, label: 'Live', index: 1),
                _buildTab(icon: Icons.play_arrow_rounded, label: 'Message', index: 2),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        GestureDetector(
          onTap: onCameraTap,
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(Icons.camera_alt_outlined, color: maroon, size: 26),
          ),
        ),
      ],
    );
  }

  Widget _buildTab({required IconData icon, required String label, required int index}) {
    const maroon = Color(0xFF6B2C3E);
    final isSelected = selectedIndex == index;

    return GestureDetector(
      onTap: () => onTabSelected(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: isSelected ? Colors.blue : maroon.withOpacity(0.4)),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              color: isSelected ? Colors.blue : maroon.withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }
}