import "dart:developer";

import "package:flutter_riverpod/flutter_riverpod.dart";

import "../../data/models/user_model.dart";

class UserNotifier extends Notifier<UserModel> {
  @override
  build() {
    // TODO: implement build
    return UserModel(
      firstName: "",
      lastName: "",
      phoneNumber: "",
      email: "",
      id: "0",
      profilePicture: '',
    );
  }

  updateUserModel({required UserModel userModel}) {
    state = userModel;
    log("$state", name: "new user state");
  }
}

final userNotifierProvider = NotifierProvider<UserNotifier, UserModel>(() {
  return UserNotifier();
});
