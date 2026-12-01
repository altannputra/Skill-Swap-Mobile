import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';

/// Input Target Capaian Belajar with Collaborative Template Pattern.
/// Uses persistent TextEditingControllers so typing never drops focus or cursor.
class LearningObjectivesInput extends StatefulWidget {
  final List<String> objectives;
  final ValueChanged<List<String>> onChanged;
  final List<String> tutorTemplates;

  const LearningObjectivesInput({
    super.key,
    required this.objectives,
    required this.onChanged,
    this.tutorTemplates = const [],
  });

  @override
  State<LearningObjectivesInput> createState() =>
      _LearningObjectivesInputState();
}

class _LearningObjectivesInputState extends State<LearningObjectivesInput> {
  bool _showTemplates = true;
  late List<TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _controllers = widget.objectives
        .map((text) => TextEditingController(text: text))
        .toList();
  }

  @override
  void didUpdateWidget(covariant LearningObjectivesInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Sync controllers only if length changed or external update (e.g. template pick)
    while (_controllers.length < widget.objectives.length) {
      _controllers.add(
        TextEditingController(text: widget.objectives[_controllers.length]),
      );
    }
    while (_controllers.length > widget.objectives.length) {
      _controllers.removeLast().dispose();
    }
    for (int i = 0; i < widget.objectives.length; i++) {
      if (_controllers[i].text != widget.objectives[i]) {
        _controllers[i].text = widget.objectives[i];
      }
    }
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _addObjective() {
    if (widget.objectives.length < 3) {
      HapticFeedback.selectionClick();
      final updated = List<String>.from(widget.objectives)..add('');
      widget.onChanged(updated);
    }
  }

  void _removeObjective(int index) {
    if (widget.objectives.length > 1) {
      HapticFeedback.selectionClick();
      final updated = List<String>.from(widget.objectives)..removeAt(index);
      widget.onChanged(updated);
    }
  }

  void _updateObjective(int index, String val) {
    final updated = List<String>.from(widget.objectives);
    updated[index] = val;
    widget.onChanged(updated);
  }

  void _pickTemplate(String template) {
    HapticFeedback.selectionClick();
    final current = List<String>.from(widget.objectives);
    final emptyIdx = current.indexWhere((o) => o.trim().isEmpty);
    if (emptyIdx != -1) {
      current[emptyIdx] = template;
      widget.onChanged(current);
    } else if (current.length < 3) {
      current.add(template);
      widget.onChanged(current);
    }
  }

  bool _isTemplateUsed(String template) {
    return widget.objectives.any(
      (o) => o.trim().toLowerCase() == template.trim().toLowerCase(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasTemplates = widget.tutorTemplates.isNotEmpty;
    final allSlotsUsed = widget.objectives.length >= 3 &&
        widget.objectives.every((o) => o.trim().isNotEmpty);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.fact_check_outlined,
                  size: 17,
                  color: AppColors.primary,
                ),
                SizedBox(width: 8),
                Text(
                  'Target Capaian Belajar',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.tokenGold.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '${widget.objectives.length}/3 Target',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.tokenGoldDark,
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Pilih rekomendasi materi dari Tutor atau tulis target belajar Anda sendiri.',
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),

        if (hasTemplates) ...[
          InkWell(
            onTap: () => setState(() => _showTemplates = !_showTemplates),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              constraints: const BoxConstraints(minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryFill,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: AppColors.primary.withValues(alpha: 0.22),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 16,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Saran target dari Tutor — ketuk untuk memilih',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  Icon(
                    _showTemplates
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppColors.primaryDark,
                  ),
                ],
              ),
            ),
          ),
          if (_showTemplates) ...[
            const SizedBox(height: 8),
            ...widget.tutorTemplates.map((tpl) {
              final used = _isTemplateUsed(tpl);
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: InkWell(
                  onTap: used || allSlotsUsed ? null : () => _pickTemplate(tpl),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: used
                          ? AppColors.dinusGreen.withValues(alpha: 0.08)
                          : AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: used
                            ? AppColors.dinusGreen.withValues(alpha: 0.4)
                            : AppColors.border,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          used
                              ? Icons.check_circle_rounded
                              : Icons.add_circle_outline_rounded,
                          size: 17,
                          color: used
                              ? AppColors.dinusGreen
                              : AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            tpl,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: used
                                  ? AppColors.dinusGreen
                                  : AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 10),
            const Text(
              'Target yang akan Anda bawa:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],

        // Stable controller-backed inputs (never lose focus while typing)
        ...List.generate(widget.objectives.length, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  decoration: BoxDecoration(
                    color: AppColors.primaryFill,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDark,
                      fontFeatures: [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _controllers[index],
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textPrimary,
                    ),
                    onChanged: (val) => _updateObjective(index, val),
                    decoration: InputDecoration(
                      hintText: index == 0
                          ? 'Ketik atau pilih saran target di atas'
                          : 'Target belajar ke-${index + 1}...',
                    ),
                  ),
                ),
                if (widget.objectives.length > 1) ...[
                  const SizedBox(width: 4),
                  IconButton(
                    tooltip: 'Hapus target',
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 44,
                    ),
                    icon: const Icon(
                      Icons.remove_circle_outline_rounded,
                      size: 21,
                      color: AppColors.danger,
                    ),
                    onPressed: () => _removeObjective(index),
                  ),
                ],
              ],
            ),
          );
        }),

        if (widget.objectives.length < 3) ...[
          const SizedBox(height: 2),
          OutlinedButton.icon(
            onPressed: _addObjective,
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(0, 42),
              foregroundColor: AppColors.primary,
              side: BorderSide(
                color: AppColors.primary.withValues(alpha: 0.35),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.add_rounded, size: 18),
            label: const Text(
              'Tambah Target Belajar',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ],
    );
  }
}
