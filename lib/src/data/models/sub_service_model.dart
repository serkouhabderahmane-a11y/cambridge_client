import 'milestone_model.dart';

class SubServicesModel {
  final int id;
  final String title;
  final String description;
  final String price;
  final String createdAt;
  final List<MilestoneModel> milestones;

  SubServicesModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.createdAt,
    required this.milestones,
  });

  factory SubServicesModel.fromJson(Map<String, dynamic> json) {
    return SubServicesModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? "",
      description: json['description'] ?? "",
      price: json['price'] ?? "",
      createdAt: json['created_at'] ?? "",
      milestones: (json['milestones'] as List)
          .map((item) => MilestoneModel.fromJson(item))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'price': price,
      'created_at': createdAt,
      'milestones': milestones.map((item) => item.toJson()).toList(),
    };
  }
}
