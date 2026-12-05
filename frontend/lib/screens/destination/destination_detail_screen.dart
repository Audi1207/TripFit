import 'package:flutter/material.dart';

import '../../models/destination.dart';
import '../../theme/app_colors.dart';
import '../../services/api_service.dart';

import 'package:url_launcher/url_launcher.dart';

class DestinationDetailScreen extends StatefulWidget {
  final Destination destination;

  const DestinationDetailScreen({super.key, required this.destination});

  @override
  State<DestinationDetailScreen> createState() =>
      _DestinationDetailScreenState();
}

class _DestinationDetailScreenState extends State<DestinationDetailScreen> {
  Destination get destination => widget.destination;

  bool _isFavorite = false;
  bool _isLoadingFavorite = true;
  bool _isUpdatingFavorite = false;

  @override
  void initState() {
    super.initState();
    _checkFavorite();
  }

  Future<void> _checkFavorite() async {
    try {
      final favorites = await ApiService.getFavorites();

      if (!mounted) return;

      setState(() {
        _isFavorite = favorites.any((item) => item.id == destination.id);
        _isLoadingFavorite = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoadingFavorite = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_isUpdatingFavorite) return;

    setState(() {
      _isUpdatingFavorite = true;
    });

    try {
      if (_isFavorite) {
        await ApiService.removeFavorite(destination.id);
      } else {
        await ApiService.addFavorite(destination.id);
      }

      if (!mounted) return;

      setState(() {
        _isFavorite = !_isFavorite;
        _isUpdatingFavorite = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite
                ? 'Destinasi berhasil disimpan ke Favorite'
                : 'Destinasi dihapus dari Favorite',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isUpdatingFavorite = false;
      });

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal memperbarui Favorite: $e')));
    }
  }

  String _formatPrice(int? price) {
    if (price == null) return 'Belum tersedia';
    if (price == 0) return 'Gratis';

    final formatted = price.toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
      (match) => '.',
    );

    return 'Rp$formatted';
  }

  String _getPriceLabel(bool isCulinary) {
    if (isCulinary) {
      final min = destination.mainFoodPriceMin;
      final max = destination.mainFoodPriceMax;

      if (min != null && max != null) {
        if (min == max) return _formatPrice(min);

        return '${_formatPrice(min)} – ${_formatPrice(max)}';
      }

      if (min != null) return 'Mulai ${_formatPrice(min)}';
      if (max != null) return 'Hingga ${_formatPrice(max)}';

      return 'Harga belum tersedia';
    }

    return _formatPrice(destination.ticketPrice);
  }

  @override
  Widget build(BuildContext context) {
    final isCulinary = destination.categories.contains('Kuliner');

    final cityName =
        destination.city?.cityName ?? destination.administrativeCityRegency;

    final address = destination.address?.trim().isNotEmpty == true
        ? destination.address!.trim()
        : 'Alamat belum tersedia';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(
            Icons.arrow_back_rounded,
            color: AppColors.darkGreen,
          ),
        ),
        title: const Text(
          'Detail Destinasi',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // KATEGORI DAN BOOKMARK
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: destination.categories.map((category) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.softOrange,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            category,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.orange,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: _isLoadingFavorite || _isUpdatingFavorite
                        ? null
                        : _toggleFavorite,
                    icon: _isLoadingFavorite
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(
                            _isFavorite
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: AppColors.orange,
                            size: 26,
                          ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // NAMA DESTINASI
              Text(
                destination.destinationName,
                style: const TextStyle(
                  fontSize: 26,
                  height: 1.25,
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
              ),

              const SizedBox(height: 12),

              // KOTA DAN RATING
              Wrap(
                spacing: 16,
                runSpacing: 8,
                children: [
                  _metaItem(
                    Icons.location_on_outlined,
                    cityName.isNotEmpty ? cityName : 'Lokasi belum tersedia',
                  ),
                  _metaItem(
                    Icons.star_rounded,
                    destination.rating != null
                        ? destination.rating!.toStringAsFixed(1)
                        : 'Rating belum tersedia',
                    iconColor: const Color(0xFFF5B942),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // INFORMASI HARGA
              _sectionTitle(
                isCulinary ? 'Informasi Kuliner' : 'Informasi Tiket',
              ),

              const SizedBox(height: 14),

              _infoRow(
                Icons.payments_outlined,
                isCulinary ? 'Kisaran Harga' : 'Harga Tiket Masuk',
                _getPriceLabel(isCulinary),
              ),

              if (isCulinary &&
                  destination.foodSpecialty?.isNotEmpty == true) ...[
                _divider(),
                _infoRow(
                  Icons.restaurant_outlined,
                  'Spesialisasi Kuliner',
                  destination.foodSpecialty!,
                ),
              ],

              if (destination.googleReviewCount != null) ...[
                _divider(),
                _infoRow(
                  Icons.rate_review_outlined,
                  'Jumlah Ulasan',
                  '${destination.googleReviewCount} ulasan',
                ),
              ],

              if (destination.reviewSummary?.isNotEmpty == true) ...[
                const SizedBox(height: 28),
                _sectionTitle('Ringkasan Ulasan'),
                const SizedBox(height: 10),
                Text(
                  destination.reviewSummary!,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.7,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],

              const SizedBox(height: 28),

              // LOKASI
              _sectionTitle('Lokasi'),
              const SizedBox(height: 14),

              _infoRow(Icons.location_on_outlined, 'Alamat Lengkap', address),

              const SizedBox(height: 28),

              // TOMBOL LOKASI
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed:
                      destination.latitude != null &&
                          destination.longitude != null
                      ? () async {
                          final mapUrl = Uri.parse(
                            'https://www.google.com/maps/search/?api=1&query=${destination.latitude},${destination.longitude}',
                          );

                          try {
                            await launchUrl(
                              mapUrl,
                              mode: LaunchMode.externalApplication,
                            );
                          } catch (e) {
                            if (!context.mounted) return;

                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Gagal membuka Google Maps.'),
                              ),
                            );
                          }
                        }
                      : null,
                  icon: const Icon(Icons.map_outlined),
                  label: const Text('Lihat Lokasi'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.orange,
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: AppColors.border,
                    disabledForegroundColor: AppColors.secondaryText,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 17,
        fontWeight: FontWeight.bold,
        color: AppColors.darkGreen,
      ),
    );
  }

  Widget _metaItem(
    IconData icon,
    String value, {
    Color iconColor = AppColors.orange,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 17, color: iconColor),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.softOrange,
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 19, color: AppColors.orange),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return const Divider(height: 1, thickness: 0.7, color: AppColors.border);
  }
}
