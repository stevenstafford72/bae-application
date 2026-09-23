import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:steve_flutter_project/screens/welcome/welcome_screen.dart';
import 'package:steve_flutter_project/screens/planner/planner_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';
import 'package:steve_flutter_project/utils/date_labels.dart';
import 'package:steve_flutter_project/widgets/home_bottom_nav.dart';
import 'package:steve_flutter_project/widgets/partner_avatar_card.dart';
import 'package:steve_flutter_project/widgets/avatar_picker_sheet.dart';
import 'package:steve_flutter_project/widgets/location_card.dart';
import 'package:steve_flutter_project/widgets/category_selector.dart';
import 'package:steve_flutter_project/widgets/item_card.dart';
import 'package:steve_flutter_project/widgets/today_event_tile.dart';
import 'package:steve_flutter_project/widgets/add_item_sheet.dart';
import 'package:steve_flutter_project/widgets/dismissible_item_wrapper.dart';
import 'package:steve_flutter_project/widgets/reminder_list_toggle.dart';
import 'package:steve_flutter_project/services/messaging_service.dart';
import 'package:steve_flutter_project/services/native_messaging_service.dart';
import 'package:steve_flutter_project/services/location_service.dart';
import 'package:steve_flutter_project/services/avatar_service.dart';
import 'package:steve_flutter_project/services/shared_items_service.dart';
import 'package:steve_flutter_project/widgets/partner_phone_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<String> _categoryTypes = ['event', 'date', 'reminder'];

  String _partnerName = '...';
  String? _myId;
  String? _partnerId;
  bool _viewingMyReminders = true;
  int _selectedTabIndex = 0;
  int _selectedCategory = 0;
  File? _partnerPhoto;
  String? _partnerPhotoUrl;
  bool _isMessageLoading = false;
  LocationStatus? _locationStatus;
  List<SharedItem> _items = [];
  bool _isLoadingItems = false;

  @override
  void initState() {
    super.initState();
    _myId = Supabase.instance.client.auth.currentUser?.id;
    _loadPartnerName();
    _loadPartnerId();
    _loadLocationStatus();
    _loadAvatarUrl();
    _loadItems();
  }

  @override
  void dispose() {
    LocationService.stopPeriodicUpdates();
    super.dispose();
  }

  Future<void> _loadPartnerName() async {
    try {
      final result = await Supabase.instance.client.rpc('get_partner_name');
      if (!mounted) return;
      setState(() {
        _partnerName = (result as String?) ?? 'Partner';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _partnerName = 'Partner');
    }
  }

  Future<void> _loadPartnerId() async {
    try {
      final info = await SharedItemsService.getPartnerInfo();
      if (!mounted) return;
      setState(() => _partnerId = info?.id);
    } catch (_) {}
  }

  Future<void> _loadAvatarUrl() async {
    try {
      final url = await AvatarService.getMyAvatarUrl();
      if (!mounted) return;
      setState(() => _partnerPhotoUrl = url);
    } catch (_) {}
  }

  Future<void> _loadLocationStatus() async {
    try {
      await LocationService.ensureFreshLocation();
      final status = await LocationService.getStatus();
      if (!mounted) return;
      setState(() => _locationStatus = status);
    } catch (_) {}
  }

  Future<void> _loadItems() async {
    setState(() => _isLoadingItems = true);
    try {
      final items = await SharedItemsService.getItems(_categoryTypes[_selectedCategory]);
      if (!mounted) return;
      setState(() => _items = items);
    } catch (_) {
      if (!mounted) return;
      setState(() => _items = []);
    } finally {
      if (mounted) setState(() => _isLoadingItems = false);
    }
  }

  List<SharedItem> get _displayItems {
    final type = _categoryTypes[_selectedCategory];

    if (type == 'reminder') {
      final targetId = _viewingMyReminders ? _myId : _partnerId;
      return _items.where((i) => i.assignedTo == targetId).toList();
    }

    if (type != 'event') return _items;

    final now = DateTime.now();
    return _items.where((i) {
      final d = i.itemDate;
      return d != null && d.year == now.year && d.month == now.month && d.day == now.day;
    }).toList();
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

  Future<void> _handleShareLocationTap() async {
    final success = await LocationService.requestPermissionAndEnable();
    if (!mounted) return;
    if (success) {
      await _loadLocationStatus();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Location permission is needed to share your location')),
      );
    }
  }

  Future<void> _handleNavigateTap() async {
    final lat = _locationStatus?.partnerLat;
    final lng = _locationStatus?.partnerLng;
    if (lat == null || lng == null) return;
    final uri = Uri.parse('https://maps.apple.com/?daddr=$lat,$lng&dirflg=d');
    await launchUrl(uri);
  }

  Future<void> _handleAvatarTap() async {
    final picked = await showAvatarPickerSheet(context);
    if (picked == null) return;
    final file = File(picked.path);
    setState(() => _partnerPhoto = file);
    try {
      final url = await AvatarService.uploadAndSaveAvatar(file);
      if (!mounted) return;
      setState(() => _partnerPhotoUrl = url);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save photo. Please try again.')),
      );
    }
  }

  Future<void> _handleMessageTap() async {
    setState(() => _isMessageLoading = true);
    try {
      final phone = await MessagingService.getPartnerPhoneNumber();
      if (!mounted) return;
      if (phone == null || phone.isEmpty) {
        final entered = await showPartnerPhoneSheet(context);
        if (entered != null && entered.isNotEmpty) {
          await MessagingService.savePartnerPhoneNumber(entered);
          await _launchMessaging(entered);
        }
      } else {
        await _launchMessaging(phone);
      }
    } finally {
      if (mounted) setState(() => _isMessageLoading = false);
    }
  }

  Future<void> _launchMessaging(String phone) async {
    if (!kIsWeb && Platform.isIOS) {
      final result = await NativeMessagingService.showMessageCompose(recipient: phone);
      if (result.startsWith('error') || result == 'failed') {
        await _launchSms(phone);
      }
    } else {
      await _launchSms(phone);
    }
  }

  Future<void> _launchSms(String phone) async {
    final uri = Uri(scheme: 'sms', path: phone);
    try {
      final launched = await launchUrl(uri);
      if (!launched) throw 'Could not launch Messages';
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Messages app')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEventsTab = _categoryTypes[_selectedCategory] == 'event';
    final isReminderTab = _categoryTypes[_selectedCategory] == 'reminder';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),

              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.glassFill,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.settings, color: AppColors.textPrimary, size: 20),
                          onPressed: () async {
                            await Supabase.instance.client.auth.signOut();
                            if (!context.mounted) return;
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(builder: (context) => const WelcomeScreen()),
                              (route) => false,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      _partnerName,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary),
                    ),
                  ),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(30),
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.glassFill,
                          shape: BoxShape.circle,
                          border: Border.all(color: AppColors.glassBorder),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.notifications_none, color: AppColors.textPrimary, size: 20),
                          onPressed: () {},
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Expanded(
                child: Stack(
                  children: [
                    IndexedStack(
                      index: _selectedTabIndex,
                      children: [
                        Column(
                          children: [
                            PartnerAvatarCard(
                              imageFile: _partnerPhoto,
                              imageUrl: _partnerPhotoUrl,
                              batteryPercent: _locationStatus?.partnerBattery,
                              onTap: _handleAvatarTap,
                            ),
                            const SizedBox(height: 16),
                            LocationCard(
                              mySharing: _locationStatus?.mySharing ?? false,
                              partnerSharing: _locationStatus?.partnerSharing ?? false,
                              distanceMiles: _locationStatus?.distanceMiles,
                              onShareTap: _handleShareLocationTap,
                              onNavigateTap: _handleNavigateTap,
                            ),
                            const SizedBox(height: 24),
                            CategorySelector(
                              month: 'September',
                              selectedIndex: _selectedCategory,
                              onCategorySelected: (index) {
                                setState(() => _selectedCategory = index);
                                _loadItems();
                              },
                            ),
                            const SizedBox(height: 14),
                            if (isEventsTab)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: Text(
                                  'Today, ${formatFullDate(DateTime.now())}',
                                  style: TextStyle(
                                    color: AppColors.textSecondary,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            if (isReminderTab && _partnerId != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: ReminderListToggle(
                                  viewingMine: _viewingMyReminders,
                                  partnerName: _partnerName,
                                  onToggle: () => setState(() => _viewingMyReminders = !_viewingMyReminders),
                                ),
                              ),
                            Expanded(
                              child: _isLoadingItems
                                  ? const Center(child: CircularProgressIndicator())
                                  : _displayItems.isEmpty
                                      ? Center(
                                          child: Text(
                                            isEventsTab ? 'No events today' : 'Nothing here yet',
                                            style: TextStyle(color: AppColors.textSecondary),
                                          ),
                                        )
                                      : ListView(
                                          padding: const EdgeInsets.only(bottom: 90),
                                          children: _displayItems.map((item) {
                                            if (isEventsTab) {
                                              return DismissibleItemWrapper(
                                                itemId: item.id,
                                                onDelete: () async {
                                                  await SharedItemsService.deleteItem(item.id);
                                                  _loadItems();
                                                },
                                                child: TodayEventTile(
                                                  item: item,
                                                  onTap: () => _openAddOrEditSheet(existingItem: item),
                                                ),
                                              );
                                            }
                                            final type = _categoryTypes[_selectedCategory];
                                            return ItemCard(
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
                                          }).toList(),
                                        ),
                            ),
                          ],
                        ),

                        PlannerPanel(onClose: () => setState(() => _selectedTabIndex = 0)),
                      ],
                    ),

                    if (_selectedTabIndex == 0)
                      Positioned(
                        right: 4,
                        bottom: 100,
                        child: GestureDetector(
                          onTap: () => _openAddOrEditSheet(),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: AppColors.buttonBackground,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.15),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(Icons.add, color: AppColors.buttonText, size: 26),
                          ),
                        ),
                      ),

                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 12,
                      child: HomeBottomNav(
                        selectedIndex: _selectedTabIndex,
                        isMessageLoading: _isMessageLoading,
                        isPlannerActive: _selectedTabIndex == 1,
                        onTabSelected: (index) {
                          if (index == 2) {
                            _handleMessageTap();
                          } else {
                            setState(() => _selectedTabIndex = index);
                          }
                        },
                        onCameraTap: () {
                          if (_selectedTabIndex == 1) {
                            _openAddOrEditSheet();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}