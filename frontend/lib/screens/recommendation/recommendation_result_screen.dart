import 'package:flutter/material.dart';

import '../../models/recommendation.dart';
import '../../models/destination.dart';
import '../../theme/app_colors.dart';
import '../destination/destination_detail_screen.dart';

class RecommendationResultScreen extends StatelessWidget {
  final List<Recommendation> recommendations;
  final String cityName;

  const RecommendationResultScreen({
    super.key,
    required this.recommendations,
    required this.cityName,
  });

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
    if (recommendations.isEmpty) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Your Recommendations'),
          backgroundColor: AppColors.background,
        ),
        body: const Center(child: Text('Belum ada rekomendasi perjalanan.')),
      );
    }

    final recommendation = recommendations.first;
    final budget = recommendation.budgetSummary;
    final itinerary = recommendation.itinerary;

    final totalBudget = (budget['total_budget_max_rp'] as num?)?.toInt() ?? 0;

    final totalSpent = itinerary.fold<int>(
      0,
      (sum, day) => sum + ((day['estimated_cost_rp'] as num?)?.toInt() ?? 0),
    );

    final remainingBudget = totalBudget - totalSpent;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Your Recommendations'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Discover $cityName!',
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

          const SizedBox(height: 20),

          _buildAlternativeSection(
            context,
            'ALTERNATIF KATEGORI',
            'Pilihan destinasi dengan minat berbeda.',
            recommendation.categoryAlternatives,
          ),

          const SizedBox(height: 16),

          _buildAlternativeSection(
            context,
            'ALTERNATIF BUDGET',
            'Pilihan destinasi dengan anggaran berbeda.',
            recommendation.budgetAlternatives,
          ),

          const SizedBox(height: 24),

          _buildTripSummary(totalSpent, totalBudget, remainingBudget),

          const SizedBox(height: 25),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'HARI $dayNumber',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),
              const Icon(
                Icons.calendar_today_outlined,
                color: AppColors.orange,
                size: 18,
              ),
            ],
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
                    ClipRRect(
                      borderRadius: BorderRadius.circular(11),
                      child: SizedBox(
                        width: 88,
                        height: 88,
                        child:
                            destination.imageUrl != null &&
                                destination.imageUrl!.isNotEmpty
                            ? Image.network(
                                destination.imageUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => _imagePlaceholder(),
                              )
                            : _imagePlaceholder(),
                      ),
                    ),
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

  Widget _buildAlternativeSection(
    BuildContext context,
    String title,
    String subtitle,
    List<Destination> destinations,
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
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.secondaryText,
            ),
          ),
          const SizedBox(height: 12),

          if (destinations.isEmpty)
            const Text(
              'Tidak ada alternatif tersedia.',
              style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
            ),

          ...destinations.map((destination) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                destination.destinationName,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGreen,
                ),
              ),
              subtitle: Text(
                destination.categories.join(', '),
                style: const TextStyle(fontSize: 11),
              ),
              trailing: const Icon(
                Icons.chevron_right,
                color: AppColors.orange,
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
            );
          }),
        ],
      ),
    );
  }

  Widget _buildTripSummary(
    int totalSpent,
    int totalBudget,
    int remainingBudget,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.darkGreen,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'RINGKASAN PERJALANAN',
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _summaryRow(
            'Total estimasi biaya',
            _formatRupiah(totalSpent),
            light: true,
          ),
          const SizedBox(height: 10),
          _summaryRow(
            'Batas total budget',
            _formatRupiah(totalBudget),
            light: true,
          ),
          const Divider(color: Colors.white30, height: 22),
          _summaryRow(
            'Sisa budget',
            _formatRupiah(remainingBudget),
            light: true,
            bold: true,
          ),
          const SizedBox(height: 9),
          const Text(
            'Alternatif destinasi tidak termasuk dalam total biaya '
            'sebelum dipilih.',
            style: TextStyle(fontSize: 10, color: Colors.white70),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value, {
    bool light = false,
    bool bold = false,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: light ? Colors.white70 : AppColors.secondaryText,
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
              color: light ? Colors.white : AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppColors.softSage,
      child: const Center(
        child: Icon(Icons.landscape_rounded, color: AppColors.sage, size: 38),
      ),
    );
  }
}
