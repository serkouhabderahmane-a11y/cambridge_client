import 'package:get/get.dart';
import '../../../data/models/all_orders_response_model.dart';
import '../../../domain/orders_repo/orders_repo.dart';
import '../../widgets/toast.dart';

class OrdersController extends GetxController {
  final OrdersRepo ordersRepo;

  OrdersController({
    required this.ordersRepo,
  });

  RxList<OrderData> draftOrders = <OrderData>[].obs;
  RxList<OrderData> inProgressOrders = <OrderData>[].obs;
  Rx<bool> loading = false.obs;
  Rx<AllOrdersResponseModel> allOrdersResponseModel =
      AllOrdersResponseModel().obs;
  RxList<OrderData> finishedOrders = <OrderData>[].obs;
  Future getAllOrders() async {
    loading.value = true;
    final response = await ordersRepo.getAllOrders();
    return response.fold(
      (success) {
        allOrdersResponseModel.value = success;
        draftOrders.clear();
        draftOrders.addAll(
          allOrdersResponseModel.value.data!.where((order) =>
              /*  order.status == 'draft' ||
                    order.status == 'approved' ||
                    order.status == 'booked' ||
                    order.status == 'in_progress',*/
              true).toList().reversed, // Flip the list
        );
        inProgressOrders.clear();
        inProgressOrders.addAll(
          allOrdersResponseModel.value.data!
              .where((order) => true
                  // order.status == 'booked' || order.status == 'in_progress',
                  )
              .toList()
              .reversed, // Flip the list
        );
        finishedOrders.clear();
        finishedOrders.addAll(
          allOrdersResponseModel.value.data!
              .where((order) => true
                  // order.status == 'finished' || order.status == 'completed',
                  )
              .toList()
              .reversed, // Flip the list
        );
        loading.value = false;
      },
      (r) {
        loading.value = false;
        toastWidget(
          isError: r.status,
          message: r.message,
        );
      },
    );
  }

  OrderData? getLastOrder() {
    if (allOrdersResponseModel.value.data != null &&
        allOrdersResponseModel.value.data!.isNotEmpty) {
      return allOrdersResponseModel.value.data!.last;
    }
    return null;
  }
}
