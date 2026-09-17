import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:steve_flutter_project/screens/welcome/welcome_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:steve_flutter_project/theme/app_colors.dart';
import 'package:steve_flutter_project/widgets/home_bottom_nav.dart';
import 'package:steve_flutter_project/widgets/partner_avatar_card.dart';
import 'package:steve_flutter_project/widgets/avatar_picker_sheet.dart';
import 'package:steve_flutter_project/widgets/distance_pill.dart';
import 'package:steve_flutter_project/widgets/category_selector.dart';
import 'package:steve_flutter_project/widgets/event_list_item.dart';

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

  @override
  void initState() {
    super.initState();
    _loadPartnerName();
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
                          onTap: () async {
                            final picked = await showAvatarPickerSheet(context);
                            if (picked != null) {
                              setState(() => _partnerPhoto = File(picked.path));
                            }
                          },
                        ),
                        const SizedBox(height: 16),
                        const DistancePill(),
                        const SizedBox(height: 24),
                        CategorySelector(
                          month: 'September',
                          selectedIndex: _selectedCategory,
                          onCategorySelected: (index) {
                            setState(() => _selectedCategory = index);
                          },
                        ),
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
                        onTabSelected: (index) {
                          setState(() => _selectedTabIndex = index);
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