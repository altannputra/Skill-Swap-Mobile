import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/status_badge.dart';
import '../../../../core/widgets/udinus_logo_badge.dart';
import '../../../explore/presentation/pages/explore_page.dart';
import '../../../sessions/presentation/pages/session_attendance_page.dart';
import '../../../wallet/presentation/pages/wallet_ledger_page.dart';
import '../../data/repositories/mock_home_repository_impl.dart';
import '../../domain/entities/active_session.dart';
import '../../domain/entities/skill_request.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/wallet_summary.dart';
import '../../domain/repositories/home_repository.dart';
import '../controllers/home_controller.dart';
import '../widgets/attendance_hero_card.dart';
import '../widgets/emergency_faucet_banner.dart';
import '../widgets/home_header.dart';
import '../widgets/home_modals.dart';
import '../widgets/quick_actions_grid.dart';
import '../widgets/skill_requests_section.dart';
import '../widgets/wallet_hero_card.dart';

/// Responsive Home Page (Beranda).
/// Connects seamlessly to MainNavigationShell tabs via [onSwitchTab],
/// uses Skeletonizer during initial fetch, restrained staggered entrance via
/// flutter_animate, and strict 4px spacing scale.
class HomePage extends StatefulWidget {
  final HomeRepository? repository;
  final ValueChanged<int>? onSwitchTab;

  const HomePage({
    super.key,
    this.repository,
    this.onSwitchTab,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = HomeController(widget.repository ?? MockHomeRepositoryImpl());
    _controller.loadDashboardData();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _navigateToTabOrPush(int tabIndex, Widget fallbackPage) {
    if (widget.onSwitchTab != null) {
      widget.onSwitchTab!(tabIndex);
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => fallbackPage),
    );
  }

  void _showNotificationSnack(
    String message, {
    IconData icon = Icons.info_outline_rounded,
    Color iconColor = AppColors.primary,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  Widget _animateSection(Widget child, int index, bool reduceMotion) {
    if (reduceMotion) return child;
    final delay = Duration(milliseconds: index * 48);
    return child
        .animate()
        .fadeIn(
          delay: delay,
          duration: const Duration(milliseconds: 320),
          curve: AppTypography.motionCurve,
        )
        .slideY(
          begin: 0.025,
          end: 0,
          delay: delay,
          duration: const Duration(milliseconds: 320),
          curve: AppTypography.motionCurve,
        );
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.status == HomeStatus.loading &&
              _controller.userProfile == null) {
            return const _HomeLoadingSkeleton();
          }

          if (_controller.status == HomeStatus.error) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.danger,
                      size: 40,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Gagal memuat data: ${_controller.errorMessage}',
                      style: const TextStyle(color: AppColors.textSecondary),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _controller.loadDashboardData,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            );
          }

          final profile = _controller.userProfile!;
          final wallet = _controller.walletSummary!;
          final activeSession = _controller.activeSession;
          final requests = _controller.skillRequests;

          final walletWidget = WalletHeroCard(
            wallet: wallet,
            onLedgerTap: () => _navigateToTabOrPush(3, const WalletLedgerPage()),
            onSimulateZeroBalance: () {
              _controller.simulateZeroBalance();
              _showNotificationSnack(
                'Demo: Saldo 0 disimulasikan, Banner Token Bantuan aktif',
                icon: Icons.science_outlined,
                iconColor: AppColors.tokenGoldDark,
              );
            },
          );

          final quickActionsWidget = QuickActionsGrid(
            onScanQrTap: () =>
                _navigateToTabOrPush(1, const SessionAttendancePage()),
            onExploreTutorsTap: () =>
                _navigateToTabOrPush(2, const ExplorePage()),
            onRequestSkillTap: _openRequestSkillSheet,
            onScheduleTap: () => ScheduleOverviewSheet.show(
              context,
              activeSession: activeSession,
              onOpenPresensiTab: () =>
                  _navigateToTabOrPush(1, const SessionAttendancePage()),
            ),
          );

          final attendanceWidget = activeSession == null
              ? null
              : AttendanceHeroCard(
                  session: activeSession,
                  isLearner: _controller.isLearner,
                  onToggleObjective: _controller.toggleObjective,
                  onValidateOtp: (otp) {
                    final ok = _controller.validateAttendanceWithOtp(otp);
                    if (ok) {
                      _showNotificationSnack(
                        'OTP valid, sesi selesai & 1 Token cair ke Tutor',
                        icon: Icons.check_circle_rounded,
                        iconColor: AppColors.dinusGreenDark,
                      );
                    } else {
                      _showNotificationSnack(
                        'Kode OTP salah atau tidak cocok',
                        icon: Icons.error_outline_rounded,
                        iconColor: AppColors.dangerDark,
                      );
                    }
                  },
                );

          final requestsWidget = SkillRequestsSection(
            requests: requests,
            isOffered: _controller.hasOfferedFor,
            onCreateRequestTap: _openRequestSkillSheet,
            onOfferTap: (req) {
              final already = _controller.hasOfferedFor(req.id);
              _controller.toggleOfferForRequest(req.id);
              _showNotificationSnack(
                already
                    ? 'Tawaran bimbingan untuk ${req.requesterName} dibatalkan'
                    : 'Tawaran bimbingan terkirim ke ${req.requesterName}',
                icon: already
                    ? Icons.undo_rounded
                    : Icons.handshake_outlined,
                iconColor:
                    already ? AppColors.textSecondary : AppColors.dinusGreenDark,
              );
            },
          );

          return RefreshIndicator(
            color: AppColors.primary,
            backgroundColor: AppColors.surface,
            onRefresh: _controller.loadDashboardData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HomeHeader(
                    profile: profile,
                    currentRole: _controller.currentRole,
                    hasUnreadNotifications: _controller.hasUnreadNotifications,
                    onRoleChanged: (role) {
                      _controller.setRole(role);
                      _showNotificationSnack(
                        'Beralih ke ${role == UserRole.learner ? "Mode Learner (Pencari Ilmu)" : "Mode Tutor (Pengajar)"}',
                        icon: role == UserRole.learner
                            ? Icons.school_outlined
                            : Icons.record_voice_over_outlined,
                      );
                    },
                    onNotificationTap: () {
                      _controller.markNotificationsRead();
                      HomeNotificationsSheet.show(context);
                    },
                    onProfileTap: () {
                      if (widget.onSwitchTab != null) {
                        widget.onSwitchTab!(4);
                      } else {
                        _showNotificationSnack(
                          'Buka tab Profil untuk melihat detail akun',
                          icon: Icons.badge_outlined,
                        );
                      }
                    },
                  ),

                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (wallet.availableTokens == 0) ...[
                              EmergencyFaucetBanner(
                                hasOfferedSkill: profile.hasOfferedSkill,
                                onClaimFaucet: () {
                                  if (_controller.claimEmergencyFaucet()) {
                                    _showNotificationSnack(
                                      'Berhasil klaim +1 Token Bantuan',
                                      icon: Icons.verified_rounded,
                                      iconColor: AppColors.tokenGoldDark,
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: 24),
                            ],

                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth >= 760;
                                if (!isWide) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _animateSection(
                                        walletWidget,
                                        0,
                                        reduceMotion,
                                      ),
                                      const SizedBox(height: 24),
                                      _animateSection(
                                        quickActionsWidget,
                                        1,
                                        reduceMotion,
                                      ),
                                      if (attendanceWidget != null) ...[
                                        const SizedBox(height: 24),
                                        _animateSection(
                                          attendanceWidget,
                                          2,
                                          reduceMotion,
                                        ),
                                      ],
                                      const SizedBox(height: 24),
                                      _animateSection(
                                        requestsWidget,
                                        3,
                                        reduceMotion,
                                      ),
                                    ],
                                  );
                                }

                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      flex: 5,
                                      child: Column(
                                        children: [
                                          _animateSection(
                                            walletWidget,
                                            0,
                                            reduceMotion,
                                          ),
                                          const SizedBox(height: 24),
                                          _animateSection(
                                            quickActionsWidget,
                                            1,
                                            reduceMotion,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 24),
                                    Expanded(
                                      flex: 6,
                                      child: Column(
                                        children: [
                                          if (attendanceWidget != null) ...[
                                            _animateSection(
                                              attendanceWidget,
                                              2,
                                              reduceMotion,
                                            ),
                                            const SizedBox(height: 24),
                                          ],
                                          _animateSection(
                                            requestsWidget,
                                            3,
                                            reduceMotion,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openRequestSkillSheet() {
    RequestSkillSheet.show(
      context,
      onSubmit: ({
        required String title,
        required String category,
        required String preferredTime,
      }) {
        _controller.addSkillRequest(
          title: title,
          category: category,
          preferredTime: preferredTime,
        );
        _showNotificationSnack(
          'Permintaan belajar diposting ke papan mahasiswa',
          icon: Icons.check_circle_rounded,
          iconColor: AppColors.dinusGreenDark,
        );
      },
    );
  }
}

class _HomeLoadingSkeleton extends StatelessWidget {
  const _HomeLoadingSkeleton();

  static const _placeholderWallet = WalletSummary(
    availableTokens: 2,
    lockedInEscrow: 1,
    totalTaughtSessions: 4,
    totalLearnedSessions: 3,
  );

  static final _placeholderSession = ActiveSession(
    id: 'skeleton_sess',
    bookingCode: 'SWAP-2026-000',
    skillTitle: 'Clean Architecture & State BLoC',
    category: 'Mobile Programming',
    partnerName: 'Tutor Kampus',
    partnerRole: 'Tutor',
    partnerNim: 'A11.2021.00000',
    scheduledAt: DateTime(2026, 12, 1, 15),
    durationMinutes: 60,
    meetingMode: MeetingMode.offline,
    locationDetails: 'Perpustakaan Gedung H Lantai 2',
    status: SessionStatusType.inProgress,
    otpCode: '0000',
    isReadyForAttendance: true,
  );

  static const _placeholderRequests = [
    SkillRequest(
      id: 's1',
      title: 'Memuat daftar permintaan belajar mahasiswa',
      category: 'Backend & DevOps',
      requesterName: 'Mahasiswa',
      requesterFaculty: 'Ilmu Komputer',
      preferredTime: 'Sabtu, 14:00 WIB',
      tokenBounty: 1,
      offersCount: 1,
      avatarUrl: '',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: AppColors.dinusHeaderGradient,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
              boxShadow: AppColors.headerShadow,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, topPadding + 16, 20, 24),
                  child: const Row(
                    children: [
                      UdinusLogoBadge(size: 44),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'SkillSwap',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textOnNavy,
                                height: 1.15,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Universitas Dian Nuswantoro',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textOnNavySecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Skeletonizer(
            enabled: true,
            effect: AppTheme.skeletonEffect,
            containersColor: AppColors.surface,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 960),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
                  child: Column(
                    children: [
                      const WalletHeroCard(wallet: _placeholderWallet),
                      const SizedBox(height: 24),
                      const QuickActionsGrid(),
                      const SizedBox(height: 24),
                      AttendanceHeroCard(
                        session: _placeholderSession,
                        isLearner: true,
                      ),
                      const SizedBox(height: 24),
                      const SkillRequestsSection(
                        requests: _placeholderRequests,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
