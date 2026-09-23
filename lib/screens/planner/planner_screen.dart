import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';
import 'package:steve_flutter_project/widgets/month_calendar.dart';
import 'package:steve_flutter_project/widgets/item_card.dart';
import 'package:steve_flutter_project/widgets/add_item_sheet.dart';
import 'package:steve_flutter_project/widgets/dismissible_item_wrapper.dart';
import 'package:steve_flutter_project/widgets/reminder_list_toggle.dart';
import 'package:steve_flutter_project/services/shared_items_service.dart';

const _monthNamesFull = [
  'January', 'February', 'March', 'April', 'May', 'June',
  'July', 'August', 'September', 'October', 'November', 'December'
];
const _monthNamesShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
];

class PlannerPanel extends StatefulWidget {
  final VoidCallback onClose;

  const PlannerPanel({super.key, required this.onClose});

  @override
  State<PlannerPanel> createState() => _PlannerPanelState();
}

class _PlannerPanelState extends State<PlannerPanel> {
  static const List<String> _categoryTypes = ['event', 'date', 'reminder'];
  static const List<String> _categoryLabels = ['Events', 'Dates', 'Reminders'];

  int _selectedCategory = 0;
  final DateTime _displayedMonth = DateTime.now();
  DateTime? _selectedDate;
  List<SharedItem> _allItems = [];
  bool _isLoading = false;
  String? _myId;
  String? _partnerId;
  String _partnerName = 'Partner';
  bool _viewingMyReminders = true;

  @override
  void initState() {
    super.initState();
    _myId = Supabase.instance.client.auth.currentUser?.id;
    _loadPartnerInfo();
    _loadItems();
  }

  Future<void> _loadPartnerInfo() async {
    try {
      final info = await SharedItemsService.getPartnerInfo();
      if (!mounted) return;
      setState(() {
        _partnerId = info?.id;
        _partnerName = info?.name ?? 'Partner';
      });
    } catch (_) {}
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    try {
      final items = await SharedItemsService.getItems(_categoryTypes[_selectedCategory]);
      if (!mounted) return;
      setState(() => _allItems = items);
    } catch (_) {
      if (!mounted) return;
      setState(() => _allItems = []);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  bool get _isReminderTab => _categoryTypes[_selectedCategory] == 'reminder';

  List<SharedItem> get _visibleItems {
    var items = _allItems;

    if (_isReminderTab) {
      final targetId = _viewingMyReminders ? _myId : _partnerId;
      items = items.where((i) => i.assignedTo == targetId).toList();
    }

    if (_selectedDate == null) return items;
    return items.where((item) {
      final d = item.itemDate;
      return d != null &&
          d.year == _selectedDate!.year &&
          d.month == _selectedDate!.month &&
          d.day == _selectedDate!.day;
    }).toList();
  }

  Set<int> get _markedDays {
    return _allItems
        .where((item) =>
            item.itemDate != null &&
            item.itemDate!.year == _displayedMonth.year &&
            item.itemDate!.month == _displayedMonth.month)
        .map((item) => item.itemDate!.day)
        .toSet();
  }

  String get _headerLabel {
    if (_selectedDate == null) {
      return _monthNamesFull[_displayedMonth.month - 1];
    }
    return '${_monthNamesShort[_selectedDate!.month - 1]} ${_selectedDate!.day}th';
  }

  Future<void> _openAddOrEditSheet({SharedItem? existingItem}) async {
    final type = _categoryTypes[_selectedCategory];
    final saved = await showAddItemSheet(
      context,
      type,
      existingItem: existingItem,
      currentUserId: _myId,
      partnerId: _partnerId,
      partnerName: _partnerName,
      defaultAssignedTo: type == 'reminder' ? (_viewingMyReminders ? _myId : _partnerId) : null,
    );
    if (saved == true) _loadItems();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          color: AppColors.background,
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      const SizedBox(width: 44),
                      Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedDate = null),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              _headerLabel,
                              style: const TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),

                  const SizedBox(height: 12),

                  if (_selectedDate == null)
                    MonthCalendar(
                      month: _displayedMonth,
                      selectedDate: _selectedDate,
                      markedDays: _markedDays,
                      onDaySelected: (date) => setState(() => _selectedDate = date),
                    ),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: List.generate(_categoryLabels.length, (index) {
                        final isSelected = _selectedCategory == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() => _selectedCategory = index);
                            _loadItems();
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            child: Text(
                              _categoryLabels[index],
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

                  const SizedBox(height: 16),

                  if (_isReminderTab && _partnerId != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: ReminderListToggle(
                        viewingMine: _viewingMyReminders,
                        partnerName: _partnerName,
                        onToggle: () => setState(() => _viewingMyReminders = !_viewingMyReminders),
                      ),
                    ),

                  Expanded(
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : _visibleItems.isEmpty
                            ? Center(
                                child: Text('Nothing here yet', style: TextStyle(color: AppColors.textSecondary)),
                              )
                            : ListView(
                                padding: const EdgeInsets.only(bottom: 100),
                                children: _visibleItems.map((item) {
                                  final type = _categoryTypes[_selectedCategory];
                                  final card = ItemCard(
                                    item: item,
                                    type: type,
                                    onTap: type != 'reminder'
                                        ? () => _openAddOrEditSheet(existingItem: item)
                                        : null,
                                    onToggleDone: type == 'reminder'
                                        ? () async {
                                            await SharedItemsService.toggleReminderDone(item.id);
                                            _loadItems();
                                          }
                                        : null,
                                  );

                                  if (type == 'event') {
                                    return DismissibleItemWrapper(
                                      itemId: item.id,
                                      onDelete: () async {
                                        await SharedItemsService.deleteItem(item.id);
                                        _loadItems();
                                      },
                                      child: card,
                                    );
                                  }
                                  return card;
                                }).toList(),
                              ),
                  ),
                ],
              ),
            ),
          ),
        ),


      ],
    );
  }
}