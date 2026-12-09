import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/session_entity.dart';

/// Session Review & Escrow Release Bottom Sheet.
/// 4px spacing grid, >=44dp touch targets, WCAG AA contrast, zero exclamation marks.
class SessionReviewDialog extends StatefulWidget {
  final SessionEntity session;
  final void Function(double rating, String comment) onSubmit;

  const SessionReviewDialog({
    super.key,
    required this.session,
    required this.onSubmit,
  });

  static void show(
    BuildContext context, {
    required SessionEntity session,
    required void Function(double rating, String comment) onSubmit,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SessionReviewDialog(
        session: session,
        onSubmit: onSubmit,
      ),
    );
  }

  @override
  State<SessionReviewDialog> createState() => _SessionReviewDialogState();
}

class _SessionReviewDialogState extends State<SessionReviewDialog> {
  double _rating = 5.0;
  final _commentController = TextEditingController(
    text: 'Penjelasan materi sangat runtut, jelas, dan tepat waktu.',
  );

  static const _quickTags = [
    'Materi Jelas',
    'Tepat Waktu',
    'Sabar Membimbing',
    'Praktik Langsung',
  ];
  final Set<String> _selectedTags = {'Materi Jelas', 'Tepat Waktu'};

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _toggleTag(String tag) {
    HapticFeedback.selectionClick();
    setState(() {
      if (_selectedTags.contains(tag)) {
        _selectedTags.remove(tag);
      } else {
        _selectedTags.add(tag);
      }
      if (_selectedTags.isNotEmpty) {
        _commentController.text =
            'Tutor sangat membantu: ${_selectedTags.join(', ')}.';
      }
    });
  }

  void _submit() {
    if (_rating > 0 && _commentController.text.trim().isNotEmpty) {
      HapticFeedback.lightImpact();
      Navigator.of(context).pop();
      widget.onSubmit(_rating, _commentController.text.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      type: MaterialType.transparency,
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Container(
            decoration: const BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              12,
              20,
              MediaQuery.of(context).viewInsets.bottom + 24,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.textMuted,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.tokenGoldBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.tokenGold.withValues(alpha: 0.35),
                          ),
                        ),
                        child: const Icon(
                          Icons.star_outline_rounded,
                          color: AppColors.tokenGoldDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ulasan Sesi & Cairkan Token',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tutor: ${widget.session.tutorName} (${widget.session.tutorNim})',
                              style: AppTypography.mono(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Tutup',
                        constraints: const BoxConstraints(
                          minWidth: 44,
                          minHeight: 44,
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close_rounded,
                          size: 20,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Star Rating Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Beri Bintang Kepuasan Belajar',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final starIndex = index + 1;
                            final isFilled = starIndex <= _rating;

                            return IconButton(
                              tooltip: '$starIndex bintang',
                              constraints: const BoxConstraints(
                                minWidth: 44,
                                minHeight: 44,
                              ),
                              icon: Icon(
                                isFilled
                                    ? Icons.star_rounded
                                    : Icons.star_outline_rounded,
                                color: isFilled
                                    ? AppColors.tokenGold
                                    : AppColors.textSecondary,
                                size: 32,
                              ),
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                setState(() => _rating = starIndex.toDouble());
                              },
                            );
                          }),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _rating == 5.0
                              ? 'Sangat Memuaskan (5.0)'
                              : _rating >= 4.0
                                  ? 'Bagus & Bermanfaat (${_rating.toStringAsFixed(1)})'
                                  : 'Cukup (${_rating.toStringAsFixed(1)})',
                          style: AppTypography.mono(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.tokenGoldDark,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Quick Review Tags
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _quickTags.map((tag) {
                      final active = _selectedTags.contains(tag);
                      return ChoiceChip(
                        label: Text(tag),
                        selected: active,
                        onSelected: (_) => _toggleTag(tag),
                        showCheckmark: false,
                        selectedColor: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        side: BorderSide(
                          color: active ? AppColors.primary : AppColors.border,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: active
                              ? Colors.white
                              : AppColors.textSecondary,
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Catatan Ulasan Pembelajaran',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _commentController,
                    maxLines: 3,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                      color: AppColors.textPrimary,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Tuliskan pengalaman belajar Anda bersama Tutor',
                    ),
                  ),

                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.escrowPurpleBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.escrowPurple.withValues(alpha: 0.25),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.lock_open_rounded,
                          color: AppColors.escrowPurpleDark,
                          size: 18,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            '1 Token yang ditahan akan langsung masuk ke dompet Tutor setelah ulasan dikirim',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppColors.escrowPurpleDark,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton.icon(
                    onPressed: _submit,
                    icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                    label: const Text('Kirim Ulasan & Cairkan 1 Token'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
