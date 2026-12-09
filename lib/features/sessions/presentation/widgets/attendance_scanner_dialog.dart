import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/session_entity.dart';

/// Role-adaptive Attendance Sheet:
/// - Learner: Live scannable QrImageView (60s auto-refresh + TOTP progress bar) + 4-digit OTP + Copy button.
/// - Tutor: Paste-friendly Pinput 4-digit verification + 1-tap Demo Fill pill.
class AttendanceScannerDialog extends StatefulWidget {
  final SessionEntity session;
  final ValueChanged<String> onValidate;

  const AttendanceScannerDialog({
    super.key,
    required this.session,
    required this.onValidate,
  });

  static void show(
    BuildContext context, {
    required SessionEntity session,
    required ValueChanged<String> onValidate,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AttendanceScannerDialog(
        session: session,
        onValidate: onValidate,
      ),
    );
  }

  @override
  State<AttendanceScannerDialog> createState() =>
      _AttendanceScannerDialogState();
}

class _AttendanceScannerDialogState extends State<AttendanceScannerDialog> {
  final _pinController = TextEditingController();
  Timer? _countdownTimer;
  int _qrSecondsLeft = 60;
  int _otpSecondsLeft = 180;
  int _qrRefreshCycle = 0;
  bool _copied = false;

  @override
  void initState() {
    super.initState();
    _otpSecondsLeft = widget.session.otpExpiry > 0
        ? widget.session.otpExpiry
        : 180;

    if (widget.session.userRole == SessionRole.learner) {
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!mounted) return;
        setState(() {
          if (_qrSecondsLeft <= 1) {
            _qrSecondsLeft = 60;
            _qrRefreshCycle += 1;
          } else {
            _qrSecondsLeft -= 1;
          }
          if (_otpSecondsLeft > 0) {
            _otpSecondsLeft -= 1;
          }
        });
      });
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _pinController.dispose();
    super.dispose();
  }

  String get _liveQrPayload =>
      '${widget.session.qrToken}_C$_qrRefreshCycle';

  String _formatClock(int totalSeconds) {
    final m = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final s = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _copyOtp() {
    Clipboard.setData(ClipboardData(text: widget.session.otpCode));
    HapticFeedback.selectionClick();
    setState(() => _copied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copied = false);
    });
  }

  void _submitOtp([String? code]) {
    final otp = (code ?? _pinController.text).trim();
    if (otp.length == 4) {
      HapticFeedback.lightImpact();
      Navigator.of(context).pop();
      widget.onValidate(otp);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLearner = widget.session.userRole == SessionRole.learner;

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
                  // Drag handle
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

                  // Header
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isLearner
                              ? AppColors.primaryFill
                              : AppColors.dinusGreenBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isLearner
                                ? AppColors.primary.withValues(alpha: 0.25)
                                : AppColors.dinusGreen.withValues(alpha: 0.28),
                          ),
                        ),
                        child: Icon(
                          isLearner
                              ? Icons.qr_code_2_rounded
                              : Icons.verified_user_outlined,
                          color: isLearner
                              ? AppColors.primaryDark
                              : AppColors.dinusGreenDark,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isLearner
                                  ? 'Tiket Presensi Belajar'
                                  : 'Verifikasi Kehadiran Learner',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              isLearner
                                  ? 'Tutor: ${widget.session.tutorName} · ${widget.session.bookingCode}'
                                  : 'Learner: ${widget.session.learnerName} · ${widget.session.bookingCode}',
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

                  if (isLearner) ...[
                    // Real scannable QR card + TOTP progress bar
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border, width: 1),
                        boxShadow: AppColors.clayShadow,
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: QrImageView(
                              data: _liveQrPayload,
                              version: QrVersions.auto,
                              size: 168,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: AppColors.headerNavy,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: _qrSecondsLeft / 60,
                              minHeight: 4,
                              backgroundColor: AppColors.surfaceVariant,
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                AppColors.dinusGreen,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.sync_rounded,
                                size: 16,
                                color: AppColors.dinusGreenDark,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'QR aktif · Diperbarui dalam 00:${_qrSecondsLeft.toString().padLeft(2, '0')}',
                                style: AppTypography.mono(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.dinusGreenDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 4-Digit Manual Attendance Code + Copy Button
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
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Kode Kehadiran 4-Digit',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.tokenGoldBg,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  'Berlaku ${_formatClock(_otpSecondsLeft)}',
                                  style: AppTypography.mono(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.tokenGoldDark,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ...widget.session.otpCode.split('').map((digit) {
                                return Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 4,
                                  ),
                                  width: 48,
                                  height: 52,
                                  decoration: BoxDecoration(
                                    color: AppColors.surface,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.border,
                                      width: 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    digit,
                                    style: AppTypography.mono(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                );
                              }),
                              const SizedBox(width: 8),
                              IconButton(
                                tooltip: 'Salin kode kehadiran',
                                onPressed: _copyOtp,
                                style: IconButton.styleFrom(
                                  minimumSize: const Size(44, 44),
                                  backgroundColor: AppColors.surface,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    side: const BorderSide(
                                      color: AppColors.border,
                                    ),
                                  ),
                                ),
                                icon: Icon(
                                  _copied
                                      ? Icons.check_rounded
                                      : Icons.copy_rounded,
                                  size: 18,
                                  color: _copied
                                      ? AppColors.dinusGreenDark
                                      : AppColors.primaryDark,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Tunjukkan QR di atas ke Tutor atau sebutkan 4 angka kode kehadiran saat bertemu',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    // Tutor side: Pinput 4-digit paste-friendly verification
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                        boxShadow: AppColors.clayShadow,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Masukkan 4-Digit Kode dari Learner',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Minta ${widget.session.learnerName} membuka tiket presensi lalu ketik atau tempel 4 angkanya.',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                              height: 1.45,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Pinput(
                            length: 4,
                            controller: _pinController,
                            autofocus: true,
                            autofillHints: const [AutofillHints.oneTimeCode],
                            hapticFeedbackType: HapticFeedbackType.lightImpact,
                            defaultPinTheme: PinTheme(
                              width: 52,
                              height: 56,
                              textStyle: AppTypography.mono(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.border,
                                  width: 1,
                                ),
                              ),
                            ),
                            focusedPinTheme: PinTheme(
                              width: 52,
                              height: 56,
                              textStyle: AppTypography.mono(
                                fontSize: 22,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.surface,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: AppColors.primary,
                                  width: 2,
                                ),
                              ),
                            ),
                            onChanged: (_) => setState(() {}),
                            onCompleted: _submitOtp,
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              _pinController.setText(widget.session.otpCode);
                            },
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(minHeight: 44),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primaryFill,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.bolt_rounded,
                                    size: 16,
                                    color: AppColors.primaryDark,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Isi Kode Demo: ${widget.session.otpCode}',
                                    style: AppTypography.mono(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primaryDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: _pinController.text.trim().length == 4
                                ? () => _submitOtp()
                                : null,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                            icon: const Icon(Icons.verified_outlined, size: 18),
                            label: const Text('Verifikasi Kehadiran Learner'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
