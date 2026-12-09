import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

class CampusMeetingSpotOption {
  final String title;
  final String subtitle;
  final IconData icon;

  const CampusMeetingSpotOption({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

/// Official UDINUS Campus Meeting Spot Picker.
/// Enforces 4px spacing grid, >=12px readable labels, and restrained chrome.
class CampusMeetingSpotPicker extends StatelessWidget {
  final String selectedSpot;
  final ValueChanged<String> onSpotSelected;
  final TextEditingController locationNotesController;

  static const List<CampusMeetingSpotOption> spots = [
    CampusMeetingSpotOption(
      title: 'Perpustakaan Gedung H Lantai 2',
      subtitle: 'Area Meja Diskusi Mahasiswa (Kondusif & AC)',
      icon: Icons.local_library_outlined,
    ),
    CampusMeetingSpotOption(
      title: 'Gedung H Lantai 1',
      subtitle: 'Co-Working Space & Area Belajar Mandiri',
      icon: Icons.laptop_chromebook_rounded,
    ),
    CampusMeetingSpotOption(
      title: 'Kantin Gedung D',
      subtitle: 'Area Gazebo Diskusi Santai Luar Ruangan',
      icon: Icons.restaurant_outlined,
    ),
    CampusMeetingSpotOption(
      title: 'Lab Komputer Gedung D Lantai 2',
      subtitle: 'Area Diskusi Depan Ruang Lab D.2.K',
      icon: Icons.computer_rounded,
    ),
  ];

  const CampusMeetingSpotPicker({
    super.key,
    required this.selectedSpot,
    required this.onSpotSelected,
    required this.locationNotesController,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Row(
          children: [
            Icon(Icons.place_outlined, size: 18, color: AppColors.primary),
            SizedBox(width: 8),
            Text(
              'Titik Temu Resmi Kampus UDINUS',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Pilih area kampus resmi untuk keamanan dan kemudahan verifikasi kehadiran',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),

        ...spots.map((spot) {
          final isSelected = selectedSpot == spot.title;

          return Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                onSpotSelected(spot.title);
              },
              borderRadius: BorderRadius.circular(12),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: AppTypography.motionCurve,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isSelected ? AppColors.primaryFill : AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? AppColors.primary : AppColors.border,
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.surfaceVariant,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        spot.icon,
                        size: 20,
                        color: isSelected ? Colors.white : AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            spot.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight:
                                  isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            spot.subtitle,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: isSelected ? 6 : 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),

        const SizedBox(height: 8),

        TextFormField(
          controller: locationNotesController,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: AppColors.textPrimary,
          ),
          decoration: const InputDecoration(
            labelText: 'Catatan Meja / Posisi Spesifik',
            hintText: 'Contoh: Meja no. 4 dekat jendela / stopkontak',
            prefixIcon: Icon(
              Icons.edit_location_alt_outlined,
              size: 18,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
