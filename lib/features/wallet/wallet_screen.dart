import 'package:flutter/material.dart';
import 'wallet_model.dart';
import 'wallet_repository.dart';
import '../auth/auth_state.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = const WalletRepository();
    final user = AuthState.instance.currentUser;
    final userId = user?.id ?? 'mock_user';
    final wallet = repository.getMockWallet(userId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Wallet'),
      ),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(AppSpacing.large),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            elevation: 0,
            color: AppColors.appBackgroundLight,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              child: Column(
                children: [
                  Text(
                    'Available balance',
                    style: AppTextStyles.bodyMuted(context),
                  ),
                  const SizedBox(height: AppSpacing.small),
                  Text(
                    '${wallet.balanceTokens} tokens',
                    style: AppTextStyles.title(context).copyWith(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Add tokens – coming soon'),
                              ),
                            );
                          },
                          child: const Text('Add tokens'),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.medium),
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Spend tokens – coming soon'),
                              ),
                            );
                          },
                          child: const Text('Spend tokens'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
              itemCount: wallet.transactions.length,
              itemBuilder: (context, index) {
                final transaction = wallet.transactions[index];
                final isCredit = transaction.type == WalletTransactionType.credit;
                final amountText = isCredit
                    ? '+${transaction.amount}'
                    : '-${transaction.amount}';

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.large,
                    vertical: AppSpacing.medium,
                  ),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: AppColors.borderSubtle,
                        width: 0.5,
                      ),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              transaction.description,
                              style: AppTextStyles.body(context),
                            ),
                            const SizedBox(height: AppSpacing.small / 2),
                            Text(
                              _formatTime(transaction.createdAt),
                              style: AppTextStyles.bodyMuted(context),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        amountText,
                        style: AppTextStyles.body(context).copyWith(
                          color: isCredit ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) {
      return '${diff.inMinutes}m ago';
    } else if (diff.inHours < 24) {
      return '${diff.inHours}h ago';
    } else {
      return '${diff.inDays}d ago';
    }
  }
}
