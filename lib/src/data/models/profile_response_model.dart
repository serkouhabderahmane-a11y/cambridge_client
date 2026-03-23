class ProfileResponseModel {
  Data? data;

  ProfileResponseModel({this.data});

  ProfileResponseModel.fromJson(Map<String, dynamic> json) {
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  int? id;
  String? firstName;
  String? lastName;
  String? email;
  dynamic emailVerifiedAt;
  bool? emailVerified;
  String? phoneNumber;
  dynamic phoneNumberVerified;
  dynamic publicPhoneNumber;
  dynamic verificationPhase;
  dynamic isVerifiedAsCustomer;
  dynamic isVerifiedAsProvider;
  dynamic profilePicture;
  dynamic languages;
  dynamic latitude;
  dynamic adress;
  dynamic longitude;
  Documents? documents;
  String? createdAt;

  Data(
      {this.id,
      this.firstName,
      this.lastName,
      this.adress,
      this.email,
      this.emailVerified,
      this.emailVerifiedAt,
      this.phoneNumber,
      this.phoneNumberVerified,
      this.publicPhoneNumber,
      this.verificationPhase,
      this.isVerifiedAsCustomer,
      this.isVerifiedAsProvider,
      this.profilePicture,
      this.languages,
      this.latitude,
      this.longitude,
      this.documents,
      this.createdAt});

  Data.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    firstName = json['first_name'];
    adress = json['address'];
    lastName = json['last_name'];
    email = json['email'];
    emailVerified = json['email_verified'];
    emailVerifiedAt = json['email_verified_at'];
    phoneNumber = json['phone_number'];
    phoneNumberVerified = json['phone_number_verified'];
    publicPhoneNumber = json['public_phone_number'];
    verificationPhase = json['verification_phase'];
    isVerifiedAsCustomer = json['is_verified_as_customer'];
    isVerifiedAsProvider = json['is_verified_as_provider'];
    profilePicture = json['profile_picture'];
    languages = json['languages'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    documents = json['documents'] != null
        ? Documents.fromJson(json['documents'])
        : null;
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['first_name'] = firstName;
    data['last_name'] = lastName;
    data['email'] = email;
    data['email_verified'] = emailVerified;
    data['email_verified_at'] = emailVerifiedAt;
    data['phone_number'] = phoneNumber;
    data['phone_number_verified'] = phoneNumberVerified;
    data['public_phone_number'] = publicPhoneNumber;
    data['verification_phase'] = verificationPhase;
    data['is_verified_as_customer'] = isVerifiedAsCustomer;
    data['is_verified_as_provider'] = isVerifiedAsProvider;
    data['profile_picture'] = profilePicture;
    data['languages'] = languages;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    if (documents != null) {
      data['documents'] = documents!.toJson();
    }
    data['created_at'] = createdAt;
    return data;
  }
}

class Documents {
  dynamic cv;
  dynamic id;
  dynamic certificate;

  Documents({this.cv, this.id, this.certificate});

  Documents.fromJson(Map<String, dynamic> json) {
    cv = json['cv'];
    id = json['id'];
    certificate = json['certificate'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['cv'] = cv;
    data['id'] = id;
    data['certificate'] = certificate;
    return data;
  }
}
