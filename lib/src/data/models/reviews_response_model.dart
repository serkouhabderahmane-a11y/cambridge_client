class ReviewsResponseModel {
  List<Data>? data;

  ReviewsResponseModel({this.data});

  ReviewsResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Data {
  int? id;
  int? rating;
  String? content;
  String? createdAt;
  Customer? customer;

  Data({this.id, this.rating, this.content, this.createdAt, this.customer});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    rating = json['rating'];
    content = json['content'];
    createdAt = json['created_at'];
    customer = json['customer'] != null
        ? Customer.fromJson(json['customer'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['rating'] = rating;
    data['content'] = content;
    data['created_at'] = createdAt;
    if (customer != null) {
      data['customer'] = customer!.toJson();
    }
    return data;
  }
}

class Customer {
  String? fullName;
  String? profilePicture;

  Customer({this.fullName, this.profilePicture});

  Customer.fromJson(Map<String, dynamic> json) {
    fullName = json['fullName'];
    profilePicture = json['profile_picture'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['fullName'] = fullName;
    data['profile_picture'] = profilePicture;
    return data;
  }
}
