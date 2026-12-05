import 'package:flutter/material.dart';

import '../../models/destination.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../destination/destination_detail_screen.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  late Future<List<Destination>> _favoritesFuture;
  late Future<List<Map<String, dynamic>>> _savedTripsFuture;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadFavorites();
    _loadSavedTrips();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _loadFavorites() {
    _favoritesFuture = ApiService.getFavorites();
  }

  void _loadSavedTrips() {
    _savedTripsFuture = ApiService.getSavedTrips();
  }

  void refreshFavorites() {
    setState(() {
      _loadFavorites();
      _loadSavedTrips();
    });
  }

  Future<void> _removeFavorite(Destination destination) async {
    try {
      await ApiService.removeFavorite(destination.id);

      if (!mounted) return;

      setState(_loadFavorites);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Destinasi dihapus dari Favorite')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus favorite: $e')));
    }
  }

  Future<void> _deleteSavedTrip(Map<String, dynamic> trip) async {
    final tripId = (trip['id'] as num).toInt();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Perjalanan?'),
        content: Text(
          'Perjalanan "${trip['trip_name']}" akan dihapus dari Saved Trips.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await ApiService.deleteSavedTrip(tripId);

      if (!mounted) return;

      setState(_loadSavedTrips);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perjalanan berhasil dihapus')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menghapus perjalanan: $e')));
    }
  }

  Future<void> _showTripDetails(Map<String, dynamic> trip) async {
    final tripId = (trip['id'] as num).toInt();

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            SavedTripDetailScreen(tripId: tripId, fallbackTrip: trip),
      ),
    );

    if (mounted) {
      setState(_loadSavedTrips);
    }
  }

  Future<void> _refreshFavorites() async {
    setState(() {
      _loadFavorites();
      _loadSavedTrips();
    });

    await Future.wait([_favoritesFuture, _savedTripsFuture]);
  }

  String _formatRupiah(dynamic value) {
    final amount = (value as num?)?.toInt() ?? 0;
    final digits = amount.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);
      final remaining = digits.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp${buffer.toString()}';
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 60, color: Colors.grey),
            const SizedBox(height: 14),
            Text(
              title,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSavedTripsTab() {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _savedTripsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return _buildEmptyState(
            icon: Icons.error_outline,
            title: 'Gagal memuat Trips',
            description: '${snapshot.error}',
          );
        }

        final trips = snapshot.data ?? [];

        if (trips.isEmpty) {
          return _buildEmptyState(
            icon: Icons.luggage_outlined,
            title: 'Belum Ada Perjalanan',
            description: 'Perjalanan yang kamu simpan dari Your Recommendations akan muncul di sini.',
          );
        }

        return RefreshIndicator(
          onRefresh: _refreshFavorites,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: trips.length,
            itemBuilder: (context, index) {
              final trip = trips[index];
              final duration = trip['duration_days'] ?? 0;
              final itemCount = trip['items_count'] ?? 0;

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: const BorderSide(color: Color(0xFFE6DDD2)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.fromLTRB(12, 8, 6, 8),
                  leading: Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: AppColors.softOrange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.map_outlined,
                      color: AppColors.orange,
                      size: 28,
                    ),
                  ),
                  title: Text(
                    trip['trip_name']?.toString() ?? 'Perjalanan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      '${trip['city_name'] ?? '-'} • $duration hari\n'
                      '$itemCount destinasi • ${trip['budget_level'] ?? '-'}\n'
                      'Estimasi: ${_formatRupiah(trip['total_estimated_cost'])}',
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ),
                  isThreeLine: true,
                  trailing: IconButton(
                    tooltip: 'Hapus perjalanan',
                    icon: const Icon(
                      Icons.bookmark_rounded,
                      color: Colors.redAccent,
                      size: 24,
                    ),
                    onPressed: () => _deleteSavedTrip(trip),
                  ),
                  onTap: () => _showTripDetails(trip),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildSavedDestinationsTab() {
    return FutureBuilder<List<Destination>>(
      future: _favoritesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error_outline, size: 48),
                const SizedBox(height: 12),
                const Text('Gagal memuat Favorite'),
                TextButton(
                  onPressed: _refreshFavorites,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        final favorites = snapshot.data ?? [];

        if (favorites.isEmpty) {
          return _buildEmptyState(
            icon: Icons.bookmark_border_rounded,
            title: 'Belum Ada Destinasi',
            description: 'Destinasi yang kamu bookmark secara individual akan muncul di sini.',
          );
        }

        return RefreshIndicator(
          onRefresh: _refreshFavorites,
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: favorites.length,
            itemBuilder: (context, index) {
              final destination = favorites[index];

              return Card(
                color: Colors.white,
                margin: const EdgeInsets.only(bottom: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child:
                        destination.imageUrl != null &&
                            destination.imageUrl!.isNotEmpty
                        ? Image.network(
                            destination.imageUrl!,
                            width: 65,
                            height: 65,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                const Icon(Icons.image_not_supported),
                          )
                        : Container(
                            width: 65,
                            height: 65,
                            color: Colors.orange.shade50,
                            child: const Icon(
                              Icons.landscape,
                              color: Colors.orange,
                            ),
                          ),
                  ),
                  title: Text(
                    destination.destinationName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    destination.address ?? 'Alamat tidak tersedia',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(
                      Icons.bookmark_rounded,
                      color: Colors.redAccent,
                    ),
                    onPressed: () => _removeFavorite(destination),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            DestinationDetailScreen(destination: destination),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'My Favorites',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.darkGreen,
          unselectedLabelColor: AppColors.secondaryText,
          indicatorColor: AppColors.orange,
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Trips'),
            Tab(text: 'Destinations'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [_buildSavedTripsTab(), _buildSavedDestinationsTab()],
      ),
    );
  }
}

class SavedTripDetailScreen extends StatefulWidget {
  final int tripId;
  final Map<String, dynamic> fallbackTrip;

  const SavedTripDetailScreen({
    super.key,
    required this.tripId,
    required this.fallbackTrip,
  });

  @override
  State<SavedTripDetailScreen> createState() => _SavedTripDetailScreenState();
}

class _SavedTripDetailScreenState extends State<SavedTripDetailScreen> {
  late Future<Map<String, dynamic>> _detailFuture;

  @override
  void initState() {
    super.initState();
    _detailFuture = ApiService.getSavedTripDetail(widget.tripId);
  }

  String _formatRupiah(dynamic value) {
    final amount = (value as num?)?.toInt() ?? 0;
    final digits = amount.toString();
    final buffer = StringBuffer();

    for (var i = 0; i < digits.length; i++) {
      buffer.write(digits[i]);
      final remaining = digits.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) buffer.write('.');
    }

    return 'Rp${buffer.toString()}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Detail Perjalanan',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _detailFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.error_outline, size: 48),
                    const SizedBox(height: 12),
                    const Text('Gagal memuat detail perjalanan'),
                    const SizedBox(height: 8),
                    Text('${snapshot.error}', textAlign: TextAlign.center),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _detailFuture = ApiService.getSavedTripDetail(
                            widget.tripId,
                          );
                        });
                      },
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final trip = snapshot.data!;
          final rawItems = trip['items'] as List<dynamic>? ?? [];
          final itemsByDay = <int, List<Map<String, dynamic>>>{};

          for (final raw in rawItems) {
            final item = Map<String, dynamic>.from(raw);
            final day = (item['day_number'] as num?)?.toInt() ?? 1;
            final destinationRaw = item['destination'];
            if (destinationRaw == null) continue;

            itemsByDay.putIfAbsent(day, () => []).add(item);
          }

          final sortedDays = itemsByDay.keys.toList()..sort();

          for (final day in sortedDays) {
            itemsByDay[day]!.sort((a, b) {
              final aSequence = (a['sequence_number'] as num?)?.toInt() ?? 0;
              final bSequence = (b['sequence_number'] as num?)?.toInt() ?? 0;
              return aSequence.compareTo(bSequence);
            });
          }

          final categories =
              (trip['selected_categories'] as List<dynamic>? ?? [])
                  .map((item) => item.toString())
                  .toList();

          final totalCost =
              (trip['total_estimated_cost'] as num?)?.toInt() ?? 0;
          final duration = trip['duration_days'] ?? sortedDays.length;
          final dailyCosts = trip['daily_costs'] as List<dynamic>? ?? [];
          final dailyCostByDay = <int, Map<String, dynamic>>{};

          for (final rawDay in dailyCosts) {
            final dayData = Map<String, dynamic>.from(rawDay);
            final dayNumber = (dayData['day'] as num?)?.toInt() ?? 1;
            dailyCostByDay[dayNumber] = dayData;
          }

          final totalBudget = dailyCostByDay.values.fold<int>(
            0,
            (sum, day) =>
                sum + ((day['budget_limit_rp'] as num?)?.toInt() ?? 0),
          );
          final remainingBudget = totalBudget - totalCost;

          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE6DDD2)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip['trip_name']?.toString() ?? 'Perjalanan',
                      style: const TextStyle(
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      trip['city_name']?.toString() ?? '-',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _TripInfoChip(
                          icon: Icons.calendar_today_outlined,
                          label: '$duration hari',
                        ),
                        _TripInfoChip(
                          icon: Icons.account_balance_wallet_outlined,
                          label: trip['budget_level']?.toString() ?? '-',
                        ),
                        _TripInfoChip(
                          icon: Icons.place_outlined,
                          label: '${rawItems.length} destinasi',
                        ),
                      ],
                    ),
                    if (categories.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Text(
                        categories.join(' • '),
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'RINGKASAN PERJALANAN',
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Total estimasi biaya',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatRupiah(totalCost),
                            style: const TextStyle(
                              color: AppColors.darkGreen,
                              fontSize: 25,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          _buildSavedTripCostRow(
                            label: 'Batas total budget',
                            value: _formatRupiah(totalBudget),
                          ),
                          const SizedBox(height: 8),
                          _buildSavedTripCostRow(
                            label: 'Sisa budget',
                            value: _formatRupiah(remainingBudget),
                            valueColor: remainingBudget >= 0
                                ? AppColors.orange
                                : Colors.redAccent,
                            isBold: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              ...sortedDays.map((day) {
                final dayItems = itemsByDay[day]!;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(left: 4, bottom: 10),
                        child: Text(
                          'HARI $day',
                          style: const TextStyle(
                            color: AppColors.darkGreen,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (dailyCostByDay.containsKey(day)) ...[
                        _buildSavedTripDailyCostCard(
                          estimatedCost:
                              (dailyCostByDay[day]!['estimated_cost_rp']
                                      as num?)
                                  ?.toInt() ??
                              0,
                          budgetLimit:
                              (dailyCostByDay[day]!['budget_limit_rp'] as num?)
                                  ?.toInt() ??
                              0,
                          formatRupiah: _formatRupiah,
                        ),
                        const SizedBox(height: 10),
                      ],
                      Container(
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: const Color(0xFFE6DDD2)),
                        ),
                        child: Column(
                          children: [
                            for (
                              var index = 0;
                              index < dayItems.length;
                              index++
                            ) ...[
                              _SavedTripDestinationTile(
                                destinationData: Map<String, dynamic>.from(
                                  dayItems[index]['destination']
                                      as Map<String, dynamic>,
                                ),
                              ),
                              if (index < dayItems.length - 1)
                                const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                  color: Color(0xFFF0E9E1),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
              if (sortedDays.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text('Belum ada destinasi dalam perjalanan ini.'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

Widget _buildSavedTripCostRow({
  required String label,
  required String value,
  Color? valueColor,
  bool isBold = false,
}) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(
        label,
        style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
      ),
      Text(
        value,
        style: TextStyle(
          color: valueColor ?? AppColors.darkGreen,
          fontSize: 12,
          fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
        ),
      ),
    ],
  );
}

Widget _buildSavedTripDailyCostCard({
  required int estimatedCost,
  required int budgetLimit,
  required String Function(dynamic) formatRupiah,
}) {
  final remaining = budgetLimit - estimatedCost;

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFE6DDD2)),
    ),
    child: Column(
      children: [
        _buildSavedTripCostRow(
          label: 'Estimasi biaya hari ini',
          value: formatRupiah(estimatedCost),
          isBold: true,
        ),
        const SizedBox(height: 7),
        _buildSavedTripCostRow(
          label: 'Batas budget harian',
          value: formatRupiah(budgetLimit),
        ),
        const SizedBox(height: 7),
        _buildSavedTripCostRow(
          label: 'Sisa budget harian',
          value: formatRupiah(remaining),
          valueColor: remaining >= 0 ? AppColors.orange : Colors.redAccent,
          isBold: true,
        ),
      ],
    ),
  );
}

class _TripInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _TripInfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.softOrange,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.orange),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SavedTripDestinationTile extends StatelessWidget {
  final Map<String, dynamic> destinationData;

  const _SavedTripDestinationTile({required this.destinationData});

  @override
  Widget build(BuildContext context) {
    final destination = Destination.fromJson(destinationData);
    final categories = destinationData['categories'];

    String categoryText = '';
    if (categories is List) {
      categoryText = categories
          .map((item) {
            if (item is Map) {
              return item['category_name']?.toString() ?? '';
            }
            return item.toString();
          })
          .where((item) => item.isNotEmpty)
          .join(' • ');
    }

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DestinationDetailScreen(destination: destination),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _savedTripCategoryIcon(
              categoryText.isNotEmpty
                  ? categoryText
                  : destination.categories.join(', '),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination.destinationName,
                    style: const TextStyle(
                      color: AppColors.darkGreen,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  if (categoryText.isNotEmpty) ...[
                    const SizedBox(height: 5),
                    Text(
                      categoryText,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.secondaryText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _savedTripCategoryIcon(String categories) {
    final category = categories.toLowerCase();

    IconData icon;
    Color background;
    Color iconColor;

    if (category.contains('alam')) {
      icon = Icons.terrain_rounded;
      background = const Color(0xFFE5EFE6);
      iconColor = const Color(0xFF71947D);
    } else if (category.contains('pantai')) {
      icon = Icons.beach_access_rounded;
      background = const Color(0xFFE6EFF8);
      iconColor = const Color(0xFF6397B5);
    } else if (category.contains('budaya')) {
      icon = Icons.account_balance_rounded;
      background = const Color(0xFFF9EFE3);
      iconColor = const Color(0xFFB58B5B);
    } else if (category.contains('kuliner')) {
      icon = Icons.restaurant_rounded;
      background = const Color(0xFFFFF0E7);
      iconColor = AppColors.orange;
    } else if (category.contains('hiburan')) {
      icon = Icons.attractions_rounded;
      background = const Color(0xFFF1EBF7);
      iconColor = const Color(0xFF9476B5);
    } else {
      icon = Icons.mosque_rounded;
      background = const Color(0xFFFFF5D9);
      iconColor = const Color(0xFFB69A42);
    }

    return Container(
      width: 66,
      height: 66,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: iconColor, size: 29),
    );
  }
}
