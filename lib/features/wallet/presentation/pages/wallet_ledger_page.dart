import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/udinus_logo_badge.dart';
import '../../data/repositories/mock_wallet_repository_impl.dart';
import '../../domain/entities/token_transaction.dart';
import '../../domain/usecases/claim_emergency_faucet_usecase.dart';
import '../../domain/usecases/get_transactions_usecase.dart';
import '../../domain/usecases/get_wallet_summary_usecase.dart';
import '../cubit/wallet_cubit.dart';
import '../cubit/wallet_state.dart';
import '../widgets/closed_economy_banner.dart';
import '../widgets/emergency_faucet_card.dart';
import '../widgets/transaction_item_card.dart';
import '../widgets/wallet_balance_hero.dart';

class WalletLedgerPage extends StatelessWidget {
  const WalletLedgerPage({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = MockWalletRepositoryImpl();

    return BlocProvider(
      create: (_) => WalletCubit(
        getWalletSummary: GetWalletSummaryUseCase(repo),
        getTransactions: GetTransactionsUseCase(repo),
        claimEmergencyFaucet: ClaimEmergencyFaucetUseCase(repo),
      )..loadWallet(),
      child: const _WalletLedgerView(),
    );
  }
}

class _WalletLedgerView extends StatefulWidget {
  const _WalletLedgerView();

  @override
  State<_WalletLedgerView> createState() => _WalletLedgerViewState();
}

class _WalletLedgerViewState extends State<_WalletLedgerView> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<TokenTransaction> _filterBySearch(
    List<TokenTransaction> transactions,
    String query,
  ) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return transactions;
    return transactions.where((tx) {
      return tx.title.toLowerCase().contains(q) ||
          tx.description.toLowerCase().contains(q) ||
          tx.transactionCode.toLowerCase().contains(q) ||
          (tx.counterpartyName?.toLowerCase().contains(q) ?? false) ||
          (tx.bookingCode?.toLowerCase().contains(q) ?? false);
    }).toList();
  }

  void _showFeedbackSnack(
    BuildContext context, {
    required String message,
    required bool isError,
  }) {
    final color = isError ? AppColors.danger : AppColors.dinusGreen;
    final icon =
        isError ? Icons.error_outline_rounded : Icons.check_circle_rounded;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(icon, color: color, size: 20),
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
    final topPadding = MediaQuery.of(context).padding.top;

    return BlocConsumer<WalletCubit, WalletState>(
      listenWhen: (prev, curr) {
        if (curr is WalletLoaded) {
          final prevLoaded = prev is WalletLoaded ? prev : null;
          final hasNewError = curr.errorMessage != null &&
              curr.errorMessage != prevLoaded?.errorMessage;
          final hasNewSuccess = curr.successMessage != null &&
              curr.successMessage != prevLoaded?.successMessage;
          return hasNewError || hasNewSuccess;
        }
        return false;
      },
      listener: (context, state) {
        if (state is WalletLoaded) {
          if (state.errorMessage != null) {
            _showFeedbackSnack(
              context,
              message: state.errorMessage!,
              isError: true,
            );
          } else if (state.successMessage != null) {
            _showFeedbackSnack(
              context,
              message: state.successMessage!,
              isError: false,
            );
          }
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              // 1. Dinus Navy Header (aligned with Home, Presensi, Eksplor)
              Container(
                width: double.infinity,
                decoration: const BoxDecoration(
                  gradient: AppColors.dinusHeaderGradient,
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                  boxShadow: AppColors.headerShadow,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        20,
                        topPadding + 14,
                        20,
                        22,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const UdinusLogoBadge(size: 46),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Dompet Token',
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textOnNavy,
                                        letterSpacing: -0.5,
                                        height: 1.1,
                                      ),
                                    ),
                                    SizedBox(height: 3),
                                    Text(
                                      'Universitas Dian Nuswantoro',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textOnNavySecondary,
                                        letterSpacing: 0.15,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.schedule_rounded,
                                      size: 13,
                                      color: AppColors.tokenGold,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      '1 Token = 1 Jam',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            'Pantau token siap pakai, token yang sedang ditahan, dan riwayat aktivitasmu.',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textOnNavySecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              // 2. Scrollable Content
              Expanded(
                child: state is WalletLoading || state is WalletInitial
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2.5,
                        ),
                      )
                    : state is WalletError
                        ? _WalletErrorView(
                            message: state.message,
                            onRetry: () =>
                                context.read<WalletCubit>().loadWallet(),
                          )
                        : state is WalletLoaded
                            ? RefreshIndicator(
                                onRefresh: () =>
                                    context.read<WalletCubit>().loadWallet(),
                                color: AppColors.primary,
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    final isWide = constraints.maxWidth >= 760;
                                    final searchQuery = _searchController.text;
                                    final visibleTransactions =
                                        _filterBySearch(
                                      state.filteredTransactions,
                                      searchQuery,
                                    );

                                    final leftSummaryColumn = Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        WalletBalanceHero(
                                          summary: state.summary,
                                        ),
                                        const SizedBox(height: 14),
                                        _TokenFlowSummaryStrip(
                                          transactions: state.transactions,
                                        ),
                                        const SizedBox(height: 14),
                                        const ClosedEconomyBanner(),
                                        const SizedBox(height: 14),
                                        EmergencyFaucetCard(
                                          summary: state.summary,
                                          isClaiming: state.isClaimingFaucet,
                                          onClaim: () => context
                                              .read<WalletCubit>()
                                              .claimFaucet(),
                                        ),
                                      ],
                                    );

                                    final rightHistoryColumn =
                                        _TransactionHistorySection(
                                      state: state,
                                      visibleTransactions: visibleTransactions,
                                      searchController: _searchController,
                                      onSearchChanged: (_) => setState(() {}),
                                      onClearSearch: () {
                                        _searchController.clear();
                                        setState(() {});
                                      },
                                    );

                                    return Center(
                                      child: ConstrainedBox(
                                        constraints:
                                            const BoxConstraints(maxWidth: 960),
                                        child: ListView(
                                          physics:
                                              const AlwaysScrollableScrollPhysics(),
                                          padding: const EdgeInsets.fromLTRB(
                                            20,
                                            16,
                                            20,
                                            32,
                                          ),
                                          children: [
                                            if (isWide)
                                              Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Expanded(
                                                    flex: 5,
                                                    child: leftSummaryColumn,
                                                  ),
                                                  const SizedBox(width: 20),
                                                  Expanded(
                                                    flex: 7,
                                                    child: rightHistoryColumn,
                                                  ),
                                                ],
                                              )
                                            else ...[
                                              leftSummaryColumn,
                                              const SizedBox(height: 22),
                                              rightHistoryColumn,
                                            ],
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                            : const SizedBox.shrink(),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _TokenFlowSummaryStrip extends StatelessWidget {
  final List<TokenTransaction> transactions;

  const _TokenFlowSummaryStrip({required this.transactions});

  @override
  Widget build(BuildContext context) {
    final totalIn = transactions
        .where((t) => t.isCredit)
        .fold<int>(0, (sum, t) => sum + t.amount);
    final totalOut = transactions
        .where((t) => t.isDebit)
        .fold<int>(0, (sum, t) => sum + t.amount.abs());

    return Row(
      children: [
        Expanded(
          child: _MiniFlowStat(
            icon: Icons.south_west_rounded,
            color: AppColors.dinusGreen,
            label: 'Total Masuk',
            value: '+$totalIn Token',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniFlowStat(
            icon: Icons.north_east_rounded,
            color: AppColors.escrowPurple,
            label: 'Total Keluar',
            value: '-$totalOut Token',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _MiniFlowStat(
            icon: Icons.receipt_long_rounded,
            color: AppColors.primary,
            label: 'Aktivitas',
            value: '${transactions.length} Catatan',
          ),
        ),
      ],
    );
  }
}

class _MiniFlowStat extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;
  final String value;

  const _MiniFlowStat({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: AppColors.clayShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              fontFeatures: [FontFeature.tabularFigures()],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _TransactionHistorySection extends StatelessWidget {
  final WalletLoaded state;
  final List<TokenTransaction> visibleTransactions;
  final TextEditingController searchController;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;

  const _TransactionHistorySection({
    required this.state,
    required this.visibleTransactions,
    required this.searchController,
    required this.onSearchChanged,
    required this.onClearSearch,
  });

  @override
  Widget build(BuildContext context) {
    final allCount = state.transactions.length;
    final inCount = state.transactions.where((t) => t.isCredit).length;
    final outCount = state.transactions.where((t) => t.isDebit).length;
    final heldCount = state.transactions
        .where(
          (t) =>
              t.type == TransactionType.escrowHold ||
              t.type == TransactionType.escrowRelease ||
              t.type == TransactionType.escrowRefund,
        )
        .length;

    final hasActiveSearchOrFilter = searchController.text.trim().isNotEmpty ||
        state.activeFilter != LedgerFilter.all;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Riwayat Token',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.2,
              ),
            ),
            Text(
              '${visibleTransactions.length} aktivitas',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
                fontFeatures: [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Search Box
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
            boxShadow: AppColors.clayShadow,
          ),
          child: TextField(
            controller: searchController,
            onChanged: onSearchChanged,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Cari topik sesi, nama teman, atau kode...',
              hintStyle: const TextStyle(
                fontSize: 13,
                color: AppColors.textTertiary,
              ),
              prefixIcon: const Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.textSecondary,
              ),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: onClearSearch,
                      tooltip: 'Hapus pencarian',
                      icon: const Icon(
                        Icons.close_rounded,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                    )
                  : null,
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 13,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),

        // Filter Chips (>= 44dp touch targets)
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _FilterPill(
                label: 'Semua ($allCount)',
                isSelected: state.activeFilter == LedgerFilter.all,
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.read<WalletCubit>().setFilter(LedgerFilter.all);
                },
              ),
              const SizedBox(width: 8),
              _FilterPill(
                label: 'Token Masuk ($inCount)',
                isSelected: state.activeFilter == LedgerFilter.credits,
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.read<WalletCubit>().setFilter(LedgerFilter.credits);
                },
              ),
              const SizedBox(width: 8),
              _FilterPill(
                label: 'Token Keluar ($outCount)',
                isSelected: state.activeFilter == LedgerFilter.debits,
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.read<WalletCubit>().setFilter(LedgerFilter.debits);
                },
              ),
              const SizedBox(width: 8),
              _FilterPill(
                label: 'Token Ditahan ($heldCount)',
                isSelected: state.activeFilter == LedgerFilter.escrow,
                onTap: () {
                  HapticFeedback.selectionClick();
                  context.read<WalletCubit>().setFilter(LedgerFilter.escrow);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        if (visibleTransactions.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.border),
              boxShadow: AppColors.clayShadow,
            ),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    size: 26,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Belum ada riwayat yang sesuai',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Coba pilih kategori lain atau hapus kata kunci pencarianmu.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (hasActiveSearchOrFilter) ...[
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () {
                      onClearSearch();
                      context.read<WalletCubit>().setFilter(LedgerFilter.all);
                    },
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    label: const Text('Tampilkan Semua'),
                  ),
                ],
              ],
            ),
          )
        else
          ...visibleTransactions.map(
            (tx) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TransactionItemCard(transaction: tx),
            ),
          ),
      ],
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isSelected ? AppColors.primary : AppColors.surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.border,
            ),
            boxShadow: isSelected
                ? const [
                    BoxShadow(
                      color: Color(0x222563EB),
                      offset: Offset(0, 2),
                      blurRadius: 6,
                    ),
                  ]
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _WalletErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _WalletErrorView({
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.border),
              boxShadow: AppColors.clayShadow,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.danger.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.error_outline_rounded,
                    color: AppColors.danger,
                    size: 28,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Gagal Memuat Dompet',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Coba Lagi'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
