class InvoicePlan {
  final int id;
  final String name;
  final double price;

  InvoicePlan({required this.id, required this.name, required this.price});

  factory InvoicePlan.fromJson(Map<String, dynamic> json) {
    return InvoicePlan(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
    );
  }
}

class InvoiceModel {
  final int id;
  final int user;
  final InvoicePlan plan;
  final double amount;
  final String status;
  final DateTime createdAt;
  final String? invoiceNumber;
  final int words; // Added words field

  InvoiceModel({
    required this.id,
    required this.user,
    required this.plan,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.invoiceNumber,
    required this.words,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    // Handle new JSON format
    return InvoiceModel(
      id:
          json['id'] ??
          (json['plan'] as int?) ??
          0, // Use plan ID or 0 if id missing
      user: json['user'] ?? 0, // Default 0 as not provided in new JSON
      plan: InvoicePlan(
        id: (json['plan'] as int?) ?? 0,
        name: json['plan_name'] ?? 'Unknown Plan',
        price: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      ),
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      status: json['payment_status'] ?? json['status'] ?? 'unknown',
      createdAt:
          DateTime.tryParse(json['date'] ?? json['created_at'] ?? '') ??
          DateTime.now(),
      invoiceNumber: json['invoice_id'] ?? json['invoice_number'],
      words: json['words'] ?? 0,
    );
  }
}
