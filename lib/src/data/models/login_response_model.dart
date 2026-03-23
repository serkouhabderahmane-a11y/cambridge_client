class LoginResponseModel {
  String? message;
  User? user;
  String? token;

  LoginResponseModel({
    this.message,
    this.user,
    this.token,
  });

  LoginResponseModel.fromJson(Map<String, dynamic> json) {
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
  });

  User.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    lastName = json['last_name'];
    email = json['email'];
    phoneNumber = json['phone_number'];
    customerVerificationPhase = json['customer_verification_phase'];
    profilePicture = json['profile_picture'];
    emailVerified = json['email_verified'];
    phoneNumberVerified = json['phone_number_verified'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['phone_number'] = phoneNumber;
    data['customer_verification_phase'] = customerVerificationPhase;
    data['profile_picture'] = profilePicture;
    data['email_verified'] = emailVerified;
    data['phone_number_verified'] = phoneNumberVerified;
    return data;
  }
}
