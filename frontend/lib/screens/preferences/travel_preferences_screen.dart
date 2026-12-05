import 'package:flutter/material.dart';

import '../../models/city.dart';
import '../../models/recommendation.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../recommendation/recommendation_result_screen.dart';

class TravelPreferencesScreen extends StatefulWidget {
  final City selectedCity;

  const TravelPreferencesScreen({super.key, required this.selectedCity});

  @override
  State<TravelPreferencesScreen> createState() =>
      _TravelPreferencesScreenState();
}

class _TravelPreferencesScreenState extends State<TravelPreferencesScreen> {
  String? selectedBudget;
  String? selectedDuration;

  final Set<String> selectedCategories = {};

  bool _isLoading = false;

  final Map<String, String> budgets = {
    'Hemat': 'Rp70.000 – Rp130.000 / orang / hari',
    'Standar': 'Rp130.000 – Rp180.000 / orang / hari',
    'Fleksibel': 'Rp180.000 – Rp250.000 / orang / hari',
  };

  final Map<String, int> budgetValues = {
    'Hemat': 130000,
    'Standar': 180000,
    'Fleksibel': 250000,
  };

  final Map<String, String> durationValues = {
    '1 Hari': 'Short',
    '1–2 Hari': 'Medium',
    '1–3 Hari': 'Long',
  };

  final List<String> durations = ['1 Hari', '1–2 Hari', '1–3 Hari'];

  final List<String> categories = [
    'Alam & Pegunungan',
    'Pantai & Bahari',
    'Budaya & Sejarah',
    'Kuliner',
    'Hiburan & Rekreasi',
    'Religi',
  ];

  // ==========================================
  // GET RECOMMENDATIONS
  // ==========================================

  Future<void> _findRecommendations() async {
    if (selectedBudget == null ||
        selectedDuration == null ||
        selectedCategories.isEmpty) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final List<Recommendation> results = await ApiService.getRecommendations(
        regionName: widget.selectedCity.cityName,
        selectedCategories: selectedCategories.toList(),
        maxBudget: budgetValues[selectedBudget]!,
        durationLevel: durationValues[selectedDuration]!,
        resultCount: 5,
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => RecommendationResultScreen(
            recommendations: results,
            cityName: widget.selectedCity.cityName,
            selectedCategories: selectedCategories.toList(),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mendapatkan rekomendasi: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 4),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // ==========================================
  // BUILD SCREEN
  // ==========================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text('Travel Preferences'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.darkGreen,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Plan Your Trip!',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Atur preferensi perjalananmu di '
              '${widget.selectedCity.cityName}.',
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 28),

            // ==================================
            // BUDGET
            // ==================================
            const Text(
              '1. Berapa budget perjalananmu?',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Estimasi total budget per orang, '
              'termasuk wisata dan makan.',
              style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
            ),

            const SizedBox(height: 12),

            ...budgets.entries.map((entry) {
              return _buildOption(
                title: entry.key,
                subtitle: entry.value,
                selected: selectedBudget == entry.key,
                onTap: () {
                  setState(() {
                    selectedBudget = entry.key;
                  });
                },
              );
            }),

            const SizedBox(height: 24),

            // ==================================
            // DURATION
            // ==================================
            const Text(
              '2. Berapa lama perjalananmu?',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),

            const SizedBox(height: 12),

            ...durations.map((duration) {
              return _buildOption(
                title: duration,
                selected: selectedDuration == duration,
                onTap: () {
                  setState(() {
                    selectedDuration = duration;
                  });
                },
              );
            }),

            const SizedBox(height: 24),

            // ==================================
            // CATEGORIES
            // ==================================
            const Text(
              '3. Apa minat wisatamu?',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Pilih maksimal 3 kategori.',
              style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
            ),

            const SizedBox(height: 12),

            ...categories.map((category) {
              final isSelected = selectedCategories.contains(category);

              return _buildOption(
                title: category,
                selected: isSelected,
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      selectedCategories.remove(category);
                    } else if (selectedCategories.length < 3) {
                      selectedCategories.add(category);
                    }
                  });
                },
              );
            }),

            const SizedBox(height: 30),

            // ==================================
            // RECOMMENDATION BUTTON
            // ==================================
            SizedBox(
              width: double.infinity,
              height: 50,

              child: ElevatedButton(
                onPressed:
                    selectedBudget != null &&
                        selectedDuration != null &&
                        selectedCategories.isNotEmpty &&
                        !_isLoading
                    ? _findRecommendations
                    : null,

                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: AppColors.white,
                  disabledBackgroundColor: AppColors.grey,
                  elevation: 0,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),

                child: _isLoading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                    : const Text(
                        'Cari Rekomendasi',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
              ),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // ==========================================
  // OPTION WIDGET
  // ==========================================

  Widget _buildOption({
    required String title,
    String? subtitle,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),

      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: _isLoading ? null : onTap,

        child: Container(
          padding: const EdgeInsets.all(15),

          decoration: BoxDecoration(
            color: selected ? AppColors.softOrange : AppColors.white,

            borderRadius: BorderRadius.circular(12),

            border: Border.all(
              color: selected ? AppColors.orange : const Color(0xFFC9BBAE),
              width: selected ? 1.5 : 1.2,
            ),
          ),

          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.darkGreen,
                        fontSize: 14,
                      ),
                    ),

                    if (subtitle != null) ...[
                      const SizedBox(height: 5),

                      Text(
                        subtitle,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              if (selected)
                const Icon(Icons.check_circle, color: AppColors.orange),
            ],
          ),
        ),
      ),
    );
  }
}
