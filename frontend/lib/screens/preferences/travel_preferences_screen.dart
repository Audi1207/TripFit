import 'package:flutter/material.dart';

import '../../models/city.dart';
import '../../theme/app_colors.dart';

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

  final List<String> budgets = ['Low', 'Medium', 'High'];

  final List<String> durations = ['1 Hari', '2–3 Hari', '4–5 Hari'];

  final List<String> categories = [
    'Alam & Pegunungan',
    'Pantai & Bahari',
    'Budaya & Sejarah',
    'Kuliner',
    'Hiburan & Rekreasi',
    'Religi',
  ];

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
              'Atur preferensi perjalananmu di ${widget.selectedCity.cityName}.',
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 28),

            const Text(
              '1. Berapa budget perjalananmu?',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 12),

            ...budgets.map((budget) {
              return _buildOption(
                title: budget,
                selected: selectedBudget == budget,
                onTap: () {
                  setState(() => selectedBudget = budget);
                },
              );
            }),

            const SizedBox(height: 24),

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
                  setState(() => selectedDuration = duration);
                },
              );
            }),

            const SizedBox(height: 24),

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

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed:
                    selectedBudget != null &&
                        selectedDuration != null &&
                        selectedCategories.isNotEmpty
                    ? () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Preferensi perjalanan berhasil dipilih!',
                            ),
                          ),
                        );
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.orange,
                  foregroundColor: AppColors.white,
                ),
                child: const Text('Cari Rekomendasi'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption({
    required String title,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: selected ? AppColors.softOrange : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.orange : AppColors.border,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGreen,
                  ),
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
