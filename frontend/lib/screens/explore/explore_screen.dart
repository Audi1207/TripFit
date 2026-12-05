import 'package:flutter/material.dart';

import '../../models/destination.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../destination/destination_detail_screen.dart';
import '../map/map_screen.dart';

class ExploreScreen extends StatefulWidget {
  final String? initialCategory;

  const ExploreScreen({super.key, this.initialCategory});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Destination> _destinations = [];
  bool _isLoading = true;
  String? _errorMessage;

  String? _selectedCategory;
  String? _selectedCity;

  final List<Map<String, dynamic>> categories = [
    {
      'name': 'Alam',
      'apiName': 'Alam & Pegunungan',
      'icon': Icons.terrain_rounded,
      'color': AppColors.softSage,
      'iconColor': AppColors.sage,
    },
    {
      'name': 'Pantai',
      'apiName': 'Pantai & Bahari',
      'icon': Icons.beach_access_rounded,
      'color': Color(0xFFEAF1F8),
      'iconColor': Color(0xFF6397B5),
    },
    {
      'name': 'Budaya',
      'apiName': 'Budaya & Sejarah',
      'icon': Icons.account_balance_rounded,
      'color': Color(0xFFF9EFE3),
      'iconColor': Color(0xFFB58B5B),
    },
    {
      'name': 'Kuliner',
      'apiName': 'Kuliner',
      'icon': Icons.restaurant_rounded,
      'color': AppColors.softOrange,
      'iconColor': AppColors.orange,
    },
    {
      'name': 'Hiburan',
      'apiName': 'Hiburan & Rekreasi',
      'icon': Icons.attractions_rounded,
      'color': Color(0xFFF1EBF7),
      'iconColor': Color(0xFF9476B5),
    },
    {
      'name': 'Religi',
      'apiName': 'Religi',
      'icon': Icons.mosque_rounded,
      'color': AppColors.softYellow,
      'iconColor': Color(0xFFB69A42),
    },
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _loadDestinations();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDestinations() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final data = await ApiService.getDestinations();

      if (!mounted) return;

      setState(() {
        _destinations = data;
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

  List<String> get _availableCities {
    final cities = _destinations
        .map((destination) => destination.city?.cityName ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();

    cities.sort();
    return cities;
  }

  List<Destination> get _filteredDestinations {
    final query = _searchController.text.toLowerCase().trim();

    return _destinations.where((destination) {
      final cityName = destination.city?.cityName ?? '';

      final matchesSearch =
          destination.destinationName.toLowerCase().contains(query) ||
          cityName.toLowerCase().contains(query);

      final matchesCategory =
          _selectedCategory == null ||
          destination.categories.contains(_selectedCategory);

      final matchesCity = _selectedCity == null || cityName == _selectedCity;

      return matchesSearch && matchesCategory && matchesCity;
    }).toList();
  }

  Map<String, dynamic> _getCategoryStyle(Destination destination) {
    for (final category in categories) {
      if (destination.categories.contains(category['apiName'])) {
        return category;
      }
    }

    return {
      'name': 'Wisata',
      'icon': Icons.landscape_rounded,
      'color': AppColors.softSage,
      'iconColor': AppColors.sage,
    };
  }

  void _selectCategory(String apiName) {
    setState(() {
      _selectedCategory = _selectedCategory == apiName ? null : apiName;
    });
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = null;
      _selectedCity = null;
      _searchController.clear();
    });
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AppColors.darkGreen,
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: categories.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 1.05,
      ),
      itemBuilder: (context, index) {
        final category = categories[index];
        final isSelected = _selectedCategory == category['apiName'];

        return InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _selectCategory(category['apiName'] as String),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected ? AppColors.softOrange : AppColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.orange : AppColors.border,
                width: isSelected ? 1.6 : 1,
              ),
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
    );
  }

  // FORMAT HARGA RUPIAH
  String _formatRupiah(int value) {
    final formatted = value.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  // MENENTUKAN HARGA BERDASARKAN KATEGORI
  String _getPriceLabel(Destination destination) {
    final isCulinary = destination.categories.contains('Kuliner');

    if (isCulinary) {
      final min = destination.mainFoodPriceMin;
      final max = destination.mainFoodPriceMax;

      if (min != null && max != null) {
        if (min == max) return _formatRupiah(min);

        return '${_formatRupiah(min)} – ${_formatRupiah(max)}';
      }

      if (min != null) return 'Mulai ${_formatRupiah(min)}';
      if (max != null) return 'Hingga ${_formatRupiah(max)}';

      return 'Harga belum tersedia';
    }

    if (destination.ticketPrice != null) {
      return _formatRupiah(destination.ticketPrice!);
    }

    return 'Harga belum tersedia';
  }

  Widget _buildDestinationCard(Destination destination) {
    final category = _getCategoryStyle(destination);

    final address = destination.address?.trim().isNotEmpty == true
        ? destination.address!.trim()
        : destination.administrativeCityRegency.isNotEmpty
        ? destination.administrativeCityRegency
        : destination.city?.cityName ?? 'Lokasi belum tersedia';

    final reviewCount = destination.googleReviewCount;
    final rating = destination.rating;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) =>
                DestinationDetailScreen(destination: destination),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // IKON KATEGORI
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: category['color'] as Color,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  category['icon'] as IconData,
                  color: category['iconColor'] as Color,
                  size: 27,
                ),
              ),

              const SizedBox(width: 12),

              // INFORMASI DESTINASI
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // NAMA
                    Text(
                      destination.destinationName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // KATEGORI
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: category['color'] as Color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        category['name'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: category['iconColor'] as Color,
                        ),
                      ),
                    ),

                    const SizedBox(height: 7),

                    // ALAMAT
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.orange,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            address,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 7),

                    // HARGA
                    Row(
                      children: [
                        const Icon(
                          Icons.payments_outlined,
                          size: 14,
                          color: AppColors.orange,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            _getPriceLabel(destination),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: AppColors.darkGreen,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    // JUMLAH ULASAN
                    Row(
                      children: [
                        const Icon(
                          Icons.rate_review_outlined,
                          size: 13,
                          color: AppColors.secondaryText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          reviewCount != null && reviewCount > 0
                              ? '$reviewCount ulasan'
                              : 'Belum ada ulasan',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // RATING
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: Color(0xFFF5B942),
                    size: 20,
                  ),
                  Text(
                    rating != null ? rating.toStringAsFixed(1) : '-',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDestinationList() {
    final destinations = _filteredDestinations;

    if (destinations.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.border),
        ),
        child: const Column(
          children: [
            Icon(Icons.search_off_rounded, size: 42, color: AppColors.grey),
            SizedBox(height: 10),
            Text(
              'Destinasi tidak ditemukan',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Coba ubah kata kunci atau filter pilihanmu.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
            ),
          ],
        ),
      );
    }

    return Column(
      children: destinations
          .map((destination) => _buildDestinationCard(destination))
          .toList(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Explore',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.orange),
              )
            : _errorMessage != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Gagal memuat destinasi:\n$_errorMessage',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: _loadDestinations,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadDestinations,
                color: AppColors.orange,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    // SEARCH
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
                          hintText: 'Cari destinasi wisata...',
                          hintStyle: const TextStyle(
                            color: AppColors.grey,
                            fontSize: 14,
                          ),
                          prefixIcon: const Icon(
                            Icons.search_rounded,
                            color: AppColors.secondaryText,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {});
                                  },
                                  icon: const Icon(
                                    Icons.close_rounded,
                                    color: AppColors.orange,
                                  ),
                                )
                              : null,
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const SizedBox(height: 14),

                    // OPEN MAP BUTTON
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MapScreen(),
                            ),
                          );
                        },
                        icon: const Icon(Icons.map_outlined),
                        label: const Text('Lihat Semua Destinasi di Peta'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.darkGreen,
                          backgroundColor: const Color(0xFFEAF3EC),
                          side: const BorderSide(
                            color: AppColors.sage,
                            width: 1.2,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(13),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 25),

                    // CITY FILTER
                    _sectionTitle('Pilih Kota'),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String?>(
                          isExpanded: true,
                          value: _selectedCity,
                          hint: const Text('Semua Kota'),
                          icon: const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppColors.orange,
                          ),
                          items: [
                            const DropdownMenuItem<String?>(
                              value: null,
                              child: Text('Semua Kota'),
                            ),
                            ..._availableCities.map(
                              (city) => DropdownMenuItem<String?>(
                                value: city,
                                child: Text(city),
                              ),
                            ),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _selectedCity = value;
                            });
                          },
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    // CATEGORIES
                    _sectionTitle('Kategori Wisata'),
                    const SizedBox(height: 14),
                    _buildCategoryGrid(),

                    const SizedBox(height: 26),

                    // DESTINATIONS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Semua Destinasi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        Text(
                          '${_filteredDestinations.length} destinasi',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    if (_selectedCategory != null ||
                        _selectedCity != null ||
                        _searchController.text.isNotEmpty)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: TextButton.icon(
                          onPressed: _resetFilters,
                          icon: const Icon(Icons.refresh_rounded, size: 17),
                          label: const Text('Reset Filter'),
                          style: TextButton.styleFrom(
                            foregroundColor: AppColors.orange,
                            padding: EdgeInsets.zero,
                          ),
                        ),
                      ),

                    _buildDestinationList(),
                  ],
                ),
              ),
      ),
    );
  }
}
