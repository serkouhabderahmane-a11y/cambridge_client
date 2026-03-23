import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/core/stars.dart';
import 'package:canbridge_clean/src/presentation/bookings/detailsorder.dart';
import 'package:canbridge_clean/src/presentation/bookings/suiviorder.dart';
import 'package:canbridge_clean/src/presentation/bookings/tracking.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/history.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

class BookingCardData {
  final OrderModel order;

  BookingCardData({
    required this.order,
  });
}

class BookingCardWidget extends StatefulWidget {
  final BookingCardData data;
  final bool showProgressButton; // 🔥 SOURCE OF TRUTH

  const BookingCardWidget({
    super.key,
    required this.data,
    required this.showProgressButton,
  });

  @override
  State<BookingCardWidget> createState() => _BookingCardWidgetState();
}

class _BookingCardWidgetState extends State<BookingCardWidget> {
  late BookingCardData data;
  bool _isExpanded = false;
  @override
  void initState() {
    super.initState();
    data = widget.data; // Assign once
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
              padding: const EdgeInsets.only(left: 16, right: 16, top: 16),
              child: Row(
                children: [
                 ClipOval(
  child: Image.network(
    (data.order.Sellerpic != "null" 
           )
        ? data.order.Sellerpic
        : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
    width: 50,
    height: 50,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      return Image.network(
        "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png",
        width: 50,
        height: 50,
        fit: BoxFit.cover,
      );
    },
  ),
),

                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data.order.customerName,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 2),
                        RatingStars(
                          rating: 0,
                        ),
                      ],
                    ),
                  )
                ],
              )),
          const SizedBox(height: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: data.order.services.map((service) {
                  return ServiceItemWidget(service: service);
                }).toList(),
              ),
              Padding(
                padding: EdgeInsets.only(left: 16, bottom: 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: "Total package price is: ",
                          style: TextStyle(fontWeight: FontWeight.normal),
                        ),
                        TextSpan(
                          text:
                              "${widget.data.order.getTotalServicesPrice()} C\$",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                  padding: EdgeInsets.only(left: 16, bottom: 16, right: 16),
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              OrderDetailsPage(id: data.order.id.toString()),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(36),
                      backgroundColor: ColorConstants().primaryColor,
                      elevation: 3, // Slight shadow for depth
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                            12), // Less rounded than Contact button
                      ),
                    ),
                    child: const Text(
                      "view order details",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  )),
            ],
          ),
        ],
      ),
    );
  }

  bool _hasValue(String? value) {
    return value != null &&
        value.trim().isNotEmpty &&
        value.toLowerCase() != 'null';
  }

  Widget _optionalInfoRow(IconData icon, String? text) {
    if (!_hasValue(text)) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _infoRow(icon, text!),
    );
  }

  String? _safeDate(DateTime? date) {
    if (date == null) return null;
    return _formatDate(date);
  }

  Widget _buildServiceWidget(
    ServiceModel service,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().borderColor,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            Row(
              children: [
                Image.asset(
                  Constants().getIconForService(service.categoryName),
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
                        Constants().getDisplayName(service.title),
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      // RatingStars(rating: 3)
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    formatStatus(service.status),
                    style: TextStyle(color: ColorConstants().screenColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Service-specific content
            //  _buildServiceDetails(service),

            const SizedBox(height: 12),

            // Shared widget
            /*  AddOnsConfirmationWidget(
              progress: widget.data.order.getSubServicesCompletionProgress(),
              showProgressButton: widget.showProgressButton, // ✅ passed down

              addOns: service.description,
              onConfirm: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        OrderDetailsPage(id: data.order.id.toString()),
                  ),
                );
              },
            ),*/
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return "${date.day}-${date.month}-${date.year}";
  }

  Widget _infoRow(
    IconData icon,
    String label, {
    String? trailing,
  }) {
    final bool isPrice = icon == Icons.attach_money;

    if (isPrice) {
      // 💰 SUBTLE PRICE ROW
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Colors.green.shade700,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
          ],
        ),
      );
    }

    // ℹ️ NORMAL INFO ROW (unchanged, slightly cleaner spacing)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  if (trailing != null)
                    TextSpan(
                      text: trailing,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ArrivalDetailsWidget extends StatelessWidget {
  final String dateTime;
  final String airportName;
  final String destination;

  const ArrivalDetailsWidget({
    super.key,
    required this.dateTime,
    required this.airportName,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    const labelStyle = TextStyle(fontWeight: FontWeight.bold);
    var valueStyle = TextStyle(
      fontSize: 15,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Date & Time of Arrival
        Row(
          children: [
            const Icon(Icons.calendar_today, size: 18, color: Colors.grey),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Date and time of arrival', style: labelStyle),
                const SizedBox(height: 4),
                Text(dateTime, style: valueStyle),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Airport of Arrival (Updated to match the first widget structure)
        Row(
          children: [
            Icon(Icons.location_on,
                size: 18, color: ColorConstants().primaryColor),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Airport of arrival', style: labelStyle),
                const SizedBox(height: 4),
                Text(airportName, style: valueStyle),
              ],
            ),
          ],
        ),
        const SizedBox(height: 16),

        // City of Destination (Updated to match the first widget structure)
        Row(
          children: [
            const Icon(Icons.location_on, size: 18, color: Colors.green),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('City of destination', style: labelStyle),
                const SizedBox(height: 4),
                Text(destination, style: valueStyle),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class AddOnsProgressWidget extends StatelessWidget {
  final double progress; // 0.0 → 1.0
  final String? status;
  final String? categoryName;
  final VoidCallback onConfirm;

  final bool showProgressBar;
  final bool showButton;

  const AddOnsProgressWidget({
    super.key,
    required this.progress,
    required this.onConfirm,
    this.status,
    this.categoryName,
    this.showProgressBar = true,
    this.showButton = true,
  });

  @override
  Widget build(BuildContext context) {
    // If nothing to show → collapse
    if (!showProgressBar && !showButton) {
      return const SizedBox.shrink();
    }

    final double screenWidth = MediaQuery.of(context).size.width;

    // If a status is provided, compute a UI-friendly progress percentage
    double effectiveProgress = progress.clamp(0.0, 1.0);
    if (status != null) {
      try {
        final OrderStatus os = getOrderStatusFromString(status!);
        final cat = (categoryName ?? '').toLowerCase();
        final bool showSellerRoute = cat == 'ride' || cat == 'airport pickup';

        switch (os) {
          case OrderStatus.draft:
            effectiveProgress = 0.0;
            break;
          case OrderStatus.sellerApproved:
            effectiveProgress = showSellerRoute ? 0.2 : 0.33;
            break;
          case OrderStatus.clientPaid:
            effectiveProgress = showSellerRoute ? 0.4 : 0.66;
            break;
          case OrderStatus.sellerOnTheWay:
            effectiveProgress = showSellerRoute ? 0.6 : 0.66;
            break;
          case OrderStatus.sellerOnSpot:
            effectiveProgress = showSellerRoute ? 0.8 : 0.9;
            break;
          case OrderStatus.serviceCompleted:
            effectiveProgress = 0.95;
            break;
          case OrderStatus.finished:
            effectiveProgress = 1.0;
            break;
        }
      } catch (_) {
        effectiveProgress = progress.clamp(0.0, 1.0);
      }
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Container(
          height: 70,
          width: screenWidth * 0.99,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Progress bar (optional)
              if (showProgressBar)
                SizedBox(
                  width: showButton ? screenWidth * 0.35 : screenWidth * 0.8,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      LinearProgressIndicator(
                        value: progress,
                        backgroundColor: Colors.grey[300],
                        color: ColorConstants().primaryColor,
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${(progress * 100).toStringAsFixed(0)}%',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),

              if (showProgressBar && showButton) const SizedBox(width: 20),

              // Button (optional)
              if (showButton)
                Expanded(
                  child: ElevatedButton(
                    onPressed: onConfirm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorConstants().primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    child: const Text(
                      'Progress Details',
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class ServiceItemWidget extends StatefulWidget {
  final ServiceModel service;

  const ServiceItemWidget({Key? key, required this.service}) : super(key: key);

  @override
  State<ServiceItemWidget> createState() => _ServiceItemWidgetState();
}

class _ServiceItemWidgetState extends State<ServiceItemWidget>
    with SingleTickerProviderStateMixin {
  bool _expanded = false; // 👈 collapsed by default

  @override
  Widget build(BuildContext context) {
    final service = widget.service;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: ColorConstants().borderColor,
            width: 1,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 12),

            /// HEADER (tap to expand)
            InkWell(
              onTap: () {
                setState(() => _expanded = !_expanded);
              },
              child: Row(
                children: [
                  Image.asset(
                    Constants().getIconForService(service.categoryName),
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
                          Constants().getDisplayName(service.title),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      border: Border.all(color: ColorConstants().primaryColor),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      formatStatus(service.status),
                      style: TextStyle(color: ColorConstants().primaryColor),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AnimatedRotation(
                    turns: _expanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: const Icon(Icons.keyboard_arrow_down),
                  ),
                ],
              ),
            ),

            /// COLLAPSIBLE CONTENT
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeInOut,
              child: _expanded
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),
                        _buildServiceDetails(service),
                        const SizedBox(height: 12),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoomPictures(List<String> pictures) {
    if (pictures.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: pictures.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(right: 8),
            width: 150,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                pictures[index],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  color: Colors.grey[300],
                  child: const Icon(Icons.broken_image, size: 40),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildServiceDetails(ServiceModel service) {
    final category = service.categoryName.toLowerCase();

    /// 🚗 TRANSPORT SERVICES (Airport / Ride)
    if (category.contains("airport") || category.contains("ride")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "Date",
              _formatDate(service.startDate!.date),
            ),
          _rowIfValid(Icons.access_time, "Time", service.startTime),
          _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
          _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
          _rowIfValid(
              Icons.people, "Passengers", service.passengersCount?.toString()),
          _rowIfValid(Icons.speed, "Price / km",
              service.pricePerKm != null ? "${service.pricePerKm} C\$" : null),
          _rowIfValid(Icons.attach_money, "Base Price", "${ getCalculatedPrice(service)} C\$"),
        ],
      );
    }

    /// 📄 PAPER / VISA / DOCUMENT SERVICES
    if (category.contains("visa") ||
        category.contains("paper") ||
        category.contains("document")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "Start Date",
              _formatDate(service.startDate!.date),
            ),
          if (service.endDate?.date != null)
            _rowIfValid(
              Icons.event,
              "End Date",
              _formatDate(service.endDate!.date),
            ),
          _rowIfValid(Icons.location_on, "Location", service.pickup?.address),
          _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
          if (service.serviceOptions != null)
            ...service.serviceOptions!.entries.map((entry) {
              return _rowIfValid(
                Icons.check_circle,
               entry.key
      .replaceAll('_', ' ')
      .replaceAll('sim', 'sin')
      .replaceFirstMapped(
        RegExp(r'^.'),
        (match) => match.group(0)!.toUpperCase(),
      ),
                "${entry.value['price']} C\$",
              );
            }),
        ],
      );
    }

    /// 🏨 ACCOMMODATION SERVICES
    if (category.contains("accommodation") || category.contains("rental")) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (service.roomPictures.isNotEmpty) ...[
            _buildRoomPictures(service.roomPictures),
            const SizedBox(height: 12),
          ],
          _rowIfValid(Icons.category, "Category", service.categoryName),
          _rowIfValid(Icons.people, "Guests", service.guestsCount?.toString()),
          _rowIfValid(
              Icons.nightlight,
              "Price / Night",
              service.servicePricePerNight != null
                  ? "${service.servicePricePerNight} C\$"
                  : null),
          if (service.startDate?.date != null)
            _rowIfValid(
              Icons.calendar_today,
              "From",
              _formatDate(service.startDate!.date),
            ),
          if (service.endDate?.date != null)
            _rowIfValid(
              Icons.event,
              "To",
              _formatDate(service.endDate!.date),
            ),
          _rowIfValid(
              Icons.attach_money, "Total Price", "${service.price} C\$"),
        ],
      );
    }

    /// 🧩 FALLBACK — SHOW EVERYTHING AVAILABLE
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (service.startDate?.date != null)
          _rowIfValid(
            Icons.calendar_today,
            "Date",
            _formatDate(service.startDate!.date),
          ),
        if (service.endDate?.date != null)
          _rowIfValid(
            Icons.event,
            "End Date",
            _formatDate(service.endDate!.date),
          ),
        _rowIfValid(Icons.location_on, "Pickup", service.pickup?.address),
        _rowIfValid(Icons.flag, "Dropoff", service.dropoff?.address),
        _rowIfValid(Icons.attach_money, "Price", "${service.price} C\$"),
      ],
    );
  }

  Widget _rowIfValid(IconData icon, String label, String? value) {
    if (value == null ||
        value.trim().isEmpty ||
        value.toLowerCase() == 'null') {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: _infoRow(icon, "$label: $value"),
    );
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'N/A';
    return "${date.day}-${date.month}-${date.year}";
  }

  Widget _infoRow(
    IconData icon,
    String label, {
    String? trailing,
  }) {
    final bool isPrice = icon == Icons.attach_money;

    if (isPrice) {
      // 💰 SUBTLE PRICE ROW
      return Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.green.withOpacity(0.06),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              Icons.attach_money,
              size: 16,
              color: Colors.green.shade700,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
            if (trailing != null)
              Text(
                trailing,
                style: TextStyle(
                  color: Colors.green.shade900,
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
              ),
          ],
        ),
      );
    }

    // ℹ️ NORMAL INFO ROW (unchanged, slightly cleaner spacing)
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 6),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: label,
                    style: const TextStyle(
                      color: Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  if (trailing != null)
                    TextSpan(
                      text: trailing,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
