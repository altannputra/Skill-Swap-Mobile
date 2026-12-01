import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../explore/presentation/pages/explore_page.dart';
import '../../../sessions/presentation/pages/session_attendance_page.dart';
import '../../../wallet/presentation/pages/wallet_ledger_page.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/home_repository.dart';
import '../../data/repositories/mock_home_repository_impl.dart';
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
/// adapts between mobile 1-column and tablet/web 2-column layouts,
/// and provides interactive Modals for Notifications, Skill Requests, and Schedule.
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
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: AppColors.surface,
          behavior: SnackBarBehavior.floating,
          elevation: 6,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: const BorderSide(color: AppColors.border),
          ),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          if (_controller.status == HomeStatus.loading &&
              _controller.userProfile == null) {
            return const Center(
              child: CircularProgressIndicator(
                color: AppColors.primary,
                strokeWidth: 2.5,
              ),
            );
          }

          if (_controller.status == HomeStatus.error) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      color: AppColors.danger,
                      size: 44,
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
                'Demo: Saldo 0 disimulasikan. Banner Token Bantuan aktif.',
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
            onRequestSkillTap: () => _openRequestSkillSheet(),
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
                        'OTP Valid. Sesi selesai & 1 Token cair ke Tutor.',
                        icon: Icons.check_circle_rounded,
                        iconColor: AppColors.dinusGreen,
                      );
                    } else {
                      _showNotificationSnack(
                        'Kode OTP salah atau tidak cocok.',
                        icon: Icons.error_outline_rounded,
                        iconColor: AppColors.danger,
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
                    ? 'Tawaran bimbingan untuk ${req.requesterName} dibatalkan.'
                    : 'Tawaran bimbingan terkirim ke ${req.requesterName}.',
                icon: already
                    ? Icons.undo_rounded
                    : Icons.handshake_outlined,
                iconColor:
                    already ? AppColors.textSecondary : AppColors.dinusGreen,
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
                            ? Icons.school_rounded
                            : Icons.record_voice_over_rounded,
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
                          'Buka tab Profil untuk melihat detail akun.',
                          icon: Icons.badge_outlined,
                        );
                      }
                    },
                  ),

                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 960),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 32),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (wallet.availableTokens == 0) ...[
                              EmergencyFaucetBanner(
                                hasOfferedSkill: profile.hasOfferedSkill,
                                onClaimFaucet: () {
                                  if (_controller.claimEmergencyFaucet()) {
                                    _showNotificationSnack(
                                      'Berhasil klaim +1 Token Bantuan.',
                                      icon: Icons.verified_rounded,
                                      iconColor: AppColors.tokenGoldDark,
                                    );
                                  }
                                },
                              ),
                              const SizedBox(height: 18),
                            ],

                            LayoutBuilder(
                              builder: (context, constraints) {
                                final isWide = constraints.maxWidth >= 760;
                                if (!isWide) {
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      walletWidget,
                                      const SizedBox(height: 24),
                                      if (attendanceWidget != null) ...[
                                        attendanceWidget,
                                        const SizedBox(height: 24),
                                      ],
                                      quickActionsWidget,
                                      const SizedBox(height: 26),
                                      requestsWidget,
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
                                          walletWidget,
                                          const SizedBox(height: 22),
                                          quickActionsWidget,
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 22),
                                    Expanded(
                                      flex: 6,
                                      child: Column(
                                        children: [
                                          if (attendanceWidget != null) ...[
                                            attendanceWidget,
                                            const SizedBox(height: 22),
                                          ],
                                          requestsWidget,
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
          'Permintaan belajar diposting ke papan mahasiswa.',
          icon: Icons.check_circle_rounded,
          iconColor: AppColors.dinusGreen,
        );
      },
    );
  }
}
