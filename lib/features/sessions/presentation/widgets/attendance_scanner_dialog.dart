import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pinput/pinput.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/session_entity.dart';

/// Role-adaptive Attendance Sheet:
/// - Learner: Live scannable QrImageView (60s auto-refresh) + 4-digit OTP + Copy button.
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
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            padding: EdgeInsets.fromLTRB(
              20,
              14,
              20,
              MediaQuery.of(context).viewInsets.bottom + 28,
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
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Header
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isLearner
                            ? AppColors.primaryFill
                            : AppColors.dinusGreen.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(
                        isLearner
                            ? Icons.qr_code_2_rounded
                            : Icons.verified_user_rounded,
                        color:
                            isLearner ? AppColors.primary : AppColors.dinusGreen,
                        size: 22,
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
                              fontSize: 16.5,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            isLearner
                                ? 'Tutor: ${widget.session.tutorName} • ${widget.session.bookingCode}'
                                : 'Learner: ${widget.session.learnerName} • ${widget.session.bookingCode}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                              fontWeight: FontWeight.w500,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Tutup',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                if (isLearner) ...[
                  // Real scannable QR card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                      boxShadow: AppColors.clayShadow,
                    ),
                    child: Column(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: QrImageView(
                            data: _liveQrPayload,
                            version: QrVersions.auto,
                            size: 172,
                            eyeStyle: const QrEyeStyle(
                              eyeShape: QrEyeShape.square,
                              color: AppColors.headerNavy,
                            ),
                            dataModuleStyle: const QrDataModuleStyle(
                              dataModuleShape: QrDataModuleShape.square,
                              color: AppColors.headerNavy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.sync_rounded,
                              size: 15,
                              color: AppColors.dinusGreen,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'QR aktif • Diperbarui dalam 00:${_qrSecondsLeft.toString().padLeft(2, '0')}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.dinusGreen,
                                fontFeatures: [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),

                  // 4-Digit Manual Attendance Code + Copy Button
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(18),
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
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color:
                                    AppColors.tokenGold.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Berlaku ${_formatClock(_otpSecondsLeft)}',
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
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ...widget.session.otpCode.split('').map((digit) {
                              return Container(
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 5),
                                width: 46,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: AppColors.surface,
                                  borderRadius: BorderRadius.circular(13),
                                  border: Border.all(
                                    color:
                                        AppColors.primary.withValues(alpha: 0.4),
                                    width: 1.5,
                                  ),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  digit,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.primary,
                                    fontFeatures: [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            const SizedBox(width: 6),
                            IconButton(
                              tooltip: 'Salin kode kehadiran',
                              onPressed: _copyOtp,
                              style: IconButton.styleFrom(
                                minimumSize: const Size(44, 44),
                                backgroundColor: AppColors.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side:
                                      const BorderSide(color: AppColors.border),
                                ),
                              ),
                              icon: Icon(
                                _copied
                                    ? Icons.check_rounded
                                    : Icons.copy_rounded,
                                size: 18,
                                color: _copied
                                    ? AppColors.dinusGreen
                                    : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Tunjukkan QR di atas ke Tutor atau sebutkan 4 angka kode kehadiran saat bertemu.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: AppColors.textSecondary,
                            height: 1.35,
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // Tutor side: Pinput 4-digit paste-friendly verification
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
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
                            fontSize: 14.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Minta ${widget.session.learnerName} membuka tiket presensi lalu ketik atau tempel 4 angkanya.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondary,
                            height: 1.4,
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
                            width: 54,
                            height: 60,
                            textStyle: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceVariant,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.border,
                                width: 1.4,
                              ),
                            ),
                          ),
                          focusedPinTheme: PinTheme(
                            width: 54,
                            height: 60,
                            textStyle: const TextStyle(
                              fontSize: 23,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.primary,
                                width: 2,
                              ),
                            ),
                          ),
                          onChanged: (_) => setState(() {}),
                          onCompleted: _submitOtp,
                        ),
                        const SizedBox(height: 14),
                        InkWell(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            _pinController.setText(widget.session.otpCode);
                          },
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primaryFill,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: AppColors.primaryLight
                                    .withValues(alpha: 0.4),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.bolt_rounded,
                                  size: 15,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Isi Kode Demo: ${widget.session.otpCode}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),
                        ElevatedButton.icon(
                          onPressed: _pinController.text.trim().length == 4
                              ? () => _submitOtp()
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.dinusGreen,
                          ),
                          icon: const Icon(Icons.verified_rounded, size: 19),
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
