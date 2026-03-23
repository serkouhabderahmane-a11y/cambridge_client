class AllOrdersResponseModel {
  List<OrderData>? data;
  int? currentPage;
  int? lastPage;
  int? perPage;
  int? total;

  AllOrdersResponseModel({
    this.data,
    this.currentPage,
    this.lastPage,
    this.perPage,
    this.total,
  });

  AllOrdersResponseModel.fromJson(Map<String, dynamic> json) {
    if (json['data'] != null) {
      data = <OrderData>[];
      json['data'].forEach((v) {
        data!.add(OrderData.fromJson(v));
      });
    }
    currentPage = json['current_page'];
    lastPage = json['last_page'];
    perPage = json['per_page'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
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

class OrderData {
  int? id;
  String? title;
  String? description;
  int? totalSubServices;
  String? approvedDate;
  List<TermCondition>? termsAndConditions;
  List<ServiceItem>? services;
  String? proof;

  /// Computed order status
  String get status {
    if (services == null || services!.isEmpty) return 'draft';

    // Priority order: in_progress > booked > approved > draft
    if (services!.any((s) => s.status == 'in_progress')) return 'in_progress';
    if (services!.any((s) => s.status == 'booked')) return 'booked';
    if (services!.any((s) => s.status == 'approved')) return 'approved';
    return 'draft';
  }

  OrderData({
    this.id,
    this.title,
    this.description,
    this.totalSubServices,
    this.approvedDate,
    this.termsAndConditions,
    this.services,
    this.proof,
  });

  OrderData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    totalSubServices = json['total_sub_services'];
    approvedDate = json['approved_date'];
    proof = json['proof'];

    if (json['terms_and_conditions'] != null) {
      termsAndConditions = <TermCondition>[];
      json['terms_and_conditions'].forEach((v) {
        termsAndConditions!.add(TermCondition.fromJson(v));
      });
    }

    if (json['services'] != null) {
      services = <ServiceItem>[];
      json['services'].forEach((v) {
        services!.add(ServiceItem.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['total_sub_services'] = totalSubServices;
    data['approved_date'] = approvedDate;
    data['proof'] = proof;
    if (termsAndConditions != null) {
      data['terms_and_conditions'] =
          termsAndConditions!.map((v) => v.toJson()).toList();
    }
    if (services != null) {
      data['services'] = services!.map((v) => v.toJson()).toList();
    }
    // You can include computed status here if you want it serialized
    data['status'] = status;
    return data;
  }
}

class TermCondition {
  int? id;
  String? description;
  int? isAccepted;
  String? createdAt;

  TermCondition({
    this.id,
    this.description,
    this.isAccepted,
    this.createdAt,
  });

  TermCondition.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    description = json['description'];
    isAccepted = json['is_accepted'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['description'] = description;
    data['is_accepted'] = isAccepted;
    data['created_at'] = createdAt;
    return data;
  }
}

class ServiceItem {
  int? id;
  String? title;
  String? description;
  String? price;
  String? type;
  String? status;
  Category? category;
  ServiceDate? startDate;
  ServiceDate? endDate;
  String? createdAt;

  ServiceItem({
    this.id,
    this.title,
    this.description,
    this.price,
    this.type,
    this.status,
    this.category,
    this.startDate,
    this.endDate,
    this.createdAt,
  });

  ServiceItem.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    description = json['description'];
    price = json['price'];
    type = json['type'];
    status = json['status'];
    category =
        json['category'] != null ? Category.fromJson(json['category']) : null;
    startDate = json['start_date'] != null
        ? ServiceDate.fromJson(json['start_date'])
        : null;
    endDate = json['end_date'] != null
        ? ServiceDate.fromJson(json['end_date'])
        : null;
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['title'] = title;
    data['description'] = description;
    data['price'] = price;
    data['type'] = type;
    data['status'] = status;
    if (category != null) {
      data['category'] = category!.toJson();
    }
    if (startDate != null) {
      data['start_date'] = startDate!.toJson();
    }
    if (endDate != null) {
      data['end_date'] = endDate!.toJson();
    }
    data['created_at'] = createdAt;
    return data;
  }
}

class Category {
  int? id;
  String? name;
  String? type;

  Category({this.id, this.name, this.type});

  Category.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    type = json['type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['id'] = id;
    data['name'] = name;
    data['type'] = type;
    return data;
  }
}

class ServiceDate {
  String? date;
  String? time;

  ServiceDate({this.date, this.time});

  ServiceDate.fromJson(Map<String, dynamic> json) {
    date = json['date'];
    time = json['time'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['date'] = date;
    data['time'] = time;
    return data;
  }
}
