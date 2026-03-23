import 'package:canbridge_clean/src/data/models/provider_model.dart';
import 'package:canbridge_clean/src/data/models/sub_service_model.dart';

class GigModel {
  final int id;
  final String title;
  final String description;
  final String totalPrice;
  final String createdAt;
  final List<SubServicesModel> subServices;
  final ProviderModel provider;

  GigModel({
    required this.id,
    required this.title,
    required this.description,
    required this.totalPrice,
    required this.createdAt,
    required this.subServices,
    required this.provider,
  });

  // Factory constructor for creating an instance from JSON
  factory GigModel.fromJson(Map<String, dynamic> json) {
    return GigModel(
      id: json['id'] ?? 0,
      title: json['title'] ?? "",
      description: json['description'] ?? "",
      totalPrice: json['total_price'] ?? "",
      createdAt: json['created_at'] ?? "",
      subServices: (json['sub_services'] as List)
          .map((item) => SubServicesModel.fromJson(item))
          .toList(),
      provider: ProviderModel.fromJson(json['provider']),
    );
  }

  // Method to convert instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'total_price': totalPrice,
      'created_at': createdAt,
      'sub_services': subServices.map((item) => item.toJson()).toList(),
      'provider': provider.toJson(),
    };
  }
}
