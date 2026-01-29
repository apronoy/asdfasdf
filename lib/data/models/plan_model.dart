class PlanModel {
  final int id;
  final String name;
  final String planCode;
  final String description;
  final int wordsOrCredits;
  final double amount;
  final String createdAt;
  final String updatedAt;

  PlanModel({
    required this.id,
    required this.name,
    required this.planCode,
    required this.description,
    required this.wordsOrCredits,
    required this.amount,
    required this.createdAt,
    required this.updatedAt,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      planCode: json['plan_code'] ?? '',
      description:
          json['discription'] ?? '', // Note: API has typo "discription"
      wordsOrCredits: json['words_or_credits'] ?? 0,
      amount: (json['amount'] ?? 0).toDouble(),
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'plan_code': planCode,
      'discription': description,
      'words_or_credits': wordsOrCredits,
      'amount': amount,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }
}
