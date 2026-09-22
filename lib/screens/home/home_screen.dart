import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:steve_flutter_project/screens/welcome/welcome_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';
import 'package:steve_flutter_project/widgets/home_bottom_nav.dart';
import 'package:steve_flutter_project/widgets/partner_avatar_card.dart';
import 'package:steve_flutter_project/widgets/avatar_picker_sheet.dart';
import 'package:steve_flutter_project/widgets/location_card.dart';
import 'package:steve_flutter_project/widgets/category_selector.dart';
import 'package:steve_flutter_project/widgets/event_list_item.dart';
import 'package:steve_flutter_project/services/messaging_service.dart';
import 'package:steve_flutter_project/services/native_messaging_service.dart';
import 'package:steve_flutter_project/services/location_service.dart';
import 'package:steve_flutter_project/services/avatar_service.dart';
import 'package:steve_flutter_project/widgets/partner_phone_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _partnerName = '...';
  int _selectedTabIndex = 0;
  int _selectedCategory = 0;
  File? _partnerPhoto;
  String? _partnerPhotoUrl;
  bool _isMessageLoading = false;
  LocationStatus? _locationStatus;

  @override
  void initState() {
    super.initState();
    _loadPartnerName();
    _loadLocationStatus();
    _loadAvatarUrl();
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

  Future<void> _loadAvatarUrl() async {
    try {
      final url = await AvatarService.getMyAvatarUrl();
      if (!mounted) return;
      setState(() => _partnerPhotoUrl = url);
    } catch (_) {
      // No avatar saved yet — fine, the circle just shows the placeholder icon
    }
  }

  Future<void> _loadLocationStatus() async {
    try {
      await LocationService.ensureFreshLocation();
      final status = await LocationService.getStatus();
      if (!mounted) return;
      setState(() => _locationStatus = status);
    } catch (_) {
      // Leave _locationStatus null — the card just shows the share prompt
    }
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
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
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
                          onPressed: () {
                            // Notifications — built later
                          },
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
                          },
                        ),
                        Divider(color: AppColors.glassBorder, height: 1, thickness: 1),
                        Expanded(
                          child: ListView(
                            padding: const EdgeInsets.only(top: 16, bottom: 90),
                            children: const [
                              EventListItem(
                                icon: Icons.favorite,
                                title: 'Wedding',
                                subtitle: 'Going to my cousins',
                                dateLine1: 'Sept 12th',
                                dateLine2: 'Saturday',
                              ),
                              EventListItem(
                                icon: Icons.wine_bar,
                                title: 'Date night',
                                subtitle: 'Going to movies in the park',
                                dateLine1: 'Sept 15th',
                                dateLine2: 'Tuesday',
                              ),
                              EventListItem(
                                icon: Icons.wine_bar,
                                title: 'Family BBQ',
                                subtitle: 'Granny House @1pm',
                                dateLine1: 'Sept 25th',
                                dateLine2: 'Thursday',
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 12,
                      child: HomeBottomNav(
                        selectedIndex: _selectedTabIndex,
                        isMessageLoading: _isMessageLoading,
                        onTabSelected: (index) {
                          if (index == 2) {
                            _handleMessageTap();
                          } else {
                            setState(() => _selectedTabIndex = index);
                          }
                        },
                        onCameraTap: () {
                          // Camera logic comes later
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