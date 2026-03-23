import 'dart:math';

import 'package:canbridge_clean/src/data/models/add_service_response_model.dart';

class ServiceDetailsResponseModel {
  ServicesData? data;

  ServiceDetailsResponseModel({
    this.data,
  });

  ServiceDetailsResponseModel.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? ServicesData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class ServicesData {
  int? id;
  String? title;
  String? description;
  String? totalPrice;
  String? address;
  List<SubServices>? subServices;
  ServiceProvider? provider;

  ServicesData({
    this.id,
    this.title,
    this.description,
    this.totalPrice,
    this.address,
    this.subServices,
    this.provider,
  });

  ServicesData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    totalPrice = json['total_price'];
    address = json['address'];
    if (json['services'] != null) {
      subServices = <SubServices>[];
      json['services'].forEach((v) {
        subServices!.add(SubServices.fromJson(v));
      });
    }
    
   final providerCoords = json['provider_coordinates'];

if (json['provider'] != null) {
  provider = ServiceProvider.fromJson(json['provider']);

  if (providerCoords != null) {
    provider!.latitude = _toDouble(providerCoords['latitude']);
    provider!.longitude = _toDouble(providerCoords['longitude']);
  }
}

final providerLat =
    _toDouble(providerCoords?['latitude']) ?? provider?.latitude;

final providerLng =
    _toDouble(providerCoords?['longitude']) ?? provider?.longitude;

    if (subServices != null) {
      for (var subService in subServices!) {
        subService.providerLatitude = providerLat;
        subService.providerLongitude = providerLng;
      }
    }

    totalPrice = getPriceText();
  }
double? _toDouble(dynamic value) {
  if (value == null) return null;
  if (value is num) return value.toDouble();
  return double.tryParse(value.toString());
}
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['total_price'] = totalPrice;
    data['address'] = address;
    if (subServices != null) {
      data['services'] = subServices!.map((v) => v.toJson()).toList();
    }
    if (provider != null) {
      data['provider'] = provider!.toJson();
    }
    return data;
  }

  String calculateTotalPrice() {
    if (subServices == null || subServices!.isEmpty) return "0";
    double total = 0;
    for (var sub in subServices!) {
      total += sub.price ?? 0;
    }
    return total.toStringAsFixed(2);
  }

  double? parseDouble(String? value) {
    if (value == null || value.isEmpty) return null;
    return double.tryParse(value);
  }

  String getPriceText({double? destLat, double? destLng}) {
    if (subServices == null || subServices!.isEmpty) {
      return "Total: 0 C\$";
    }

    double total = 0, perKmTotal = 0;
    int perKmCount = 0;

    for (var s in subServices!) {
      final price = s.price ?? 0.0;
      final perKm = parseDouble(s.pricePerKm) ?? 0.0;
      final cat = s.category?.name?.toLowerCase() ?? "";

      total += price;

      bool condition =
          ((cat == "airport pickup" && price == 0) || cat == "ride");

      if (condition) {
        perKmTotal += perKm;
        perKmCount++;
      }
    }

    final avg = perKmCount == 0 ? 0 : perKmTotal / perKmCount;

    String text = "${total.toStringAsFixed(2)} C\$ ";

    if (avg > 0) {
      text += "\n + Avg/KM: ${avg.toStringAsFixed(2)} C\$";
    }

    return text;
  }
}

class SubServices {
  int? id;
  String? title;
  String? description;
  double? price;
  int? serviceCount;
  String? type;
  Categorys? category;
  String? createdAt;
  String? status;

  List<String>? carRegistration;
  List<String>? carPictures;
  int? passengersCount;
  String? pricePerKm;

  String? startDate;
  String? endDate;
  String? startTime;

  ServiceLocation? pickup;
  ServiceLocation? dropoff;

  int? guestsCount;
  String? servicePricePerNight;
  List<String>? roomPictures;

  Map<String, PaperServiceItem>? services;
  bool? rideServiceIncluded;
  String? rideServiceHourlyRate;

  double? providerLatitude;
  double? providerLongitude;

  SubServices({
    this.id,
    this.title,
    this.description,
    this.price,
    this.serviceCount,
    this.type,
    this.category,
    this.createdAt,
    this.status,
    this.carRegistration,
    this.carPictures,
    this.passengersCount,
    this.pricePerKm,
    this.startDate,
    this.endDate,
    this.startTime,
    this.pickup,
    this.dropoff,
    this.guestsCount,
    this.servicePricePerNight,
    this.roomPictures,
    this.services,
    this.rideServiceIncluded,
    this.rideServiceHourlyRate,
    this.providerLatitude,
    this.providerLongitude,
  });

  SubServices.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    price = double.parse(
      (double.tryParse(json['price'].toString()) ?? 0.0).toStringAsFixed(2),
    );
    serviceCount = json['service_count'];
    type = json['type'];
    category =
        json['category'] != null ? Categorys.fromJson(json['category']) : null;
    createdAt = json['created_at'];
    status = json['status'];

    carRegistration = json['car_registration'] != null
        ? List<String>.from(json['car_registration'])
        : null;
    carPictures = json['car_pictures'] != null
        ? List<String>.from(json['car_pictures'])
        : null;
    passengersCount = json['passengers_count'];
    pricePerKm = json['price_per_km'] ?? "0";

    startDate = json['start_date']?['date'] ?? json['start_date'];
    endDate = json['end_date']?['date'] ?? json['end_date'];
    startTime = json['start_time'];

    pickup = json['pickup'] != null ? ServiceLocation.fromJson(json['pickup']) : null;
    dropoff = json['dropoff'] != null ? ServiceLocation.fromJson(json['dropoff']) : null;

    guestsCount = json['guests_count'];
    servicePricePerNight = json['service_price_per_night']?.toString();
    roomPictures = json['room_pictures'] != null
        ? List<String>.from(json['room_pictures'])
        : null;

    if (json['services'] != null) {
      services = {};
      (json['services'] as Map<String, dynamic>).forEach((key, value) {
        services![key] = PaperServiceItem.fromJson(value);
      });
    }

    rideServiceIncluded = json['ride_service_included'];
    rideServiceHourlyRate = json['ride_service_hourly_rate']?.toString();

    providerLatitude = double.tryParse(json['provider_latitude']?.toString() ?? '') ?? 
                      double.tryParse(json['provider_coordinates']?['latitude']?.toString() ?? '');
    providerLongitude = double.tryParse(json['provider_longitude']?.toString() ?? '') ?? 
                       double.tryParse(json['provider_coordinates']?['longitude']?.toString() ?? '');

    if (category?.name?.toLowerCase().contains("rental") ?? false) {
      print("====== RENTAL SERVICE DEBUG ======");
      print("ID: $id");
      print("Title: $title");
      print("Price: $price");
      print("Provider Lat: $providerLatitude");
      print("Provider Lng: $providerLongitude");
      print("==================================");
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['price'] = price;
    data['service_count'] = serviceCount;
    data['type'] = type;
    if (category != null) data['category'] = category!.toJson();
    data['created_at'] = createdAt;
    data['status'] = status;

    if (carRegistration != null) data['car_registration'] = carRegistration;
    if (carPictures != null) data['car_pictures'] = carPictures;
    data['passengers_count'] = passengersCount;
    data['price_per_km'] = pricePerKm;

    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['start_time'] = startTime;

    if (pickup != null) data['pickup'] = pickup!.toJson();
    if (dropoff != null) data['dropoff'] = dropoff!.toJson();

    data['guests_count'] = guestsCount;
    data['service_price_per_night'] = servicePricePerNight;
    if (roomPictures != null) data['room_pictures'] = roomPictures;

    if (services != null) {
      data['services'] =
          services!.map((key, value) => MapEntry(key, value.toJson()));
    }
    data['ride_service_included'] = rideServiceIncluded;
    data['ride_service_hourly_rate'] = rideServiceHourlyRate;
    data['provider_latitude'] = providerLatitude;
    data['provider_longitude'] = providerLongitude;

    return data;
  }
}

class PaperServiceItem {
  String? selected;
  String? price;

  PaperServiceItem({this.selected, this.price});

  factory PaperServiceItem.fromJson(Map<String, dynamic> json) {
    return PaperServiceItem(
      selected: json['selected'],
      price: json['price'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'selected': selected,
      'price': price,
    };
  }
}

class Categorys {
  int? id;
  String? name;
  String? type;

  Categorys({this.id, this.name, this.type});

  Categorys.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['type'] = type;
    return data;
  }
}

class ServiceProvider {
  int? id;
  String? profilePicture;
  String? fullName;
  int? feedbackAvgRating;
  List<dynamic>? feedbacks;
  List<String>? languages;
  double? latitude;
  double? longitude;

  ServiceProvider({
    this.id,
    this.profilePicture,
    this.fullName,
    this.feedbackAvgRating,
    this.feedbacks,
    this.languages,
    this.latitude,
    this.longitude,
  });

  ServiceProvider.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    profilePicture = json['profile_picture'];
    fullName = json['full_name'];
    feedbackAvgRating = json['feedbackAvgRating'];
    feedbacks = json['feedbacks'] ?? [];
    languages =
        json['languages'] != null ? List<String>.from(json['languages']) : [];
    latitude = double.tryParse(json['latitude']?.toString() ?? '');
    longitude = double.tryParse(json['longitude']?.toString() ?? '');
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['profile_picture'] = profilePicture;
    data['full_name'] = fullName;
    data['feedbackAvgRating'] = feedbackAvgRating;
    data['feedbacks'] = feedbacks ?? [];
    data['languages'] = languages ?? [];
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}

class Milestones {
  int? id;
  String? title;
  String? description;
  String? createdAt;

  Milestones({
    this.id,
    this.title,
    this.description,
    this.createdAt,
  });

  Milestones.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['created_at'] = createdAt;
    return data;
  }
}

class Feedbacks {
  int? id;
  int? rating;
  String? content;
  String? createdAt;

  Feedbacks({this.id, this.rating, this.content, this.createdAt});

  Feedbacks.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rating = json['rating'];
    content = json['content'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['rating'] = rating;
    data['content'] = content;
    data['created_at'] = createdAt;
    return data;
  }
}

class ServiceLocation {
  final String? address;
  final double? latitude;
  final double? longitude;

  ServiceLocation({this.address, this.latitude, this.longitude});

  factory ServiceLocation.fromJson(Map<String, dynamic>? json) {
    if (json == null) return ServiceLocation();
    return ServiceLocation(
      address: json['address'],
      latitude: double.tryParse(json['latitude']?.toString() ?? ''),
      longitude: double.tryParse(json['longitude']?.toString() ?? ''),
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['address'] = address;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}

void debugPrintServicesData(ServicesData data) {
  print("════════════ SERVICES DATA DEBUG ════════════");

  print("🆔 ID: ${data.id}");
  print("📛 Title: ${data.title}");
  print("📝 Description: ${data.description}");
  print("💰 Total Price: ${data.totalPrice}");
  print("📍 Address: ${data.address}");

  if (data.provider != null) {
    final p = data.provider!;
    print("👤 Provider:");
    print("   ├─ ID: ${p.id}");
    print("   ├─ Name: ${p.fullName}");
    print("   ├─ Latitude: ${p.latitude}");
    print("   ├─ Longitude: ${p.longitude}");
    print("   └─ Languages: ${p.languages}");
  } else {
    print("👤 Provider: null");
  }

  if (data.subServices == null || data.subServices!.isEmpty) {
    print("🧩 SubServices: EMPTY");
  } else {
    print("🧩 SubServices (${data.subServices!.length}):");

    for (int i = 0; i < data.subServices!.length; i++) {
      final s = data.subServices![i];

      print("  ── SubService #$i ──");
      print("   🆔 ID: ${s.id}");
      print("   📛 Title: ${s.title}");
      print("   💵 Price: ${s.price}");
      print("   📍 Provider Lat: ${s.providerLatitude}");
      print("   📍 Provider Lng: ${s.providerLongitude}");

      if (s.category != null) {
        print("   📂 Category: ${s.category!.name}");
      }
    }
  }

  print("════════════ END SERVICES DATA ════════════");
}

void debugPrintSubServicesData(List<SubServices>? subServices) {
  print("════════════ SUBSERVICES DEBUG ════════════");

  if (subServices == null || subServices.isEmpty) {
    print("🧩 SubServices: EMPTY or NULL");
    print("════════════ END SUBSERVICES DEBUG ════════════");
    return;
  }

  print("🧩 SubServices Count: ${subServices.length}");

  for (int i = 0; i < subServices.length; i++) {
    final s = subServices[i];

    print("  ── SubService #$i ──");
    print("   🆔 ID: ${s.id}");
    print("   📛 Title: ${s.title}");
    print("   💵 Price: ${s.price}");
    print("   📍 Provider Lat: ${s.providerLatitude}");
    print("   📍 Provider Lng: ${s.providerLongitude}");

    if (s.category != null) {
      print("   📂 Category: ${s.category!.name}");
    }
  }

  print("════════════ END SUBSERVICES DEBUG ════════════");
}
