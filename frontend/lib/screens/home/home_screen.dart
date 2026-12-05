import 'package:flutter/material.dart';

import '../../models/city.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../city/choose_city_screen.dart';
import '../preferences/travel_preferences_screen.dart';
import '../explore/explore_screen.dart';
import '../../models/user.dart';
import '../profile/profile_screen.dart';
import '../favorite/favorite_screen.dart';

class HomeScreen extends StatefulWidget {
  final User? user;

  const HomeScreen({super.key, this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  int _favoriteRefreshKey = 0;
  int _exploreRefreshKey = 0;
  String? _initialExploreCategory;

  List<City> _cities = [];
  bool _isLoading = true;
  String? _errorMessage;

  void _openCategory(String categoryName) {
    final categoryMap = {
      'Alam': 'Alam & Pegunungan',
      'Pantai': 'Pantai & Bahari',
      'Budaya': 'Budaya & Sejarah',
      'Kuliner': 'Kuliner',
      'Hiburan': 'Hiburan & Rekreasi',
      'Religi': 'Religi',
    };

    setState(() {
      _selectedIndex = 1;
      _initialExploreCategory = categoryMap[categoryName];
      _exploreRefreshKey++;
    });
  }

  final List<Map<String, dynamic>> categories = [
    {
      'name': 'Alam',
      'icon': Icons.terrain_rounded,
      'color': AppColors.softSage,
      'iconColor': AppColors.sage,
    },
    {
      'name': 'Pantai',
      'icon': Icons.beach_access_rounded,
      'color': Color(0xFFEAF1F8),
      'iconColor': Color(0xFF6397B5),
    },
    {
      'name': 'Budaya',
      'icon': Icons.account_balance_rounded,
      'color': Color(0xFFF9EFE3),
      'iconColor': Color(0xFFB58B5B),
    },
    {
      'name': 'Kuliner',
      'icon': Icons.restaurant_rounded,
      'color': AppColors.softOrange,
      'iconColor': AppColors.orange,
    },
    {
      'name': 'Hiburan',
      'icon': Icons.attractions_rounded,
      'color': Color(0xFFF1EBF7),
      'iconColor': Color(0xFF9476B5),
    },
    {
      'name': 'Religi',
      'icon': Icons.mosque_rounded,
      'color': AppColors.softYellow,
      'iconColor': Color(0xFFB69A42),
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _loadCities() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await ApiService.getCities();

      if (!mounted) return;

      setState(() {
        _cities = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  void _openTravelPreferences(City city) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TravelPreferencesScreen(selectedCity: city),
      ),
    );
  }

  Future<void> _openChooseCity() async {
    final selectedCity = await Navigator.push<City>(
      context,
      MaterialPageRoute(builder: (context) => const ChooseCityScreen()),
    );

    if (!mounted || selectedCity == null) return;

    _openTravelPreferences(selectedCity);
  }

  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;

      if (index == 2) {
        _favoriteRefreshKey++;
      }
    });
  }

  Widget _sectionTitle(String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
            color: AppColors.darkGreen,
          ),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text(
              'See All',
              style: TextStyle(
                color: AppColors.orange,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCityCard(City city) {
    return InkWell(
      borderRadius: BorderRadius.circular(17),
      onTap: () => _openTravelPreferences(city),
      child: Container(
        width: 220,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: SizedBox(
                height: 125,
                width: double.infinity,
                child: city.imageUrl != null && city.imageUrl!.isNotEmpty
                    ? Image.network(
                        city.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const _CityPlaceholder();
                        },
                      )
                    : const _CityPlaceholder(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city.cityName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: AppColors.secondaryText,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          city.province,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCitySection() {
    if (_isLoading) {
      return const SizedBox(
        height: 220,
        child: Center(
          child: CircularProgressIndicator(color: AppColors.orange),
        ),
      );
    }

    if (_errorMessage != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 35,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 10),
            const Text(
              'Gagal memuat kota',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Periksa koneksi dan server Laravel kamu.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadCities,
              child: const Text('Coba Lagi'),
            ),
          ],
        ),
      );
    }

    final cities = _cities;

    if (cities.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(20),
        child: Text('Kota tidak ditemukan.', textAlign: TextAlign.center),
      );
    }

    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: cities.length,
        itemBuilder: (context, index) {
          return _buildCityCard(cities[index]);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          // HOME
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // HEADER
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, ${widget.user?.name ?? 'Traveler'}! 👋',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Explore the World',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                          color: AppColors.darkGreen,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),

                  // SMART TRAVEL FEATURE
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFCE4D5), Color(0xFFFFF0E7)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: const Color(0xFFF5D5C2)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 11,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                '✦ SMART TRAVEL',
                                style: TextStyle(
                                  color: AppColors.orange,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            Container(
                              width: 55,
                              height: 55,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFD8C3),
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: const Icon(
                                Icons.explore_rounded,
                                color: AppColors.orange,
                                size: 34,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        const Text(
                          'Your Next Adventure Starts Here!',
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.35,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),

                        const SizedBox(height: 7),

                        const Text(
                          'Temukan destinasi yang sesuai dengan '
                          'budget, durasi, dan minat perjalananmu.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: AppColors.secondaryText,
                          ),
                        ),

                        const SizedBox(height: 17),

                        SizedBox(
                          height: 44,
                          child: ElevatedButton.icon(
                            onPressed: _openChooseCity,
                            icon: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 17,
                            ),
                            label: const Text(
                              'Pilih Kota Tujuan',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.orange,
                              foregroundColor: AppColors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 17,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),

                  // EXPLORE CATEGORIES
                  _sectionTitle('Explore Categories'),
                  const SizedBox(height: 14),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: categories.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 1.05,
                        ),
                    itemBuilder: (context, index) {
                      final category = categories[index];

                      return InkWell(
                        borderRadius: BorderRadius.circular(17),
                        onTap: () => _openCategory(category['name'] as String),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: category['color'] as Color,
                                  borderRadius: BorderRadius.circular(15),
                                ),
                                child: Icon(
                                  category['icon'] as IconData,
                                  color: category['iconColor'] as Color,
                                  size: 26,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                category['name'] as String,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 28),

                  // POPULAR CITIES
                  _sectionTitle('Popular Cities', onSeeAll: _openChooseCity),

                  const SizedBox(height: 12),

                  _buildCitySection(),

                  const SizedBox(height: 25),
                ],
              ),
            ),
          ),

          // EXPLORE
          ExploreScreen(
            key: ValueKey(_exploreRefreshKey),
            initialCategory: _initialExploreCategory,
          ),

          // FAVORITE
          FavoriteScreen(key: ValueKey(_favoriteRefreshKey)),

          // PROFILE
          const ProfileScreen(),
        ],
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: NavigationBar(
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.softOrange,
        selectedIndex: _selectedIndex,
        onDestinationSelected: _onNavigationTap,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: AppColors.orange),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore_rounded, color: AppColors.orange),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_border_rounded),
            selectedIcon: Icon(Icons.bookmark_rounded, color: AppColors.orange),
            label: 'Favorite',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded, color: AppColors.orange),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _CityPlaceholder extends StatelessWidget {
  const _CityPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.softSage,
      child: const Center(
        child: Icon(Icons.landscape_rounded, color: AppColors.sage, size: 45),
      ),
    );
  }
}
