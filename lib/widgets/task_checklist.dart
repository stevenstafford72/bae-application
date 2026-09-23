import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';
import 'package:steve_flutter_project/services/shared_items_service.dart';

class TaskChecklist extends StatelessWidget {
  final List<TaskItem> tasks;
  final void Function(List<TaskItem>) onChanged;

  const TaskChecklist({super.key, required this.tasks, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final newTaskController = TextEditingController();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Task List (optional)', style: TextStyle(color: AppColors.textSecondary, fontSize: 13)),
        const SizedBox(height: 8),
        ...tasks.asMap().entries.map((entry) {
          final index = entry.key;
          final task = entry.value;
          return Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () {
                    final updated = List<TaskItem>.from(tasks);
                    updated[index] = TaskItem(text: task.text, done: !task.done);
                    onChanged(updated);
                  },
                  child: Icon(
                    task.done ? Icons.check_circle : Icons.circle_outlined,
                    color: task.done ? Colors.green.shade600 : AppColors.textSecondary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    task.text,
                    style: TextStyle(
                      color: task.done ? AppColors.textSecondary : AppColors.textPrimary,
                      decoration: task.done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    final updated = List<TaskItem>.from(tasks)..removeAt(index);
                    onChanged(updated);
                  },
                  child: Icon(Icons.close, size: 18, color: AppColors.textSecondary),
                ),
              ],
            ),
          );
        }),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: newTaskController,
                style: const TextStyle(color: AppColors.textPrimary),
                decoration: InputDecoration(
                  hintText: 'Add a task',
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add_circle, color: AppColors.textPrimary),
              onPressed: () {
                final text = newTaskController.text.trim();
                if (text.isEmpty) return;
                final updated = List<TaskItem>.from(tasks)..add(TaskItem(text: text, done: false));
                onChanged(updated);
                newTaskController.clear();
              },
            ),
          ],
        ),
      ],
    );
  }
}