import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';

class MonthCalendar extends StatelessWidget {
  final DateTime month;
  final DateTime? selectedDate;
  final Set<int> markedDays;
  final void Function(DateTime) onDaySelected;

  const MonthCalendar({
    super.key,
    required this.month,
    required this.selectedDate,
    required this.markedDays,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final firstDayOfMonth = DateTime(month.year, month.month, 1);
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    final leadingEmptyCount = firstDayOfMonth.weekday % 7;
    final today = DateTime.now();

    final cells = <Widget>[];
    for (int i = 0; i < leadingEmptyCount; i++) {
      cells.add(const SizedBox.shrink());
    }

    for (int day = 1; day <= daysInMonth; day++) {
      final date = DateTime(month.year, month.month, day);
      final isToday = date.year == today.year && date.month == today.month && date.day == today.day;
      final isSelected = selectedDate != null &&
          date.year == selectedDate!.year &&
          date.month == selectedDate!.month &&
          date.day == selectedDate!.day;
      final hasItems = markedDays.contains(day);

      cells.add(
        GestureDetector(
          onTap: () => onDaySelected(date),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? AppColors.textPrimary
                      : isToday
                          ? Colors.red.shade400
                          : Colors.transparent,
                ),
                child: Text(
                  '$day',
                  style: TextStyle(
                    color: (isSelected || isToday) ? AppColors.buttonText : AppColors.textPrimary,
                    fontWeight: (isToday || isSelected) ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ),
              const SizedBox(height: 3),
              hasItems
                  ? Container(
                      width: 4,
                      height: 4,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.textSecondary),
                    )
                  : const SizedBox(height: 4),
            ],
          ),
        ),
      );
    }

    const weekdayLabels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: weekdayLabels
              .map((l) => Text(
                    l,
                    style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold, fontSize: 12),
                  ))
              .toList(),
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: cells,
        ),
      ],
    );
  }
}