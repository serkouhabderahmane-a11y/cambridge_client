import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';

class AllServicesResponseModel {
  List<ServicesData>? data;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;

  AllServicesResponseModel(
      {this.data, this.currentPage, this.lastPage, this.perPage, this.total});

  AllServicesResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <ServicesData>[];
      json['data'].forEach((v) {
        data!.add(ServicesData.fromJson(v));
      });
    }
    currentPage = json['current_page'];
    lastPage = json['last_page'];
    perPage = json['per_page'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['current_page'] = currentPage;
    data['last_page'] = lastPage;
    data['per_page'] = perPage;
    data['total'] = total;
    return data;
  }
}

class Feedback {
  int? id;
  int? rating;
  String? content;
  String? createdAt;

  Feedback({this.id, this.rating, this.content, this.createdAt});

  Feedback.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rating = json['rating'];
    content = json['content'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['rating'] = rating;
    data['content'] = content;
    data['created_at'] = createdAt;
    return data;
  }
}

class SubServicehome {
  String? name;
  String? price;

  SubServicehome({this.name, this.price});

  SubServicehome.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    price = json['price'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['name'] = name;
    data['price'] = price;
    return data;
  }
}

class Provider {
  String? profilePicture;
  String? fullName;
  int? feedbackAvgRating;
  List<Feedback>? feedbacks;
  double? latitude;
  double? longitude;

  Provider({
    this.profilePicture,
    this.fullName,
    this.feedbackAvgRating,
    this.feedbacks,
    this.latitude,
    this.longitude,
  });

  Provider.fromJson(Map<String, dynamic> json) {
    profilePicture = json['profile_picture'];
    fullName = json['full_name'];
    feedbackAvgRating = json['feedbackAvgRating'];
    if (json['feedbacks'] != null) {
      feedbacks = (json['feedbacks'] as List)
          .map((feedback) => Feedback.fromJson(feedback))
          .toList();
    }
    latitude = json['latitude']?.toDouble();
    longitude = json['longitude']?.toDouble();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['profile_picture'] = profilePicture;
    data['full_name'] = fullName;
    data['feedbackAvgRating'] = feedbackAvgRating;
    if (feedbacks != null) {
      data['feedbacks'] =
          feedbacks!.map((feedback) => feedback.toJson()).toList();
    }
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    return data;
  }
}
