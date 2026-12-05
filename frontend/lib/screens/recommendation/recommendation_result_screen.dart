import 'package:flutter/material.dart';

import '../../models/recommendation.dart';
import '../../models/destination.dart';
import '../../theme/app_colors.dart';
import '../destination/destination_detail_screen.dart';
import '../../services/api_service.dart';

class RecommendationResultScreen extends StatefulWidget {
  final List<Recommendation> recommendations;
  final String cityName;
  final List<String> selectedCategories;

  const RecommendationResultScreen({
    super.key,
    required this.recommendations,
    required this.cityName,
    required this.selectedCategories,
  });

  @override
  State<RecommendationResultScreen> createState() =>
      _RecommendationResultScreenState();
}

class _RecommendationResultScreenState
    extends State<RecommendationResultScreen> {
  bool _isSavingTrip = false;

  Future<void> _saveTrip() async {
    if (_isSavingTrip) return;

    setState(() {
      _isSavingTrip = true;
    });

    try {
      final recommendation = widget.recommendations.first;
      final budget = recommendation.budgetSummary;
      final itinerary = recommendation.itinerary
          .map((day) => Map<String, dynamic>.from(day))
          .toList();

      debugPrint('========== CEK DATA ITINERARY ==========');

      for (final day in itinerary) {
        debugPrint('DAY DATA: $day');

        final destinations = day['destinations'] as List? ?? [];

        for (final destination in destinations) {
          debugPrint('DESTINATION DATA: $destination');
        }
      }

      debugPrint('========================================');

      await ApiService.saveTrip(
        tripName: '${widget.cityName} Trip',
        cityName: widget.cityName,
        budgetLevel: budget['budget_level']?.toString() ?? '',
        durationDays: (budget['duration_days'] as num?)?.toInt() ?? 1,
        selectedCategories: widget.selectedCategories,
        itinerary: itinerary,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Perjalanan berhasil disimpan!'),
          backgroundColor: AppColors.darkGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal menyimpan perjalanan: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSavingTrip = false;
        });
      }
    }
  }

  String _formatRupiah(int value) {
    final text = value.toString();
    final buffer = StringBuffer();

    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      final remaining = text.length - i - 1;
      if (remaining > 0 && remaining % 3 == 0) {
        buffer.write('.');
      }
    }

    return 'Rp$buffer';
  }

  @override
  Widget build(BuildContext context) {
    if (widget.recommendations.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Your Recommendations'),
          backgroundColor: AppColors.white,
          foregroundColor: AppColors.darkGreen,
          elevation: 0,
        ),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Belum ada rekomendasi perjalanan.'),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.darkGreen,
                    side: const BorderSide(color: AppColors.darkGreen),
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                  child: const Text('Home'),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final recommendation = widget.recommendations.first;
    final budget = recommendation.budgetSummary;
    final itinerary = recommendation.itinerary;

    final totalBudget = (budget['total_budget_max_rp'] as num?)?.toInt() ?? 0;

    final totalSpent = itinerary.fold<int>(
      0,
      (sum, day) => sum + ((day['estimated_cost_rp'] as num?)?.toInt() ?? 0),
    );

    final remainingBudget = totalBudget - totalSpent;
    final double progress = totalBudget > 0
        ? (totalSpent / totalBudget).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Your Recommendations',
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 17),
        ),
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
        scrolledUnderElevation: 0,
        shape: const Border(
          bottom: BorderSide(color: Color(0xFFE6DDD2), width: 1),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Discover ${widget.cityName}!',
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Rencana perjalanan pilihan berdasarkan preferensimu.',
            style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 18),

          _buildBudgetHeader(budget),

          const SizedBox(height: 25),

          const Text(
            'ITINERARY PERJALANAN',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 14),

          ...itinerary.map((day) {
            final dayNumber = (day['day'] as num?)?.toInt() ?? 1;

            final destinations = (day['destinations'] as List? ?? [])
                .map((item) => Map<String, dynamic>.from(item))
                .toList();

            final dailyCost = (day['estimated_cost_rp'] as num?)?.toInt() ?? 0;

            final dailyLimit = (day['budget_limit_rp'] as num?)?.toInt() ?? 0;

            return _buildDaySection(
              context,
              dayNumber,
              destinations,
              dailyCost,
              dailyLimit,
            );
          }),

          const SizedBox(height: 8),

          _buildAlternativeSection(
            context,
            recommendation.categoryAlternatives,
            recommendation.budgetAlternatives,
          ),

          const SizedBox(height: 24),

          _buildTripSummary(totalSpent, totalBudget, remainingBudget, progress),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isSavingTrip ? null : _saveTrip,
              icon: _isSavingTrip
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.bookmark_rounded),
              label: Text(
                _isSavingTrip ? 'Menyimpan...' : 'Simpan Perjalanan',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.orange,
                foregroundColor: AppColors.white,
                disabledBackgroundColor: AppColors.orange.withValues(
                  alpha: 0.6,
                ),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 15),
                elevation: 0,
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.darkGreen,
                side: const BorderSide(color: AppColors.darkGreen),
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              child: const Text(
                'Home',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
            ),
          ),

          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildBudgetHeader(Map<String, dynamic> budget) {
    final dailyMin = (budget['daily_budget_min_rp'] as num?)?.toInt() ?? 0;
    final dailyMax = (budget['daily_budget_max_rp'] as num?)?.toInt() ?? 0;
    final duration = (budget['duration_days'] as num?)?.toInt() ?? 1;
    final level = budget['budget_level']?.toString() ?? '-';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Rencana Perjalanan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              Text(
                '$duration Hari',
                style: const TextStyle(
                  color: AppColors.orange,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _summaryRow('Budget', level.toUpperCase()),
          const SizedBox(height: 7),
          _summaryRow(
            'Budget per hari',
            '${_formatRupiah(dailyMin)} – ${_formatRupiah(dailyMax)}',
          ),
        ],
      ),
    );
  }

  Widget _buildDaySection(
    BuildContext context,
    int dayNumber,
    List<Map<String, dynamic>> destinations,
    int dailyCost,
    int dailyLimit,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'HARI $dayNumber',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 14),

          if (destinations.isEmpty)
            const Text(
              'Belum ada destinasi untuk hari ini.',
              style: TextStyle(color: AppColors.secondaryText),
            ),

          ...destinations.map((item) {
            final destination = Destination.fromJson(item);

            final cost =
                (item['estimated_cost_max_rp'] as num?)?.toInt() ??
                (item['estimated_cost_rp'] as num?)?.toInt() ??
                0;

            final recommendationType =
                item['recommendation_type']?.toString() ?? 'Rekomendasi Utama';

            final isAlternative =
                item['is_alternative'] == true || item['is_alternative'] == 1;

            return InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        DestinationDetailScreen(destination: destination),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildCategoryIcon(destination.categories),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            destination.destinationName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            destination.categories.join(', '),
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.secondaryText,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            recommendationType,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color: isAlternative
                                  ? AppColors.darkGreen
                                  : AppColors.orange,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            _formatRupiah(cost),
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Lihat detail →',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.orange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const Divider(color: AppColors.border),
          const SizedBox(height: 5),
          _summaryRow('Total Hari $dayNumber', _formatRupiah(dailyCost)),
          const SizedBox(height: 6),
          _summaryRow('Batas anggaran harian', _formatRupiah(dailyLimit)),
        ],
      ),
    );
  }

  Widget _buildCategoryIcon(List<String> categories) {
    final category = categories.isNotEmpty
        ? categories.first.toLowerCase()
        : '';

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
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: iconColor, size: 27),
    );
  }

  Widget _buildAlternativeSection(
    BuildContext context,
    List<Destination> categoryAlternatives,
    List<Destination> budgetAlternatives,
  ) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'ALTERNATIF',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Pilihan destinasi lainnya yang bisa kamu pertimbangkan.',
            style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
          ),

          if (categoryAlternatives.isEmpty && budgetAlternatives.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: Text(
                'Tidak ada alternatif tersedia.',
                style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
              ),
            ),

          if (categoryAlternatives.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildAlternativeLabel(
              'ALTERNATIF KATEGORI',
              const Color(0xFFE6EFF8),
              const Color(0xFF6397B5),
            ),
            const SizedBox(height: 8),
            ...categoryAlternatives.map(
              (destination) => _buildAlternativeItem(context, destination),
            ),
          ],

          if (budgetAlternatives.isNotEmpty) ...[
            const SizedBox(height: 12),
            _buildAlternativeLabel(
              'ALTERNATIF BUDGET',
              const Color(0xFFFFF0E7),
              AppColors.orange,
            ),
            const SizedBox(height: 8),
            ...budgetAlternatives.map(
              (destination) => _buildAlternativeItem(context, destination),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAlternativeLabel(
    String label,
    Color background,
    Color foreground,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: foreground,
        ),
      ),
    );
  }

  Widget _buildAlternativeItem(BuildContext context, Destination destination) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DestinationDetailScreen(destination: destination),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9),
        child: Row(
          children: [
            _buildCategoryIcon(destination.categories),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    destination.destinationName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    destination.categories.join(', '),
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTripSummary(
    int totalSpent,
    int totalBudget,
    int remainingBudget,
    double progress,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE6DDD2), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0E7),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.receipt_long_rounded,
                  color: AppColors.orange,
                  size: 21,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'RINGKASAN PERJALANAN',
                style: TextStyle(
                  color: AppColors.darkGreen,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          const Text(
            'Total estimasi biaya',
            style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 5),
          Text(
            _formatRupiah(totalSpent),
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),

          const SizedBox(height: 17),
          _summaryRow('Batas total budget', _formatRupiah(totalBudget)),
          const SizedBox(height: 12),
          _summaryRow(
            'Sisa budget',
            _formatRupiah(remainingBudget),
            valueColor: AppColors.orange,
            bold: true,
          ),

          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFF3E9DF),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.orange),
            ),
          ),
          const SizedBox(height: 9),
          const Text(
            'Alternatif destinasi tidak termasuk dalam total biaya '
            'sebelum dipilih.',
            style: TextStyle(fontSize: 10, color: AppColors.secondaryText),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool bold = false,
    Color? valueColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
              fontWeight: bold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 12,
              color: valueColor ?? AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
