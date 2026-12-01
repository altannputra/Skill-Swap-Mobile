/// Domain Entity representing the closed token economy wallet state.
class WalletSummary {
  final int availableTokens;
  final int lockedInEscrow;
  final int totalTaughtSessions;
  final int totalLearnedSessions;
  final bool hasClaimedEmergencyFaucet;

  const WalletSummary({
    required this.availableTokens,
    required this.lockedInEscrow,
    required this.totalTaughtSessions,
    required this.totalLearnedSessions,
    this.hasClaimedEmergencyFaucet = false,
  });

  int get totalTokens => availableTokens + lockedInEscrow;

  bool get canClaimFaucet =>
      availableTokens == 0 && !hasClaimedEmergencyFaucet;

  WalletSummary copyWith({
    int? availableTokens,
    int? lockedInEscrow,
    int? totalTaughtSessions,
    int? totalLearnedSessions,
    bool? hasClaimedEmergencyFaucet,
  }) {
    return WalletSummary(
      availableTokens: availableTokens ?? this.availableTokens,
      lockedInEscrow: lockedInEscrow ?? this.lockedInEscrow,
      totalTaughtSessions: totalTaughtSessions ?? this.totalTaughtSessions,
      totalLearnedSessions: totalLearnedSessions ?? this.totalLearnedSessions,
      hasClaimedEmergencyFaucet:
          hasClaimedEmergencyFaucet ?? this.hasClaimedEmergencyFaucet,
    );
  }
}
