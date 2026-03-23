import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:geocoding/geocoding.dart' as lc;
import 'package:canbridge_clean/src/core/color_constants.dart';

/// ------------------- Parent Widget -------------------
class LocationSearchTextFieldWidget extends StatefulWidget {
  const LocationSearchTextFieldWidget({
    super.key,
    required this.controller,
    required this.onLocationSelected,
    this.focusNode,
    this.pickupLocation = false,
    this.filledColor = Colors.white,
    this.disablePadding = false,
    this.onlyAirports,
  });

  final Function(Location) onLocationSelected;
  final TextEditingController controller;
  final bool pickupLocation;
  final FocusNode? focusNode;
  final Color filledColor;
  final bool disablePadding;
  final bool? onlyAirports;

  @override
  State<LocationSearchTextFieldWidget> createState() =>
      _LocationSearchTextFieldWidgetState();
}

class _LocationSearchTextFieldWidgetState
    extends State<LocationSearchTextFieldWidget> {
  @override
  Widget build(BuildContext context) {
    final field = TextField(
      controller: widget.controller,
      readOnly: true, // prevent manual typing
      onTap: () async {
        // Open the selection page
        Location result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SelectLocationPage(
              onlyAirports: widget.onlyAirports ?? false,
            ),
          ),
        );

        // Handle result (address + coords)
        widget.controller.text = result.address ?? "";
        widget.onLocationSelected(result);
      },
      decoration: InputDecoration(
        fillColor: widget.filledColor,
        filled: true,
        isDense: true,
        prefixIcon: Icon(
          Icons.location_on_rounded,
          color: ColorConstants().primaryColor,
        ),
        contentPadding: const EdgeInsets.all(16),
        hintText: "Search Location",
        hintStyle: TextStyle(
          color: ColorConstants().secondaryColor,
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        enabledBorder: OutlineInputBorder(
          borderSide:
              BorderSide(width: 0.5, color: ColorConstants().thirdColor),
          borderRadius: BorderRadius.circular(10),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide:
              BorderSide(width: 1.5, color: ColorConstants().primaryColor),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );

    return widget.disablePadding
        ? field
        : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: field,
          );
  }
}

class SelectLocationPage extends StatefulWidget {
  final bool onlyAirports;
  const SelectLocationPage({super.key, this.onlyAirports = false});

  @override
  State<SelectLocationPage> createState() => _SelectLocationPageState();
}

class _SelectLocationPageState extends State<SelectLocationPage> {
  late GoogleMapController _mapController;

  /// 🇨🇦 Default fallback: Canada (Edmonton)
  LatLng _selectedPosition = const LatLng(53.5444, -113.4909);
  LatLng _cameraTarget = const LatLng(53.5444, -113.4909);

  final TextEditingController _searchController = TextEditingController();
  String _address = "";

  bool _mapReady = false;
  bool _isCameraMoving = false;

  @override
  void initState() {
    super.initState();
    _initLocation();
  }

  /// ---------------- LOCATION PERMISSION ----------------
  Future<void> _initLocation() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return; // fallback to Canada
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      _selectedPosition = LatLng(pos.latitude, pos.longitude);
      _cameraTarget = _selectedPosition;

      if (_mapReady) {
        _mapController.animateCamera(
          CameraUpdate.newLatLngZoom(_selectedPosition, 15),
        );
      }

      setState(() {});
    } catch (_) {}
  }

  /// ---------------- REVERSE GEOCODING ----------------
  Future<void> _updateAddressFromCoords(LatLng pos) async {
    try {
      final placemarks =
          await lc.placemarkFromCoordinates(pos.latitude, pos.longitude);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        setState(() {
          _address =
              "${p.name}, ${p.locality}, ${p.administrativeArea}, ${p.country}";
        });
      }
    } catch (_) {}
  }

  /// ---------------- SEARCH ----------------
  Future<void> _moveToAddress(String address) async {
    try {
      final locations = await lc.locationFromAddress(address);
      if (locations.isNotEmpty) {
        final loc = locations.first;
        final pos = LatLng(loc.latitude, loc.longitude);

        _mapController.animateCamera(
          CameraUpdate.newLatLngZoom(pos, 15),
        );

        _cameraTarget = pos;
      }
    } catch (_) {}
  }

  /// ---------------- CENTER PIN ----------------
  Widget _centerPin() {
    return IgnorePointer(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/images/pin location.png',
              width: 65,
              height: 65,
            ),
            const SizedBox(height: 52),
          ],
        ),
      ),
    );
  }

  /// ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Select Location"),
        centerTitle: true,
        backgroundColor: ColorConstants().primaryColor,
      ),
      body: Stack(
        children: [
          /// 🗺️ MAP
          GoogleMap(
            initialCameraPosition: CameraPosition(
              target: _selectedPosition,
              zoom: 15,
            ),
            myLocationEnabled: true,
            myLocationButtonEnabled: true,
            zoomControlsEnabled: false,
            onMapCreated: (controller) {
              _mapController = controller;
              _mapReady = true;
            },

            /// Map moving
            onCameraMoveStarted: () {
              setState(() => _isCameraMoving = true);
            },
            onCameraMove: (pos) {
              _cameraTarget = pos.target;
            },

            /// Update when stopped
            onCameraIdle: () async {
              setState(() {
                _isCameraMoving = false;
                _selectedPosition = _cameraTarget;
              });
              await _updateAddressFromCoords(_selectedPosition);
            },
          ),

          /// 📍 CENTER PIN
          _centerPin(),

          /// 🔍 SEARCH
          Positioned(
            top: 20,
            left: 16,
            right: 16,
            child: Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: GooglePlaceAutoCompleteTextField(
                textEditingController: _searchController,
                googleAPIKey: "AIzaSyCVgRxsFUXudZRBOCtja3AjV85Gr8VSiTc",
                countries: const ["CA"],
                itemClick: (prediction) async {
                  final desc = prediction.description!;
                  if (widget.onlyAirports &&
                      !desc.toLowerCase().contains("airport")) return;

                  _searchController.text = desc;
                  FocusScope.of(context).unfocus();
                  await _moveToAddress(desc);
                },
                inputDecoration: const InputDecoration(
                  hintText: "Search location...",
                  prefixIcon: Icon(Icons.search),
                  border: InputBorder.none,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
              ),
            ),
          ),

          /// 🔄 MOVING INDICATOR
          if (_isCameraMoving)
            Positioned(
              top: MediaQuery.of(context).size.height / 2 - 110,
              left: 0,
              right: 0,
              child: const Center(
                child: Text(
                  "",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ),
            ),

          /// ✅ CONFIRM
          Positioned(
            bottom: 24,
            left: 24,
            right: 24,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorConstants().primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
              onPressed: () {
                Navigator.pop(
                  context,
                  Location(
                    address: _address.isEmpty ? "Unknown location" : _address,
                    latitude: _selectedPosition.latitude,
                    longitude: _selectedPosition.longitude,
                  ),
                );
              },
              child: const Text(
                "Confirm Location",
                style: TextStyle(fontSize: 16, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
