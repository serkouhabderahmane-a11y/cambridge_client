class AddServiceResponseModel {
  String? message;
  Data? data;

  AddServiceResponseModel({this.message, this.data});

  AddServiceResponseModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? title;
  String? description;
  String? startDate;
  String? endDate;
  String? status;
  dynamic totalPrice;
  List<TermsAndConditions>? termsAndConditions;
  List<AddServiceSubServices>? subServices;
  String? proof;

  Data({
    this.id,
    this.title,
    this.description,
    this.startDate,
    this.endDate,
    this.status,
    this.totalPrice,
    this.termsAndConditions,
    this.subServices,
    this.proof,
  });

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    startDate = json['start_date'];
    endDate = "2025-12-12";

    status = json['status'];
    totalPrice = json['total_price'];
    if (json['terms_and_conditions'] != null) {
      termsAndConditions = <TermsAndConditions>[];
      json['terms_and_conditions'].forEach((v) {
        termsAndConditions!.add(TermsAndConditions.fromJson(v));
      });
    }
    if (json['sub_services'] != null) {
      subServices = <AddServiceSubServices>[];
      json['sub_services'].forEach((v) {
        subServices!.add(AddServiceSubServices.fromJson(v));
      });
    }
    proof = json['proof'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['status'] = status;
    data['total_price'] = totalPrice;
    if (termsAndConditions != null) {
      data['terms_and_conditions'] =
          termsAndConditions!.map((v) => v.toJson()).toList();
    }
    if (subServices != null) {
      data['sub_services'] = subServices!.map((v) => v.toJson()).toList();
    }
    data['proof'] = proof;
    return data;
  }
}

class TermsAndConditions {
  int? id;
  String? description;
  int? isAccepted;
  String? createdAt;

  TermsAndConditions(
      {this.id, this.description, this.isAccepted, this.createdAt});

  TermsAndConditions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'];
    isAccepted = json['is_accepted'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['description'] = description;
    data['is_accepted'] = isAccepted;
    data['created_at'] = createdAt;
    return data;
  }
}

class AddServiceSubServices {
  int? id;
  String? title;
  String? description;
  String? status;
  String? price;
  Category? category;
  String? pickupAddress;
  String? pickupLatitude;
  String? pickupLongitude;
  String? dropoffAddress;
  String? dropoffLatitude;
  String? dropoffLongitude;
  List<Milestones>? milestones;

  AddServiceSubServices(
      {this.id,
      this.title,
      this.description,
      this.status,
      this.price,
      this.category,
      this.pickupAddress,
      this.pickupLatitude,
      this.pickupLongitude,
      this.dropoffAddress,
      this.dropoffLatitude,
      this.dropoffLongitude,
      this.milestones});

  AddServiceSubServices.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    status = json['status'];
    price = json['price'];
    category = json['category'] != null
        ? Category.fromJson(json['category'])
        : null;
    pickupAddress = json['pickup_address'];
    pickupLatitude = json['pickup_latitude'];
    pickupLongitude = json['pickup_longitude'];
    dropoffAddress = json['dropoff_address'];
    dropoffLatitude = json['dropoff_latitude'];
    dropoffLongitude = json['dropoff_longitude'];
    if (json['milestones'] != null) {
      milestones = <Milestones>[];
      json['milestones'].forEach((v) {
        milestones!.add(Milestones.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['status'] = status;
    data['price'] = price;
    if (category != null) {
      data['category'] = category!.toJson();
    }
    data['pickup_address'] = pickupAddress;
    data['pickup_latitude'] = pickupLatitude;
    data['pickup_longitude'] = pickupLongitude;
    data['dropoff_address'] = dropoffAddress;
    data['dropoff_latitude'] = dropoffLatitude;
    data['dropoff_longitude'] = dropoffLongitude;
    if (milestones != null) {
      data['milestones'] = milestones!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Category {
  int? id;
  String? name;

  Category({this.id, this.name});

  // Instance method
  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
  }

  // Static method
  static Category fromJsonStatic(Map<String, dynamic> json) {
    return Category(
      id: json['id'],
      name: json['name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
    };
  }
}

class Milestones {
  int? id;
  String? title;
  String? description;
  dynamic startDate;
  dynamic startTime;
  dynamic duration;
  String? status;
  String? createdAt;

  Milestones(
      {this.id,
      this.title,
      this.description,
      this.startDate,
      this.startTime,
      this.duration,
      this.status,
      this.createdAt});

  Milestones.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    startDate = json['start_date'];
    startTime = json['start_time'];
    duration = json['duration'];
    status = json['status'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['start_date'] = startDate;
    data['start_time'] = startTime;
    data['duration'] = duration;
    data['status'] = status;
    data['created_at'] = createdAt;
    return data;
  }
}
