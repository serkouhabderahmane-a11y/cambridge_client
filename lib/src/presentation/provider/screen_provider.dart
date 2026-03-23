import "package:flutter_riverpod/flutter_riverpod.dart";

class ScreenNotifier extends Notifier<bool> {
  @override
  build() {
    // TODO: implement build
    return false;
  }

  updateLoading({required bool isLoading}) {
    state = isLoading;
  }
}

final screenNotifierProvider = NotifierProvider<ScreenNotifier, bool>(() {
  return ScreenNotifier();
});
