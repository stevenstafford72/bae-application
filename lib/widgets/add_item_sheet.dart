import 'package:flutter/material.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';
import 'package:steve_flutter_project/services/shared_items_service.dart';
import 'package:steve_flutter_project/widgets/task_checklist.dart';

Future<bool?> showAddItemSheet(
  BuildContext context,
  String type, {
  SharedItem? existingItem,
  String? currentUserId,
  String? partnerId,
  String? partnerName,
  String? defaultAssignedTo,
}) async {
  final titleController = TextEditingController(text: existingItem?.title ?? '');
  final notesController = TextEditingController(text: existingItem?.notes ?? '');
  final locationController = TextEditingController(text: existingItem?.location ?? '');
  final timeRangeController = TextEditingController(text: existingItem?.timeRange ?? '');
  DateTime? selectedDate = existingItem?.itemDate;
  List<TaskItem> tasks = List<TaskItem>.from(existingItem?.tasks ?? []);
  String? selectedAssignee = existingItem?.assignedTo ?? defaultAssignedTo ?? currentUserId;

  final label = type == 'event' ? 'Event' : type == 'date' ? 'Date' : 'Reminder';
  final isEditing = existingItem != null;

  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.background,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (sheetContext) {
      bool isSaving = false;

      return StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 24,
              right: 24,
              top: 24,
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isEditing ? 'Edit $label' : 'New $label',
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                  ),
                  const SizedBox(height: 20),

                  if (type == 'reminder' && currentUserId != null && partnerId != null) ...[
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setSheetState(() => selectedAssignee = currentUserId),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selectedAssignee == currentUserId ? AppColors.buttonBackground : AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                'For me',
                                style: TextStyle(
                                  color: selectedAssignee == currentUserId ? AppColors.buttonText : AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setSheetState(() => selectedAssignee = partnerId),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: selectedAssignee == partnerId ? AppColors.buttonBackground : AppColors.surface,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                'For ${partnerName ?? 'partner'}',
                                style: TextStyle(
                                  color: selectedAssignee == partnerId ? AppColors.buttonText : AppColors.textPrimary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  TextField(
                    controller: titleController,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Title',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 12),

                  TextField(
                    controller: notesController,
                    maxLines: 3,
                    style: const TextStyle(color: AppColors.textPrimary),
                    decoration: InputDecoration(
                      labelText: 'Notes (optional)',
                      filled: true,
                      fillColor: AppColors.surface,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                    ),
                  ),

                  if (type == 'date') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: locationController,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Location (optional)',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                  ],

                  if (type != 'reminder') ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: timeRangeController,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Time (optional, e.g. 8pm - TBD)',
                        filled: true,
                        fillColor: AppColors.surface,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: sheetContext,
                          initialDate: selectedDate ?? DateTime.now(),
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setSheetState(() => selectedDate = picked);
                      },
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16)),
                        child: Text(
                          selectedDate == null
                              ? 'Pick a date'
                              : '${selectedDate!.month}/${selectedDate!.day}/${selectedDate!.year}',
                          style: const TextStyle(color: AppColors.textPrimary),
                        ),
                      ),
                    ),
                  ],

                  if (type == 'event') ...[
                    const SizedBox(height: 16),
                    TaskChecklist(
                      tasks: tasks,
                      onChanged: (updated) => setSheetState(() => tasks = updated),
                    ),
                  ],

                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: isSaving
                        ? null
                        : () async {
                            if (titleController.text.trim().isEmpty) return;
                            setSheetState(() => isSaving = true);
                            try {
                              if (isEditing) {
                                await SharedItemsService.updateItem(
                                  id: existingItem.id,
                                  title: titleController.text.trim(),
                                  notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                                  location: locationController.text.trim().isEmpty ? null : locationController.text.trim(),
                                  itemDate: selectedDate,
                                  timeRange: timeRangeController.text.trim().isEmpty ? null : timeRangeController.text.trim(),
                                  tasks: tasks,
                                  assignedTo: type == 'reminder' ? selectedAssignee : null,
                                );
                              } else {
                                await SharedItemsService.createItem(
                                  type: type,
                                  title: titleController.text.trim(),
                                  notes: notesController.text.trim().isEmpty ? null : notesController.text.trim(),
                                  location: locationController.text.trim().isEmpty ? null : locationController.text.trim(),
                                  itemDate: selectedDate,
                                  timeRange: timeRangeController.text.trim().isEmpty ? null : timeRangeController.text.trim(),
                                  assignedTo: type == 'reminder' ? selectedAssignee : null,
                                );
                              }
                              if (sheetContext.mounted) Navigator.pop(sheetContext, true);
                            } catch (e) {
                              setSheetState(() => isSaving = false);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30.0)),
                      minimumSize: const Size(double.infinity, 50),
                      backgroundColor: AppColors.buttonBackground,
                      foregroundColor: AppColors.buttonText,
                    ),
                    child: isSaving
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(isEditing ? 'Save Changes' : 'Save $label'),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}