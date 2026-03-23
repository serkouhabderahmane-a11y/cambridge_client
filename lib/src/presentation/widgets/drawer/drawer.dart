import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/data/models/all_orders_response_model.dart';
import 'package:canbridge_clean/src/domain/orders_repo/orders_repo.dart';
import 'package:canbridge_clean/src/domain/orders_repo/orders_repo_impl.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/negotiating_order_details_screen.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_encours.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/order_history.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/orders_controller.dart';
import 'package:canbridge_clean/src/presentation/widgets/toast.dart';
import 'package:canbridge_clean/src/routes/custom_page_route.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get_it/get_it.dart';

import '../../../../main.dart';
import '../../../data/storage/storage_keys.dart';
import '../../../dependency_injection/di.dart';
import '../../controllers/auth_controller.dart';
import '../../provider/screen_provider.dart';
import '../../screens/chat_contacts/chat_contacts.dart';
import '../../screens/home/home_controller.dart';
import '../../screens/order_history/order_history_controller.dart';
import '../../screens/profile/profile.dart';
import '../../screens/profile/profile_controller.dart';
import '../../screens/travel_service/travel_service.dart';
import 'drawer_item.dart';

class DrawerWidget extends StatefulWidget {
  DrawerWidget({
    super.key,
    required this.tab,
    required this.updateTab,
  });

  String tab;
  Function(String) updateTab;

  @override
  State<DrawerWidget> createState() => _DrawerWidgetState();
}

class _DrawerWidgetState extends State<DrawerWidget> {
  final AuthController _userController = GetIt.I<AuthController>();
  final HomeController controller = Get.put(
    HomeController(
      gigRepo: getIt(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        width: MediaQuery.of(context).size.width * 0.6,
        height: MediaQuery.of(context).size.height,
        padding: EdgeInsets.all(responsivePadding20),
        decoration: BoxDecoration(
          color: ColorConstants().primaryColor,
          borderRadius: const BorderRadius.only(
            topRight: Radius.circular(15),
            bottomRight: Radius.circular(15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipOval(
                  child: SizedBox.fromSize(
                    size: const Size.fromRadius(25), // Image radius
                    child: (controller.getString(
                                    key: StorageKeys.profilePicture)) ==
                                null ||
                            (controller.getString(
                                    key: StorageKeys.profilePicture)) ==
                                "" ||
                            (controller.getString(
                                        key: StorageKeys.profilePicture))
                                    ?.isEmpty ==
                                true
                        ? Image.asset(
                            'assets/images/profile.jpg',
                            fit: BoxFit.cover,
                          )
                        : Image.network(
                            controller.getString(
                                    key: StorageKeys.profilePicture) ??
                                "",
                            fit: BoxFit.cover,
                            headers: {
                              "Accept": "application/json",
                              "Content-Type": "application/json",
                              "Authorization":
                                  'Bearer ${controller.getString(key: StorageKeys.accessToken)}',
                            },
                            errorBuilder: (context, error, stackTrace) =>
                                Image.asset(
                              'assets/images/profile.jpg',
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                ),
                const SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "${controller.getString(key: StorageKeys.firstName) ?? ""} ${controller.getString(key: StorageKeys.lastName) ?? ""}",
                        maxLines: 3,
                        style: TextStyle(
                          color: ColorConstants().white,
                          fontSize: responsiveFontSize13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        controller.getString(key: StorageKeys.email) ?? "",
                        style: TextStyle(
                          color: ColorConstants().white,
                          fontSize: responsiveFontSize12,
                          fontWeight: FontWeight.w500,
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 20,
            ),
            DrawerItemWidget(
              iconData: Icons.home,
              text: "Home",
              isSelected: widget.tab == "Home",
              haveCount: true,
              count: "2",
              onPressedFunction: () {
                Get.delete<OrdersController>();
                Get.delete<HomeController>();
                Get.delete<ProfileController>();
                widget.updateTab("Home");
                widget.tab = "Home";
                Navigator.pop(context);
                navigatorKey.currentState
                    ?.pushReplacementNamed(HomeScreen.routeName);
                setState(() {});
              },
            ),
            DrawerItemWidget(
              iconData: Icons.hourglass_top,
              text: "Order inprogress",
              isSelected: widget.tab == "Order inprogress",
              haveCount: true,
              count: "2",
              onPressedFunction: () {
                Get.delete<OrdersController>();
                Get.delete<ProfileController>();
                widget.updateTab("Order inprogress");
                widget.tab = "Order inprogress";
                setState(() {});
                Navigator.pop(context);

                navigatorKey.currentState?.pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => OrderHistoryEncoursScreen(his: false),
                  ),
                );
              },
            ),
            DrawerItemWidget(
              iconData: Icons.history,
              text: "Order History",
              isSelected: widget.tab == "Order History",
              haveCount: true,
              count: "2",
              onPressedFunction: () {
                Get.delete<OrdersController>();
                Get.delete<ProfileController>();
                widget.updateTab("Order History");
                widget.tab = "Order History";
                setState(() {});
                Navigator.pop(context);
                navigatorKey.currentState?.pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => OrderHistoryEncoursScreen(his: true),
                  ),
                );
              },
            ),
            DrawerItemWidget(
              iconData: Icons.find_in_page_outlined,
              text: "Last Order",
              isSelected: widget.tab == "Current Order",
              haveCount: false,
              count: "2",
              onPressedFunction: () async {
                widget.updateTab("Current Order");
                widget.tab = "Current Order";
                setState(() {});

                await getAllOrders();
                OrderData? lastOrder = getLastOrder();
                if (lastOrder != null) {
                  // Do something with lastOrder
                  print("Last Order ID: ${lastOrder.id}");
                }

                Navigator.pop(context);

                //  lastOrder?.status == 'approved' || lastOrder?.status == 'draft'
                true
                    ? navigatorKey.currentState?.push(
                        CustomPageRoute(
                          child: NegotiatingOrderDetailsScreen(
                            id: lastOrder?.id ?? 0,
                          ),
                        ),
                      )
                    : navigatorKey.currentState?.pushNamed(
                        TravelServiceScreen.routeName,
                        arguments: {
                          "id": lastOrder?.id ?? 0,
                        },
                      );
              },
            ),
            DrawerItemWidget(
              iconData: Icons.chat,
              text: "Chat",
              isSelected: widget.tab == "Chat",
              haveCount: false,
              count: "2",
              onPressedFunction: () {
                Get.delete<OrdersController>();
                Get.delete<ProfileController>();
                widget.updateTab("Chat");
                widget.tab = "Chat";
                setState(() {});
                Navigator.pop(context);
                navigatorKey.currentState
                    ?.pushReplacementNamed(ChatContactsScreen.routeName);
              },
            ),
            DrawerItemWidget(
              iconData: Icons.person,
              text: "Profile",
              isSelected: widget.tab == "Profile",
              haveCount: false,
              count: "2",
              onPressedFunction: () {
                Get.delete<OrdersController>();
                widget.updateTab("Profile");
                widget.tab = "Profile";
                setState(() {});
                Navigator.pop(context);
                navigatorKey.currentState
                    ?.pushReplacementNamed(ProfileScreen.routeName);
              },
            ),
            DrawerItemWidget(
              iconData: Icons.security,
              text: "Terms and conditions",
              isSelected: widget.tab == "Terms and conditions",
              haveCount: false,
              count: "2",
              onPressedFunction: () {
                Get.delete<OrdersController>();
                Get.delete<ProfileController>();
                widget.updateTab("Terms and conditions");
                widget.tab = "Terms and conditions";
                setState(() {});
              },
            ),
            DrawerItemWidget(
              iconData: Icons.call,
              text: "Support",
              isSelected: widget.tab == "Support",
              haveCount: false,
              count: "2",
              onPressedFunction: () {
                Get.delete<OrdersController>();
                Get.delete<ProfileController>();
                widget.updateTab("Support");
                widget.tab = "Support";
                setState(() {});
              },
            ),
            const Spacer(),
            Consumer(builder: (context, ref, _) {
              return DrawerItemWidget(
                iconData: Icons.logout,
                text: "Logout",
                isSelected: true,
                count: "0",
                haveCount: false,
                onPressedFunction: () async {
                  Navigator.pop(context);
                  Get.delete<ProfileController>();
                  await _userController.handleLogout();
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  List<OrderData> allOrders = [];
  bool loading = false;

  // Method to get all orders
  Future<void> getAllOrders() async {
    setState(() {
      loading = true;
    });

    // Get OrdersRepo instance using getIt
    final ordersRepo = getIt<OrdersRepo>();

    final response = await ordersRepo.getAllOrders();

    response.fold(
      (success) {
        setState(() {
          allOrders = success.data ?? [];
        });
      },
      (error) {
        setState(() {
          loading = false;
        });
        toastWidget(
          isError: error.status,
          message: error.message,
        );
      },
    );

    setState(() {
      loading = false;
    });
  }

  // Method to get the last order
  OrderData? getLastOrder() {
    if (allOrders.isNotEmpty) {
      return allOrders.last;
    }
    return null;
  }
}
