import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/presentation/bookings/detailsorder.dart';
import 'package:canbridge_clean/src/presentation/bookings/payment_sucess.dart';
import 'package:canbridge_clean/src/presentation/screens/service_detail_flow/crazybookings.dart';
import 'package:canbridge_clean/src/routes/Nvigation.dart';
import 'package:flutter/material.dart';

class OrderSummaryPage extends StatelessWidget {
  final OrderDetails order;

  const OrderSummaryPage({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Order summary",
          style: TextStyle(color: Colors.black),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("You’re paying,",
                style: TextStyle(
                    fontSize: 22,
                    color: Color(0xFF575757),
                    fontWeight: FontWeight.w500)),
            const SizedBox(height: 8),

            // Total price from order
            Text(
              "C\$ ${order.totalPrice}",
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4A90E2),
              ),
            ),
            const SizedBox(height: 4),

            // Services count
            Text(
              "For ${order.services.length.toString().padLeft(2, '0')} services",
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 48),

            // Service list dynamically
            Expanded(
              child: ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: order.services.length,
                separatorBuilder: (_, __) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final service = order.services[index];
                  return _buildServiceItem(
                    title: Constants().getDisplayName(service.title) ?? "Unnamed service",
                    price: "C\$ ${service.price ?? '0'}",
                    subtitle: service.description,
                  );
                },
              ),
            ),

            const Divider(height: 32),

            // Tax + Total
            _buildSummaryRow("Tax", "C\$ 0.00"),
            const SizedBox(height: 8),
            _buildSummaryRow("Total", "C\$ ${order.totalPrice}", isBold: true),

            const Spacer(),

            // Pay button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4A90E2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: () {
                  showPaymentBottomSheet(
                      context, order.id, order.services[0].id, () {
                    print("Payment successful, navigating to OrdersPage");
                    Navigator.of(context, rootNavigator: true).pop();

                    navigatorKey.currentState!.pushNamedAndRemoveUntil(
                      BottomNavWrapper.routeName,
                      (route) => false,
                      arguments: {'initialIndex': 1},
                    );
                  });
                  /* Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymentConfirmationPage(
                        refNumber: "REF123456",
                        paymentTime: "2025-08-24 14:30",
                        paymentMethod: "Credit Card",
                        clientName: "John Doe",
                        totalAmount: "150.00",
                      ),
                    ),
                  );*/
                },
                child: const Text(
                  "Pay now",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceItem({
    required String title,
    required String price,
    String? subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              if (subtitle != null && subtitle.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    subtitle,
                    style: const TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
            ],
          ),
        ),
        Text(price,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 15)),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
                fontSize: 15)),
        Text(value,
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              fontSize: 15,
            )),
      ],
    );
  }
}
