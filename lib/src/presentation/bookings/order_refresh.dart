import 'package:flutter/foundation.dart';

/// Simple singleton notifier used to notify parts of the app that order data
/// should be refreshed. Call `OrderRefresh.instance.notify()` to trigger a
/// refresh; pages can listen to `addListener` and react.
class OrderRefresh extends ValueNotifier<int> {
  OrderRefresh._() : super(0);

  static final OrderRefresh _instance = OrderRefresh._();

  static OrderRefresh get instance => _instance;

  /// Notify listeners that something changed. Uses an incrementing int value
  /// so listeners can react even if called repeatedly.
  void notify() {
    value = value + 1;
  }
}
