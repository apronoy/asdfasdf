class ImageModel {
  final int id;
  final String name;
  final String modelId;

  // REQUIRED
  final String image;
  final DateTime createdAt;

  // OPTIONAL
  final String? description;
  final String? provider;
  final String? baseCost;
  final String? modelType;

  ImageModel({
    required this.id,
    required this.name,
    required this.modelId,
    required this.image,
    required this.createdAt,
    this.description,
    this.provider,
    this.baseCost,
    this.modelType,
  });

  factory ImageModel.fromJson(Map<String, dynamic> json) {
    return ImageModel(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: json['name'] ?? 'Unknown',
      modelId: json['model_id'] ?? '',
      image: json['image'] ?? '',
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ??
          DateTime.now(),
      description: json['description'],
      provider: json['provider'],
      baseCost: json['base_cost'],
      modelType: json['model_type'],
    );
  }
}
