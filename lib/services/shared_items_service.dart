import 'package:supabase_flutter/supabase_flutter.dart';

class TaskItem {
  final String text;
  final bool done;

  TaskItem({required this.text, required this.done});

  factory TaskItem.fromMap(Map<String, dynamic> map) {
    return TaskItem(text: map['text'] as String, done: map['done'] as bool? ?? false);
  }

  Map<String, dynamic> toMap() => {'text': text, 'done': done};
}

class PartnerInfo {
  final String id;
  final String name;

  PartnerInfo({required this.id, required this.name});
}

class SharedItem {
  final String id;
  final String title;
  final String? notes;
  final String? location;
  final DateTime? itemDate;
  final String? timeRange;
  final bool isDone;
  final List<TaskItem> tasks;
  final String? assignedTo;

  SharedItem({
    required this.id,
    required this.title,
    this.notes,
    this.location,
    this.itemDate,
    this.timeRange,
    required this.isDone,
    this.tasks = const [],
    this.assignedTo,
  });

  factory SharedItem.fromMap(Map<String, dynamic> map) {
    final rawTasks = map['tasks'] as List<dynamic>? ?? [];
    return SharedItem(
      id: map['id'] as String,
      title: map['title'] as String,
      notes: map['notes'] as String?,
      location: map['location'] as String?,
      itemDate: map['item_date'] != null ? DateTime.parse(map['item_date'] as String) : null,
      timeRange: map['time_range'] as String?,
      isDone: map['is_done'] as bool? ?? false,
      tasks: rawTasks.map((t) => TaskItem.fromMap(t as Map<String, dynamic>)).toList(),
      assignedTo: map['assigned_to'] as String?,
    );
  }
}

class SharedItemsService {
  static Future<void> createItem({
    required String type,
    required String title,
    String? notes,
    String? location,
    DateTime? itemDate,
    String? timeRange,
    String? assignedTo,
  }) async {
    await Supabase.instance.client.rpc('create_shared_item', params: {
      'p_type': type,
      'p_title': title,
      'p_notes': notes,
      'p_location': location,
      'p_item_date': itemDate?.toIso8601String().split('T').first,
      'p_time_range': timeRange,
      'p_assigned_to': assignedTo,
    });
  }

  static Future<void> updateItem({
    required String id,
    required String title,
    String? notes,
    String? location,
    DateTime? itemDate,
    String? timeRange,
    required List<TaskItem> tasks,
    String? assignedTo,
  }) async {
    await Supabase.instance.client.rpc('update_shared_item', params: {
      'p_id': id,
      'p_title': title,
      'p_notes': notes,
      'p_location': location,
      'p_item_date': itemDate?.toIso8601String().split('T').first,
      'p_time_range': timeRange,
      'p_tasks': tasks.map((t) => t.toMap()).toList(),
      'p_assigned_to': assignedTo,
    });
  }

  static Future<List<SharedItem>> getItems(String type) async {
    final result = await Supabase.instance.client.rpc('get_shared_items', params: {'p_type': type});
    return (result as List).map((row) => SharedItem.fromMap(row as Map<String, dynamic>)).toList();
  }

  static Future<void> toggleReminderDone(String id) async {
    await Supabase.instance.client.rpc('toggle_reminder_done', params: {'p_id': id});
  }

  static Future<void> deleteItem(String id) async {
    await Supabase.instance.client.rpc('delete_shared_item', params: {'p_id': id});
  }

  static Future<PartnerInfo?> getPartnerInfo() async {
    final result = await Supabase.instance.client.rpc('get_partner_info');
    final list = result as List;
    if (list.isEmpty) return null;
    final row = list.first as Map<String, dynamic>;
    return PartnerInfo(id: row['id'] as String, name: row['name'] as String? ?? 'Partner');
  }
}