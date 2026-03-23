import 'package:canbridge_clean/src/data/models/add_service_response_model.dart';

class OrderDetailResponseModel {
  final int id;
  final String title;
  final String description;
  final String startDate;
  final String endDate;
  final String status;
  final String totalPrice;
  final List<TermsAndCondition> termsAndConditions;
  final Provider provider;
  final List<OrderDetailSubServices>? subServices;
  final dynamic proof; // Since it's null in the provided response, it's dynamic

  OrderDetailResponseModel({
    required this.id,
    required this.title,
    required this.description,
    required this.startDate,
    required this.endDate,
    required this.status,
    required this.totalPrice,
    required this.termsAndConditions,
    required this.provider,
    required this.subServices,
    this.proof,
  });

  static OrderDetailResponseModel empty() {
    return OrderDetailResponseModel(
      id: 0,
      title: '',
      description: 'description',
      startDate: '',
      endDate: '',
      status: '',
      totalPrice: '',
      termsAndConditions: [],
      provider: Provider.empty(),
      subServices: [],
    );
  }

  factory OrderDetailResponseModel.fromJson(Map<String, dynamic> json) {
    return OrderDetailResponseModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      startDate: json['start_date'],
      endDate: json['end_date'],
      status: json['status'],
      totalPrice: json['total_price'],
      termsAndConditions: (json['terms_and_conditions'] as List)
          .map((i) => TermsAndCondition.fromJson(i))
          .toList(),
      provider: Provider.fromJson(json['provider']),
      subServices: (json['sub_services'] as List)
          .map((i) => OrderDetailSubServices.fromJson(i))
          .toList(),
      proof: json['proof'],
    );
  }
}

class TermsAndCondition {
  final int id;
  final String description;
  final int isAccepted;
  final String createdAt;

  TermsAndCondition({
    required this.id,
    required this.description,
    required this.isAccepted,
    required this.createdAt,
  });

  factory TermsAndCondition.fromJson(Map<String, dynamic> json) {
    return TermsAndCondition(
      id: json['id'],
      description: json['description'],
      isAccepted: json['is_accepted'],
      createdAt: json['created_at'],
    );
  }
}

class Provider {
  final int id;
  final String fullName;
  final dynamic profilePicture; // Since it's null in the provided response
  final dynamic publicPhoneNumber; // Since it's null in the provided response

  Provider({
    required this.id,
    required this.fullName,
    this.profilePicture,
    this.publicPhoneNumber,
  });

  static Provider empty() {
    return Provider(
      id: 0,
      fullName: '',
    );
  }

  factory Provider.fromJson(Map<String, dynamic> json) {
    return Provider(
      id: json['id'],
      fullName: json['full_name'],
      profilePicture: json['profile_picture'],
      publicPhoneNumber: json['public_phone_number'],
    );
  }
}

class OrderDetailSubServices {
  final int? id;
  final int? subService;
  final String? title;
  final String? description;
  final String? status;
  final String? price;
  final Category? category;
  dynamic pickupAddress;
  dynamic pickupLatitude;
  dynamic pickupLongitude;
  dynamic dropoffAddress;
  dynamic dropoffLatitude;
  dynamic dropoffLongitude;
  dynamic pickupdate;
  dynamic pickuptime;

  final List<Milestone> milestones;

  OrderDetailSubServices({
    required this.id,
    required this.subService,
    required this.title,
    required this.description,
    required this.status,
    required this.price,
    required this.category,
    this.pickupAddress,
    this.pickupLatitude,
    this.pickupLongitude,
    this.dropoffAddress,
    this.dropoffLatitude,
    this.dropoffLongitude,
    this.pickupdate,
    this.pickuptime,
    required this.milestones,
  });

  factory OrderDetailSubServices.fromJson(Map<String, dynamic> json) {
    return OrderDetailSubServices(
      id: json['id'] ?? 0,
      subService: json['sub_service'] ?? 0,
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      status: json['status'] ?? '',
      price: json['price'] ?? '',
      category: Category.fromJson(json['category']),
      pickupAddress: json['pickup_address'],
      pickupLatitude: json['pickup_latitude'],
      pickupLongitude: json['pickup_longitude'],
      dropoffAddress: json['dropoff_address'],
      dropoffLatitude: json['dropoff_latitude'],
      dropoffLongitude: json['dropoff_longitude'],
      milestones: (json['milestones'] as List)
          .map((i) => Milestone.fromJson(i))
          .toList(),
      pickupdate: json['start_date'],
      pickuptime: json['start_time'],
    );
  }
}

class Milestone {
  final int id;
  final String title;
  final String description;
  final dynamic startDate;
  final dynamic startTime;
  final dynamic duration;
  final String status;
  final String createdAt;
  final Proof? proof;

  Milestone({
    required this.id,
    required this.title,
    required this.description,
    this.startDate,
    this.startTime,
    this.duration,
    required this.status,
    required this.createdAt,
    this.proof,
  });

  factory Milestone.fromJson(Map<String, dynamic> json) {
    return Milestone(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      startDate: json['start_date'],
      startTime: json['start_time'],
      duration: json['duration'],
      status: json['status'],
      createdAt: json['created_at'],
      proof: json['proof'] != null ? Proof.fromJson(json['proof']) : null,
    );
  }
}

class Proof {
  final String text;
  final String? locationName;
  final Coordinates? coordinates;
  final String createdAt;
  final String? proofFile;

  Proof({
    required this.text,
    this.locationName,
    this.coordinates,
    required this.createdAt,
    this.proofFile,
  });

  factory Proof.fromJson(Map<String, dynamic> json) {
    return Proof(
      text: json['text'],
      locationName: json['location_name'],
      coordinates: json['coordinates'] != null
          ? Coordinates.fromJson(json['coordinates'])
          : null,
      createdAt: json['created_at'],
      proofFile: json['proof_file'],
    );
  }
}

class Coordinates {
  final String latitude;
  final String longitude;

  Coordinates({
    required this.latitude,
    required this.longitude,
  });

  factory Coordinates.fromJson(Map<String, dynamic> json) {
    return Coordinates(
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }
}
