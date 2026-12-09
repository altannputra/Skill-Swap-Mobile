import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/token_transaction.dart';

class TransactionItemCard extends StatelessWidget {
  final TokenTransaction transaction;

  const TransactionItemCard({super.key, required this.transaction});

  static String formatDate(DateTime dt) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agu',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];
    final hour = dt.hour.toString().padLeft(2, '0');
    final min = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${months[dt.month - 1]} ${dt.year} • $hour:$min WIB';
  }

  static Color _aaColorForType(TransactionType type) {
    switch (type) {
      case TransactionType.initialGrant:
        return AppColors.primaryDark;
      case TransactionType.escrowHold:
        return AppColors.escrowPurpleDark;
      case TransactionType.escrowRelease:
        return AppColors.dinusGreenDark;
      case TransactionType.escrowRefund:
        return const Color(0xFF0369A1);
      case TransactionType.emergencyFaucet:
        return AppColors.tokenGoldDark;
    }
  }

  static Color _bgColorForType(TransactionType type) {
    switch (type) {
      case TransactionType.initialGrant:
        return AppColors.primaryFill;
      case TransactionType.escrowHold:
        return AppColors.escrowPurpleBg;
      case TransactionType.escrowRelease:
        return AppColors.dinusGreenBg;
      case TransactionType.escrowRefund:
        return const Color(0xFFE0F2FE);
      case TransactionType.emergencyFaucet:
        return AppColors.tokenGoldBg;
    }
  }

  static void showDetailSheet(BuildContext context, TokenTransaction tx) {
    final isCredit = tx.isCredit;
    final amountColor =
        isCredit ? AppColors.dinusGreenDark : AppColors.dangerDark;
    final amountBg = isCredit
        ? AppColors.dinusGreenBg
        : AppColors.danger.withValues(alpha: 0.1);
    final amountBorder = isCredit
        ? AppColors.dinusGreen.withValues(alpha: 0.28)
        : AppColors.danger.withValues(alpha: 0.25);
    final typeColor = _aaColorForType(tx.type);
    final typeBg = _bgColorForType(tx.type);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: typeBg,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(tx.type.icon, size: 22, color: typeColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tx.type.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: typeColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          tx.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: amountBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: amountBorder),
                    ),
                    child: Text(
                      tx.formattedAmount,
                      style: AppTypography.mono(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: amountColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                tx.description,
                style: const TextStyle(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    _DetailRow(
                      label: 'Waktu',
                      value: formatDate(tx.timestamp),
                    ),
                    if (tx.counterpartyName != null) ...[
                      const SizedBox(height: 8),
                      _DetailRow(
                        label: 'Pihak Terkait',
                        value: tx.counterpartyNim != null &&
                                tx.counterpartyNim!.isNotEmpty
                            ? '${tx.counterpartyName} (${tx.counterpartyNim})'
                            : tx.counterpartyName!,
                      ),
                    ],
                    if (tx.bookingCode != null) ...[
                      const SizedBox(height: 8),
                      _DetailRow(
                        label: 'Kode Sesi',
                        value: tx.bookingCode!,
                      ),
                    ],
                    const SizedBox(height: 8),
                    _DetailRow(
                      label: 'Nomor Referensi',
                      value: tx.transactionCode,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primaryFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: AppColors.primaryDark,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        tx.type.explanation,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.primaryDark,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isCredit = transaction.isCredit;
    final amountColor =
        isCredit ? AppColors.dinusGreenDark : AppColors.dangerDark;
    final amountBg = isCredit
        ? AppColors.dinusGreenBg
        : AppColors.danger.withValues(alpha: 0.1);
    final amountBorder = isCredit
        ? AppColors.dinusGreen.withValues(alpha: 0.28)
        : AppColors.danger.withValues(alpha: 0.22);
    final typeColor = _aaColorForType(transaction.type);
    final typeBg = _bgColorForType(transaction.type);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.clayShadow,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            HapticFeedback.selectionClick();
            showDetailSheet(context, transaction);
          },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Row: Type Badge & Transaction Code
                Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: typeBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        transaction.type.icon,
                        size: 16,
                        color: typeColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: typeBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        transaction.type.label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: typeColor,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      transaction.transactionCode,
                      style: AppTypography.mono(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textTertiary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Title & Amount Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            transaction.title,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            transaction.description,
                            style: const TextStyle(
                              fontSize: 12.5,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: amountBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: amountBorder),
                      ),
                      child: Text(
                        transaction.formattedAmount,
                        style: AppTypography.mono(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: amountColor,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),
                const Divider(height: 1, color: AppColors.border),
                const SizedBox(height: 8),

                // Footer: Counterparty / Date + Booking Code + Detail Cue
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        transaction.counterpartyName != null
                            ? '${transaction.counterpartyName} • ${formatDate(transaction.timestamp)}'
                            : formatDate(transaction.timestamp),
                        style: AppTypography.mono(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (transaction.bookingCode != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          transaction.bookingCode!,
                          style: AppTypography.mono(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: AppColors.textTertiary,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 112,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: AppTypography.mono(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
