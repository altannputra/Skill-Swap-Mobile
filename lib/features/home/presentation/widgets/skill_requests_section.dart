import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/gradient_card.dart';
import '../../domain/entities/skill_request.dart';

/// Student Skill Requests Section (Reverse Marketplace).
/// 4px spacing grid, accessible >=44dp touch targets, and restrained chrome.
class SkillRequestsSection extends StatefulWidget {
  final List<SkillRequest> requests;
  final bool Function(String requestId)? isOffered;
  final ValueChanged<SkillRequest>? onOfferTap;
  final VoidCallback? onCreateRequestTap;

  const SkillRequestsSection({
    super.key,
    required this.requests,
    this.isOffered,
    this.onOfferTap,
    this.onCreateRequestTap,
  });

  @override
  State<SkillRequestsSection> createState() => _SkillRequestsSectionState();
}

class _SkillRequestsSectionState extends State<SkillRequestsSection> {
  String _selectedCategory = 'Semua';
  bool _showAll = false;

  @override
  Widget build(BuildContext context) {
    final categories = <String>{
      'Semua',
      ...widget.requests.map((r) => r.category),
    }.toList();

    if (!categories.contains(_selectedCategory)) {
      _selectedCategory = 'Semua';
    }

    final filtered = _selectedCategory == 'Semua'
        ? widget.requests
        : widget.requests
            .where((r) => r.category == _selectedCategory)
            .toList();

    final visibleRequests =
        _showAll || filtered.length <= 3 ? filtered : filtered.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header Row
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Permintaan Belajar Mahasiswa',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Bantu sesama mahasiswa dan raih 1 Token per sesi',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (filtered.length > 3)
              TextButton(
                onPressed: () => setState(() => _showAll = !_showAll),
                style: TextButton.styleFrom(
                  minimumSize: const Size(48, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _showAll ? 'Ringkas' : 'Semua (${filtered.length})',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      _showAll
                          ? Icons.expand_less_rounded
                          : Icons.chevron_right_rounded,
                      size: 18,
                      color: AppColors.primaryDark,
                    ),
                  ],
                ),
              ),
          ],
        ),

        const SizedBox(height: 12),

        // Horizontal Category Filter Pills
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((cat) {
              final active = cat == _selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat),
                  selected: active,
                  onSelected: (_) {
                    HapticFeedback.selectionClick();
                    setState(() => _selectedCategory = cat);
                  },
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    color: active ? Colors.white : AppColors.textSecondary,
                  ),
                  backgroundColor: AppColors.surface,
                  selectedColor: AppColors.primary,
                  side: BorderSide(
                    color: active ? AppColors.primary : AppColors.border,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 12),

        if (visibleRequests.isEmpty)
          GradientCard(
            borderRadius: 20,
            padding: const EdgeInsets.all(20),
            backgroundColor: AppColors.surface,
            borderColor: AppColors.border,
            shadows: AppColors.clayShadow,
            child: Column(
              children: [
                const Icon(
                  Icons.inbox_outlined,
                  size: 28,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Belum ada permintaan pada kategori ini',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (widget.onCreateRequestTap != null) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: widget.onCreateRequestTap,
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(160, 44),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Buat Permintaan Belajar'),
                  ),
                ],
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleRequests.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final item = visibleRequests[index];
              final offered = widget.isOffered?.call(item.id) ?? false;
              return _RequestCard(
                request: item,
                isOffered: offered,
                onOfferTap: () {
                  HapticFeedback.lightImpact();
                  widget.onOfferTap?.call(item);
                },
              );
            },
          ),
      ],
    );
  }
}

class _RequestCard extends StatelessWidget {
  final SkillRequest request;
  final bool isOffered;
  final VoidCallback? onOfferTap;

  const _RequestCard({
    required this.request,
    required this.isOffered,
    this.onOfferTap,
  });

  @override
  Widget build(BuildContext context) {
    final initial = request.requesterName.isNotEmpty
        ? request.requesterName[0].toUpperCase()
        : 'M';

    return GradientCard(
      borderRadius: 20,
      padding: const EdgeInsets.all(16),
      borderColor: isOffered
          ? AppColors.dinusGreen.withValues(alpha: 0.4)
          : AppColors.border,
      backgroundColor: AppColors.surface,
      borderWidth: 1,
      shadows: AppColors.clayShadow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Text(
                    request.category,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tokenGoldBg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.tokenGold.withValues(alpha: 0.35),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.toll_rounded,
                      size: 14,
                      color: AppColors.tokenGoldDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${request.tokenBounty} Token',
                      style: AppTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.tokenGoldDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            request.title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.headerNavy,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${request.requesterName} · ${request.requesterFaculty}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.schedule_outlined,
                size: 16,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  request.preferredTime,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onOfferTap,
                  borderRadius: BorderRadius.circular(12),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: AppTypography.motionCurve,
                    constraints: const BoxConstraints(minHeight: 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isOffered
                          ? AppColors.dinusGreenBg
                          : AppColors.primaryFill,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isOffered
                            ? AppColors.dinusGreen.withValues(alpha: 0.35)
                            : AppColors.primary.withValues(alpha: 0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isOffered
                              ? Icons.check_circle_rounded
                              : Icons.handshake_outlined,
                          size: 16,
                          color: isOffered
                              ? AppColors.dinusGreenDark
                              : AppColors.primaryDark,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isOffered ? 'Tawaran Terkirim' : 'Tawarkan Bantu',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: isOffered
                                ? AppColors.dinusGreenDark
                                : AppColors.primaryDark,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
