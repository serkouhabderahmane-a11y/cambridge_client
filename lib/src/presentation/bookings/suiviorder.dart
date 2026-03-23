import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/presentation/bookings/current.dart';
import 'package:canbridge_clean/src/presentation/bookings/tracking.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

class OrderTrackingPage2 extends StatefulWidget {
  const OrderTrackingPage2({super.key});

  @override
  _OrderTrackingPage2State createState() => _OrderTrackingPage2State();
}

class _OrderTrackingPage2State extends State<OrderTrackingPage2> {
  bool _isExpanded = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorConstants().background,
      appBar: AppBar(
        backgroundColor: Colors.white,
        iconTheme: const IconThemeData(
            color: Colors.black), // Makes the back button and icons black
        title: const Text(
          'Order tracking',
          style: TextStyle(color: Colors.black), // Makes the title text black
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {
              _showCancelPopup(context);
            },
          )
        ],
        elevation: 1, // Optional: slight shadow for separation
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Colors.white,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _orderCard(),
                  const SizedBox(height: 24),
                  const Text(
                    'Timeline :',
                    style: TextStyle(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 12),
                  _timelineWidget(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Tracking detail',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      SizedBox(height: 12),
                      /*  TrackingTimeline(
                        id: widget.id,
                        service: widget.service,
                      )*/
                    ]))
          ],
        ),
      ),
    );
  }

  Widget _orderCard() {
    return Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(0),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: ColorConstants()
                .borderColor, // You can use Colors.grey[300] for a lighter tone
            width: 1,
          ),
        ),
        child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.only(bottom: 12, top: 24),
            child: Container(
                padding: const EdgeInsets.only(left: 16, right: 16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Image.asset(
                            'assets/images/fD4ZHR.png',
                            width: 28,
                            height: 28,
                            color: ColorConstants().primaryColor,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Title",
                                  style: TextStyle(
                                    fontSize: responsiveFontSize15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Row(
                                  children: [
                                    const Icon(Icons.star,
                                        color: Colors.orange, size: 18),
                                    const SizedBox(width: 4),
                                    Text(
                                      "3.6",
                                      style: TextStyle(
                                        fontSize: responsiveFontSize13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      '(5)', // Replace with dynamic count if needed
                                      style: TextStyle(
                                        fontSize: responsiveFontSize13,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: ColorConstants().primaryColor),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    "Approved",
                                    style: TextStyle(
                                        color: ColorConstants().primaryColor),
                                  ),
                                ),
                                Icon(
                                  _isExpanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  color: ColorConstants().primaryColor,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Expanded section
                      if (_isExpanded)
                        Wrap(
                          spacing: 16,
                          runSpacing: 8,
                          children: [
                            _infoRow(Icons.directions_car, "Black Opel Corsa"),
                            _infoRow(Icons.confirmation_number, "№ 036-AVK"),
                            _infoRow(Icons.people, "2 Passengers"),
                            _infoRow(Icons.attach_money,
                                "Price starting from: 200 C\$"),
                          ], // Use the passed widgets here
                        ),
                      if (_isExpanded) const SizedBox(height: 12),
                      if (_isExpanded)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Divider(
                            color: Colors.grey.shade300,
                            thickness: 1,
                          ),
                        ),
                      if (_isExpanded) const SizedBox(height: 12),
                      if (_isExpanded)
                        const ArrivalDetailsWidget(
                          dateTime: '14-04-2025 at 08:00 am',
                          airportName: 'Toronto International Airport',
                          destination: 'North York',
                        ),
                      if (_isExpanded) const SizedBox(height: 12),
                      if (_isExpanded)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: Divider(
                            color: Colors.grey.shade300,
                            thickness: 1,
                          ),
                        ),
                      /*  if (_isExpanded)
                        AddOnsConfirmationWidget(
                          addOns: "",
                          progress: order!.getSubServicesCompletionProgress(),
                          showProgressButton: true, // ✅ passed down
                          onConfirm: () => {
                            /*  Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (context) =>
                                      const OrderTrackingPage()),
                            )*/
                          },
                        )*/
                    ]))));
  }

  Widget _infoRow(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: responsiveFontSize13)),
      ],
    );
  }

  Widget _timelineWidget() {
    return Row(
      children: [
        Column(
          children: [
            Icon(Icons.check_circle, color: ColorConstants().primaryColor),
            Text("Order\nplaced",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: responsiveFontSize11,
                    color: ColorConstants().primaryColor))
          ],
        ),
        Expanded(
          child: Divider(thickness: 2, color: ColorConstants().primaryColor),
        ),
        Column(
          children: [
            const CircleAvatar(radius: 12, child: Text('M')),
            Text("Approval\npending",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: responsiveFontSize11,
                    color: ColorConstants().primaryColor))
          ],
        ),
        Expanded(
          child: Divider(thickness: 2, color: Colors.grey.shade300),
        ),
        Column(
          children: [
            const Icon(Icons.radio_button_unchecked, color: Colors.grey),
            Text("Seller\napproved",
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: responsiveFontSize11, color: Colors.grey))
          ],
        ),
      ],
    );
  }

  void _showCancelPopup(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          margin: const EdgeInsets.all(20),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () {
                  Navigator.pop(context); // close first popup
                  _showCancelForm(context); // open second
                },
                icon: const Icon(Icons.delete_outline, color: Colors.red),
                label: const Text(
                  "Request order cancelation",
                  style: TextStyle(color: Colors.red),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showCancelForm(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          builder: (_, controller) {
            return Container(
                decoration: const BoxDecoration(
                  color: Colors.black,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                  image: DecorationImage(
                    image: AssetImage('assets/images/Rectangle 226.png'),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Stack(
                  children: [
                    // Background image with top gradient

                    Positioned(
                      right: 20,
                      top: 20,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () =>
                            Navigator.of(context, rootNavigator: true).pop(),
                      ),
                    ),
                    // Foreground white content container
                    Container(
                      decoration: const BoxDecoration(
                        borderRadius:
                            BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      padding: EdgeInsets.only(
                        left: 20,
                        right: 20,
                        top: 30,
                        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
                      ),
                      child: ListView(
                        controller: controller,
                        children: [
                          const Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Cancel order form",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 30),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: Colors.grey), // Grey border
                            ),
                            child: const TextField(
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                hintText: "Cancelation reason",
                                hintStyle:
                                    TextStyle(color: Colors.grey), // Grey hint
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: Colors.grey), // Grey border
                            ),
                            child: const TextField(
                              maxLines: 6,
                              decoration: InputDecoration(
                                contentPadding: EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                                hintText: "Explanation",
                                hintStyle:
                                    TextStyle(color: Colors.grey), // Grey hint
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          const SizedBox(height: 30),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF4A90E2),
                              minimumSize: const Size(double.infinity, 50),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(50),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              // Handle submit
                            },
                            child: Text(
                              "Submit",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: responsiveFontSize15,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          const Center(
                            child: Text(
                              "Our team will review your request and\nbe back to you as soon as possible",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.grey),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ));
          },
        );
      },
    );
  }
}
