enum WalletTransactionType {
  credit,
  debit,
}

class WalletTransaction {
  final String id;
  final String userId;
  final int amount;
  final WalletTransactionType type;
  final String description;
  final DateTime createdAt;

  const WalletTransaction({
    required this.id,
    required this.userId,
    required this.amount,
    required this.type,
    required this.description,
    required this.createdAt,
  });

  factory WalletTransaction.fromJson(Map<String, dynamic> json) {
    return WalletTransaction(
      id: json['id'] as String,
      userId: json['userId'] as String,
      amount: json['amount'] as int,
      type: WalletTransactionType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'] as String,
      ),
      description: json['description'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'type': type.toString().split('.').last,
      'description': description,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

class Wallet {
  final String userId;
  final int balanceTokens;
  final List<WalletTransaction> transactions;

  const Wallet({
    required this.userId,
    required this.balanceTokens,
    required this.transactions,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      userId: json['userId'] as String,
      balanceTokens: json['balanceTokens'] as int,
      transactions: (json['transactions'] as List<dynamic>?)
              ?.map((e) => WalletTransaction.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'balanceTokens': balanceTokens,
      'transactions': transactions.map((t) => t.toJson()).toList(),
    };
  }
}
