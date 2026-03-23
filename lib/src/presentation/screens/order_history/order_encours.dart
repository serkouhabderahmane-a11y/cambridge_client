import 'package:canbridge_clean/src/core/question.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/widgets/finished_widget.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/widgets/in_progress_widget.dart';
import 'package:canbridge_clean/src/presentation/screens/order_history/widgets/negotiating_widget.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../../dependency_injection/di.dart';
import '../../widgets/drawer/drawer.dart';
import '../../widgets/heading.dart';
import 'order_history_controller.dart';
import 'orders_controller.dart';

class OrderHistoryEncoursScreen extends StatefulWidget {
  bool his;
  OrderHistoryEncoursScreen({super.key, required this.his});

  static const routeName = "/Order-History-encours-Screen";

  @override
  State<OrderHistoryEncoursScreen> createState() =>
      _OrderHistoryEncoursScreenState();
}

class _OrderHistoryEncoursScreenState extends State<OrderHistoryEncoursScreen> {
  final OrdersController controller = Get.put(
    OrdersController(
      ordersRepo: getIt(),
    ),
  );

  String tab = "Order inprogress";

  updateTab(String tab) {
    this.tab = tab;
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    controller.getAllOrders();
    if (widget.his) {
      tab = "Order History";
    }
    super.initState();
  }

  @override
  void dispose() {
    // Manually dispose of the controller when the widget is disposed
    Get.delete<OrdersController>();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      // floatingActionButton: QuestionMarkFAB(),
      key: _scaffoldKey,
      backgroundColor: ColorConstants().white,
      /*  drawer: DrawerWidget(
        tab: tab,
        updateTab: updateTab,
      ),*/
      body: SafeArea(
        child: DefaultTabController(
          length: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(
                  left: responsivePadding20,
                  right: responsivePadding20,
                  top: responsivePadding20,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    InkWell(
                      onTap: () {
                        _scaffoldKey.currentState?.openDrawer();
                      },
                      child: SvgPicture.asset(
                        "assets/svgs/menu_icon.svg",
                      ),
                    ),
                    HeadingWidget(
                      title: 'Order History',
                      color: ColorConstants().secondaryColor,
                    ),
                    InkWell(
                      onTap: () {},
                      child: Container(
                        padding: EdgeInsets.all(responsivePadding10),
                        decoration: BoxDecoration(
                          color: ColorConstants().secondaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.support_agent_outlined,

                          color: Colors.white, // White icon color
                        ),
                      ),
                    )
                  ],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              Expanded(
                  child: NegotiatingWidget(
                his: widget.his,
              )),
              //  InProgressWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
