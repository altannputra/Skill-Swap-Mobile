import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class ClosedEconomyBanner extends StatefulWidget {
  const ClosedEconomyBanner({super.key});

  @override
  State<ClosedEconomyBanner> createState() => _ClosedEconomyBannerState();
}

class _ClosedEconomyBannerState extends State<ClosedEconomyBanner> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.22),
        ),
        boxShadow: AppColors.clayShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () => setState(() => _expanded = !_expanded),
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.primaryFill,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.swap_horiz_rounded,
                        size: 20,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 11),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sistem Barter Kampus (Tanpa Uang)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          SizedBox(height: 1),
                          Text(
                            '1 Token = 1 Jam belajar, tanpa top-up atau tarik tunai',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: AppColors.primary,
                    ),
                  ],
                ),
                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: const Padding(
                    padding: EdgeInsets.only(top: 12),
                    child: Column(
                      children: [
                        Divider(height: 1, color: AppColors.border),
                        SizedBox(height: 10),
                        _RuleItem(
                          icon: Icons.card_giftcard_rounded,
                          text:
                              'Setiap mahasiswa baru UDINUS langsung dibekali 3 token awal.',
                        ),
                        SizedBox(height: 7),
                        _RuleItem(
                          icon: Icons.school_outlined,
                          text:
                              'Ajarkan keahlianmu kepada teman kampus untuk menambah token.',
                        ),
                        SizedBox(height: 7),
                        _RuleItem(
                          icon: Icons.verified_outlined,
                          text:
                              'Token untuk sesi terjadwal aman dan kembali penuh jika dibatalkan.',
                        ),
                      ],
                    ),
                  ),
                  crossFadeState: _expanded
                      ? CrossFadeState.showSecond
                      : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 200),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RuleItem extends StatelessWidget {
  final IconData icon;
  final String text;

  const _RuleItem({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
