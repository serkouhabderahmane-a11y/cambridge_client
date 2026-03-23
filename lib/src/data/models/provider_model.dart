class ProviderModel {
  final int id;
  final String fullName;
  final String profilePicture;
  final String? publicPhoneNumber;

  ProviderModel({
    required this.id,
    required this.fullName,
    required this.profilePicture,
    this.publicPhoneNumber,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    return ProviderModel(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? "",
      profilePicture: json['profile_picture'] ?? "",
      publicPhoneNumber: json['public_phone_number'] ?? "",
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'profile_picture': profilePicture,
      'public_phone_number': publicPhoneNumber,
    };
  }
}
