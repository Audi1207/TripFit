import 'package:flutter/material.dart';

import '../../models/city.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../city/choose_city_screen.dart';
import '../preferences/travel_preferences_screen.dart';
import '../explore/explore_screen.dart';
import '../../models/user.dart';
import '../profile/profile_screen.dart';

class HomeScreen extends StatefulWidget {
  final User? user;

  const HomeScreen({super.key, this.user});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final TextEditingController _searchController = TextEditingController();

  List<City> _cities = [];
  bool _isLoading = true;
  String? _errorMessage;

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
    _searchController.dispose();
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

  List<City> get _filteredCities {
    final query = _searchController.text.toLowerCase().trim();

    return _cities.where((city) {
      return city.cityName.toLowerCase().contains(query) ||
          city.province.toLowerCase().contains(query);
    }).toList();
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

  void _showComingSoon(String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature sedang dikembangkan.'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _onNavigationTap(int index) {
    setState(() {
      _selectedIndex = index;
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

    final cities = _filteredCities;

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

  Widget _buildFavoritePlaceholder() {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.background,
        elevation: 0,
        title: const Text(
          'My Favorites',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: const Center(
        child: Text(
          'Favorite sedang dikembangkan.',
          style: TextStyle(color: AppColors.secondaryText),
        ),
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

                  const SizedBox(height: 25),

                  // SEARCH BAR
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(
                        hintText: 'Cari kota atau provinsi...',
                        hintStyle: const TextStyle(
                          color: AppColors.grey,
                          fontSize: 14,
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.secondaryText,
                        ),
                        suffixIcon: IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: AppColors.orange,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // CATEGORIES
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
                          childAspectRatio: 1.15,
                        ),
                    itemBuilder: (context, index) {
                      final category = categories[index];

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () =>
                            _showComingSoon('Kategori ${category['name']}'),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: category['color'] as Color,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(
                                  category['icon'] as IconData,
                                  color: category['iconColor'] as Color,
                                  size: 25,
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

                  const SizedBox(height: 25),

                  // FEATURE HIGHLIGHT
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(19),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFFF0E6), Color(0xFFFFF8F1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // LABEL
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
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
                            ),
                          ),
                        ),

                        const SizedBox(height: 15),

                        // TITLE
                        const Text(
                          'Your Next Adventure Starts Here!',
                          style: TextStyle(
                            fontSize: 18,
                            height: 1.4,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),

                        const SizedBox(height: 7),

                        // DESCRIPTION
                        const Text(
                          'Temukan destinasi yang sesuai dengan '
                          'budget, durasi, dan minat perjalananmu.',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.5,
                            color: AppColors.secondaryText,
                          ),
                        ),

                        const SizedBox(height: 16),

                        // BUTTON
                        SizedBox(
                          height: 43,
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
                                horizontal: 16,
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

                  const SizedBox(height: 27),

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
          const ExploreScreen(),

          // FAVORITE (placeholder sementara)
          _buildFavoritePlaceholder(),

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
            icon: Icon(Icons.favorite_border_rounded),
            selectedIcon: Icon(Icons.favorite_rounded, color: AppColors.orange),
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
