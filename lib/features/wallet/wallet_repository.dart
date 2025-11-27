import 'wallet_model.dart';

class WalletRepository {
  const WalletRepository();

  Wallet getMockWallet(String userId) {
    final now = DateTime.now();

    return Wallet(
      userId: userId,
      balanceTokens: 120,
      transactions: [
        WalletTransaction(
          id: '1',
          userId: userId,
          amount: 50,
          type: WalletTransactionType.credit,
          description: 'Welcome bonus',
          createdAt: now.subtract(const Duration(days: 7)),
        ),
        WalletTransaction(
          id: '2',
          userId: userId,
          amount: 30,
          type: WalletTransactionType.credit,
          description: 'Referral reward',
          createdAt: now.subtract(const Duration(days: 5)),
        ),
        WalletTransaction(
          id: '3',
          userId: userId,
          amount: 10,
          type: WalletTransactionType.debit,
          description: 'Promoted classified ad',
          createdAt: now.subtract(const Duration(days: 4)),
        ),
        WalletTransaction(
          id: '4',
          userId: userId,
          amount: 20,
          type: WalletTransactionType.credit,
          description: 'Community contribution reward',
          createdAt: now.subtract(const Duration(days: 3)),
        ),
        WalletTransaction(
          id: '5',
          userId: userId,
          amount: 15,
          type: WalletTransactionType.debit,
          description: 'Premium company listing',
          createdAt: now.subtract(const Duration(days: 2)),
        ),
        WalletTransaction(
          id: '6',
          userId: userId,
          amount: 25,
          type: WalletTransactionType.credit,
          description: 'Event participation reward',
          createdAt: now.subtract(const Duration(days: 1)),
        ),
        WalletTransaction(
          id: '7',
          userId: userId,
          amount: 5,
          type: WalletTransactionType.debit,
          description: 'Featured post',
          createdAt: now.subtract(const Duration(hours: 12)),
        ),
        WalletTransaction(
          id: '8',
          userId: userId,
          amount: 10,
          type: WalletTransactionType.credit,
          description: 'Daily login bonus',
          createdAt: now.subtract(const Duration(hours: 2)),
        ),
      ],
    );
  }
}
