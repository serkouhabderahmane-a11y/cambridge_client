import 'package:canbridge_clean/src/presentation/controllers/auth_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_map/flutter_map.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';
import '../../../../data/models/order_detail_response_model.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

class ProofWidget extends StatelessWidget {
  ProofWidget({
    super.key,
    required this.subServices,
    required this.index,
  });

  final OrderDetailSubServices subServices;
  final int index;

  String proofType = "location";

  @override
  Widget build(BuildContext context) {
    String proofFileUrl =
        subServices.milestones[index].proof?.proofFile.toString() ?? "";
    proofType = proofFileUrl == "" ? "location" : "image";
    String encodedUrl = Uri.encodeFull(proofFileUrl);
    return Container(
      padding: EdgeInsets.all(responsivePadding20),
      margin: EdgeInsets.only(
          left: responsivePadding20,
          right: responsivePadding20,
          top: responsivePadding10,
          bottom: responsivePadding10),
      decoration: BoxDecoration(
          color: ColorConstants().white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
                offset: const Offset(0, 0),
                blurRadius: 9,
                spreadRadius: 1,
                color: ColorConstants().secondaryColor.withOpacity(0.25))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                subServices.milestones[index].title,
                style: TextStyle(
                    color: ColorConstants().primaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: responsiveFontSize18),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Completed",
                    style: TextStyle(
                      fontSize: responsiveFontSize12,
                      fontWeight: FontWeight.w500,
                      color: ColorConstants().secondaryColor.withOpacity(0.3),
                    ),
                  ),
                  Text(
                    subServices.milestones[index].proof?.createdAt ?? "",
                    style: TextStyle(
                      fontSize: responsiveFontSize14,
                      fontWeight: FontWeight.w500,
                      color: ColorConstants().fifthColor,
                    ),
                  ),
                ],
              )
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          Text(
            subServices.milestones[index].proof?.text ?? "",
            style: TextStyle(
              color: ColorConstants().secondaryColor,
              fontSize: responsiveFontSize12,
              fontWeight: FontWeight.w400,
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          subServices.milestones[index].proof == null
              ? Text(
                  "No file or proof available.",
                  style: TextStyle(
                    color: ColorConstants().secondaryColor,
                    fontWeight: FontWeight.w600,
                    fontSize: responsiveFontSize18,
                  ),
                )
              : subServices.milestones[index].proof!.locationName?.isNotEmpty ==
                          true ||
                      subServices.milestones[index].proof!.locationName != null
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                          // Text displaying the location name
                          Text(
                            subServices.milestones[index].proof!.locationName ??
                                "",
                            style: TextStyle(
                              color: ColorConstants().secondaryColor,
                              fontWeight: FontWeight.w600,
                              fontSize: responsiveFontSize18,
                            ),
                          ),
                          const SizedBox(
                              height: 10), // Space between the text and map
                          // Container for the map
                          SizedBox(
                              height: 100, // Fixed height for the map
                              width: double.infinity, // Full width
                              child: FlutterMap(
                                  options: MapOptions(
                                    initialCenter: LatLng(
                                      double.parse(
                                        subServices.milestones[index].proof
                                                ?.coordinates?.latitude ??
                                            "0.0",
                                      ),
                                      double.parse(
                                        subServices.milestones[index].proof
                                                ?.coordinates?.longitude ??
                                            "0.0",
                                      ),
                                    ),
                                    initialZoom: 13.0,
                                  ),
                                  children: [
                                    TileLayer(
                                      urlTemplate:
                                          'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                                      subdomains: const ['a', 'b', 'c'],
                                    ),
                                    MarkerLayer(
                                      markers: [
                                        Marker(
                                          point: LatLng(
                                            double.parse(
                                              subServices
                                                      .milestones[index]
                                                      .proof
                                                      ?.coordinates
                                                      ?.latitude ??
                                                  "0.0",
                                            ),
                                            double.parse(
                                              subServices
                                                      .milestones[index]
                                                      .proof
                                                      ?.coordinates
                                                      ?.longitude ??
                                                  "0.0",
                                            ),
                                          ),
                                          child: Icon(
                                            Icons.location_on,
                                            color:
                                                ColorConstants().primaryColor,
                                            size: 40,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ]))
                        ])
                  : subServices.milestones[index].proof!.proofFile?.isEmpty ==
                              true ||
                          subServices.milestones[index].proof!.proofFile ==
                              null ||
                          subServices.milestones[index].proof!.proofFile == ""
                      ? Text(
                          "No file or proof available.",
                          style: TextStyle(
                            color: ColorConstants().secondaryColor,
                            fontWeight: FontWeight.w600,
                            fontSize: responsiveFontSize18,
                          ),
                        )
                      : subServices.milestones[index].proof!.proofFile
                                  .toString()
                                  .length >
                              5
                          ? subServices.milestones[index].proof!.proofFile
                                  .toString()
                                  .endsWith('.pdf')
                              ? pdf.PDFView(
                                  filePath: subServices
                                      .milestones[index].proof!.proofFile
                                      .toString(),
                                  enableSwipe: true,
                                  swipeHorizontal: true,
                                  autoSpacing: false,
                                  pageFling: true,
                                )
                              // Show image if proof is not a PDF
                              : Image.network(
                                  encodedUrl,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Image.asset(
                                    "assets/images/no-record-found.png",
                                    height: 80,
                                    width:
                                        MediaQuery.of(context).size.width * 0.3,
                                    fit: BoxFit.cover,
                                  ),
                                )
                          // If proof exists and is valid, print the details
                          : Text(
                              "No file or proof available.",
                              style: TextStyle(
                                color: ColorConstants().secondaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: responsiveFontSize18,
                              ),
                            ),
          const SizedBox(
            height: 20,
          ),
          Row(
            children: [
              subServices.milestones[index].proof?.coordinates?.latitude
                              .isEmpty ==
                          true ||
                      subServices
                              .milestones[index].proof?.coordinates?.latitude ==
                          "0.0" ||
                      subServices
                              .milestones[index].proof?.coordinates?.latitude ==
                          null ||
                      subServices
                              .milestones[index].proof?.coordinates?.latitude ==
                          "" ||
                      subServices.milestones[index].proof?.coordinates
                              ?.longitude.isEmpty ==
                          true ||
                      subServices.milestones[index].proof?.coordinates
                              ?.longitude ==
                          "0.0" ||
                      subServices.milestones[index].proof?.coordinates
                              ?.longitude ==
                          null ||
                      subServices.milestones[index].proof?.coordinates
                              ?.longitude ==
                          ""
                  ? Chip(
                      backgroundColor:
                          Colors.green.shade100, // Light green background
                      avatar: Icon(
                        Icons.check, // Checkmark icon
                        color: Colors.green.shade800, // Dark green for the icon
                      ),
                      label: Text(
                        'Completed',
                        style: TextStyle(
                          color: Colors.green.shade800, // Dark green text
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    )
                  : Chip(
                      backgroundColor:
                          Colors.orange.shade100, // Light orange background
                      avatar: Icon(
                        Icons.flag, // Flag icon
                        color: ColorConstants().primaryColor,
                      ),
                      label: Text(
                        'Next milestone',
                        style: TextStyle(
                          color:
                              ColorConstants().primaryColor, // Dark orange text
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
              const Spacer(),
              InkWell(
                onTap: () {
                  subServices.milestones[index].proof?.coordinates?.latitude
                                  .isEmpty ==
                              true ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.latitude ==
                              "0.0" ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.latitude ==
                              null ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.latitude ==
                              "" ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.longitude.isEmpty ==
                              true ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.longitude ==
                              "0.0" ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.longitude ==
                              null ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.longitude ==
                              ""
                      ? () {}
                      : showDialog(
                          context: context,
                          builder: (context) => Dialog(
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width *
                                  0.9, // Define width of the dialog
                              height: MediaQuery.of(context).size.height * 0.6,
                              child: AlertDialog(
                                actions: [
                                  flutterMapDialog(
                                    double.parse(
                                      subServices.milestones[index].proof
                                              ?.coordinates?.latitude ??
                                          "0.0",
                                    ),
                                    double.parse(
                                      subServices.milestones[index].proof
                                              ?.coordinates?.longitude ??
                                          "0.0",
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                },
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: ColorConstants().primaryColor,
                    ),
                  ),
                  child: Icon(
                    proofType == "location"
                        ? Icons.location_on
                        : proofType == "text"
                            ? Icons.format_color_text
                            : Icons.remove_red_eye,
                    color: ColorConstants().primaryColor,
                  ),
                ),
              ),
              const SizedBox(
                width: 10,
              ),
              InkWell(
                onTap: () {
                  subServices.milestones[index].proof?.coordinates?.latitude
                                  .isEmpty ==
                              true ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.latitude ==
                              "0.0" ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.latitude ==
                              null ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.latitude ==
                              "" ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.longitude.isEmpty ==
                              true ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.longitude ==
                              "0.0" ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.longitude ==
                              null ||
                          subServices.milestones[index].proof?.coordinates
                                  ?.longitude ==
                              ""
                      ? () {}
                      : openMap(
                          double.parse(
                            subServices.milestones[index].proof?.coordinates
                                    ?.latitude ??
                                "0.0",
                          ),
                          double.parse(
                            subServices.milestones[index].proof?.coordinates
                                    ?.longitude ??
                                "0.0",
                          ),
                        );
                },
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(
                      color: ColorConstants().primaryColor,
                    ),
                  ),
                  child: Icon(
                    Icons.file_download_outlined,
                    color: ColorConstants().primaryColor,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}

Future<void> openMap(double latitude, double longitude) async {
  String googleUrl =
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude';
  try {
    if (await launchUrl(Uri.parse(googleUrl))) {
      await launchUrl(Uri.parse(googleUrl));
    } else {
      throw 'Could not open the map.';
    }
  } catch (e) {
    Get.snackbar(
      "Error",
      'Could not open the map.',
    );
  }
}

Widget flutterMapDialog(double latitude, double longitude) {
  return SizedBox(
    height: 350,
    child: FlutterMap(
      options: MapOptions(
        initialCenter: LatLng(latitude, longitude),
        initialZoom: 13.0,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
          subdomains: const ['a', 'b', 'c'],
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: LatLng(latitude, longitude),
              child: Icon(
                Icons.location_on,
                color: ColorConstants().primaryColor,
                size: 40,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
