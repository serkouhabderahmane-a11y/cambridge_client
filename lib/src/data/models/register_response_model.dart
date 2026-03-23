class RegisterResponseModel {
  String? message;
  User? user;
  String? token;

  RegisterResponseModel({
    this.message,
    this.user,
    this.token,
  });

  RegisterResponseModel.fromJson(Map<String, dynamic> json) {
    message = json['message'];
    user = json['user'] != null ? User.fromJson(json['user']) : null;
    token = json['token'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['message'] = message;
    if (user != null) {
      data['user'] = user!.toJson();
    }
    data['token'] = token;
    return data;
  }
}

class User {
  int? id;
  String? firstName;
  String? lastName;
  String? email;
  String? phoneNumber;
  String? customerVerificationPhase;
  String? profilePicture;
  bool? emailVerified;
  bool? phoneNumberVerified;
  String? updatedAt;
  String? createdAt;

  User({
    this.id,
    this.firstName,
    this.lastName,
    this.email,
    this.phoneNumber,
    this.customerVerificationPhase,
    this.profilePicture,
    this.emailVerified,
    this.phoneNumberVerified,
    this.updatedAt,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      firstName: json['first_name'] ?? '',
      lastName: json['last_name'] ?? '',
      email: json['email'] ?? '',
      phoneNumber: json['phone_number'],
      customerVerificationPhase: json['customer_verification_phase'],
      profilePicture: json['profile_picture'],
      emailVerified: json['email_verified'] ?? false,
      phoneNumberVerified: json['phone_number_verified'] ?? false,
      updatedAt: json['updated_at'],
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'last_name': lastName,
      'email': email,
      'phone_number': phoneNumber,
      'customer_verification_phase': customerVerificationPhase,
      'profile_picture': profilePicture,
      'email_verified': emailVerified,
      'phone_number_verified': phoneNumberVerified,
      'updated_at': updatedAt,
      'created_at': createdAt,
    };
  }
}
