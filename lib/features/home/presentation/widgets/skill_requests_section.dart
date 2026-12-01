import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/gradient_card.dart';
import '../../domain/entities/skill_request.dart';

/// Student Skill Requests Section (Reverse Marketplace).
/// Includes category filter chips, interactive offer state, and high-contrast badges.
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
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.3,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Bantu sesama mahasiswa & raih 1 Token/sesi',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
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
                      _showAll ? 'Ringkas' : 'Lihat Semua (${filtered.length})',
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primary,
                      ),
                    ),
                    Icon(
                      _showAll
                          ? Icons.expand_less_rounded
                          : Icons.chevron_right_rounded,
                      size: 17,
                      color: AppColors.primary,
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
                    fontWeight: active ? FontWeight.w700 : FontWeight.w600,
                    color: active ? Colors.white : AppColors.textSecondary,
                  ),
                  backgroundColor: AppColors.surface,
                  selectedColor: AppColors.primary,
                  side: BorderSide(
                    color: active ? AppColors.primary : AppColors.border,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  showCheckmark: false,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
              );
            }).toList(),
          ),
        ),

        const SizedBox(height: 14),

        if (visibleRequests.isEmpty)
          GradientCard(
            borderRadius: 18,
            padding: const EdgeInsets.all(20),
            backgroundColor: AppColors.surface,
            borderColor: AppColors.border,
            child: Column(
              children: [
                const Icon(
                  Icons.inbox_outlined,
                  size: 30,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Belum ada permintaan pada kategori ini.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (widget.onCreateRequestTap != null) ...[
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: widget.onCreateRequestTap,
                    icon: const Icon(Icons.add_rounded, size: 17),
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
            separatorBuilder: (_, __) => const SizedBox(height: 12),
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
          ? AppColors.dinusGreen.withValues(alpha: 0.45)
          : AppColors.border,
      backgroundColor: AppColors.surface,
      borderWidth: 1.2,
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
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryFill,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    request.category,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.tokenGold.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.tokenGold.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.toll_rounded,
                      size: 13,
                      color: AppColors.tokenGoldDark,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '+${request.tokenBounty} Token',
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.tokenGoldDark,
                        fontFeatures: [FontFeature.tabularFigures()],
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
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              height: 1.35,
            ),
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.primaryFill,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.border),
                ),
                alignment: Alignment.center,
                child: Text(
                  initial,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${request.requesterName} • ${request.requesterFaculty}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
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
                size: 15,
                color: AppColors.textSecondary,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  request.preferredTime,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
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
                    duration: const Duration(milliseconds: 200),
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isOffered
                          ? AppColors.dinusGreen.withValues(alpha: 0.14)
                          : AppColors.primary,
                      borderRadius: BorderRadius.circular(12),
                      border: isOffered
                          ? Border.all(
                              color:
                                  AppColors.dinusGreen.withValues(alpha: 0.45),
                            )
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isOffered
                              ? Icons.check_circle_rounded
                              : Icons.handshake_outlined,
                          size: 15,
                          color:
                              isOffered ? AppColors.dinusGreen : Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isOffered ? 'Tawaran Terkirim' : 'Tawarkan Bantu',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color:
                                isOffered ? AppColors.dinusGreen : Colors.white,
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
