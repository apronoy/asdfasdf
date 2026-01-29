class TransactionModel {
  final int count;
  final String? next;
  final String? previous;
  final List<TransactionItem> results;

  TransactionModel({
    required this.count,
    this.next,
    this.previous,
    required this.results,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      count: json['count'],
      next: json['next'],
      previous: json['previous'],
      results: (json['results'] as List)
          .map((e) => TransactionItem.fromJson(e))
          .toList(),
    );
  }
}

class TransactionItem {
  final int id;
  final double amount;
  final String transactionType;
  final String description;
  final DateTime createdAt;

  TransactionItem({
    required this.id,
    required this.amount,
    required this.transactionType,
    required this.description,
    required this.createdAt,
  });

  factory TransactionItem.fromJson(Map<String, dynamic> json) {
    return TransactionItem(
      id: json['id'],
      amount: double.tryParse(json['amount'].toString()) ?? 0.0,
      transactionType: json['transaction_type'] ?? 'unknown',
      description: json['description'] ?? 'No description',
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
