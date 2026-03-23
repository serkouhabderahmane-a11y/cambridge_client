import 'package:canbridge_clean/src/presentation/widgets/heading.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_pdfview/flutter_pdfview.dart' as pdf;

import '../../../main.dart';
import '../../core/color_constants.dart';
import '../../data/models/order_detail_response_model.dart';

class ContractDocumentWidget extends StatelessWidget {
  final String completionDate;
  final String status;
  final String title;
  // final String proof;

  const ContractDocumentWidget({
    super.key,
    required this.title,
    required this.completionDate,
    required this.status,
    // required this.proof,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(
          left: responsivePadding20,
          right: responsivePadding20,
          top: responsivePadding10,
          bottom: responsivePadding10),
      padding: EdgeInsets.all(responsivePadding20),
      decoration: BoxDecoration(
          color: ColorConstants().white,
          borderRadius: BorderRadius.circular(10),
          boxShadow: [
            BoxShadow(
              offset: const Offset(0, 0),
              blurRadius: 9,
              spreadRadius: 1,
              color: ColorConstants().secondaryColor.withOpacity(0.25),
            )
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          HeadingWidget(title: title, color: ColorConstants().primaryColor),
          const SizedBox(
            height: 5,
          ),
          Row(
            children: [
              Text(
                status,
                style: TextStyle(
                    color: ColorConstants().secondaryColor,
                    fontWeight: FontWeight.w500,
                    fontSize: responsiveFontSize14),
              ),
              const SizedBox(
                width: 20,
              ),
              Container(
                padding: EdgeInsets.only(
                    left: responsivePadding20,
                    right: responsivePadding20,
                    top: responsivePadding10,
                    bottom: responsivePadding10),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: ColorConstants().secondaryColor.withOpacity(0.2)),
                child: Text(
                  completionDate,
                  style: TextStyle(
                    color: ColorConstants().secondaryColor,
                    fontWeight: FontWeight.w400,
                    fontSize: responsiveFontSize14,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          // proof.isEmpty || proof == ""
          //     ? Center(
          //         child: Text(
          //           "No proof has been shared",
          //           style: TextStyle(
          //               color: ColorConstants().secondaryColor,
          //               fontSize: responsiveFontSize12,
          //               fontWeight: FontWeight.w400),
          //         ),
          //       )
          //     : Container(
          //         height: 200,
          //         width: double.infinity,
          //         margin: const EdgeInsets.only(top: 10),
          //         child: proof.toString().endsWith('.pdf')
          //             ? pdf.PDFView(
          //                 filePath: proof,
          //                 enableSwipe: true,
          //                 swipeHorizontal: true,
          //                 autoSpacing: false,
          //                 pageFling: true,
          //               )
          //             // Show image if proof is not a PDF
          //             : Image.network(
          //                 proof,
          //                 fit: BoxFit.cover,
          //               ),
          //       ),
        ],
      ),
    );
  }
}

// class ContractDocumentWidget2 extends StatelessWidget {
//   ContractDocumentWidget2({
//     super.key,
//     required this.title,
//   });
//
//   final String title;
//   final String status;
//   final String completionDate;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: EdgeInsets.only(
//         left: responsivePadding20,
//         right: responsivePadding20,
//         top: responsivePadding10,
//         bottom: responsivePadding10,
//       ),
//       padding: EdgeInsets.all(
//         responsivePadding20,
//       ),
//       decoration: BoxDecoration(
//           color: ColorConstants().white,
//           borderRadius: BorderRadius.circular(10),
//           boxShadow: [
//             BoxShadow(
//               offset: const Offset(0, 0),
//               blurRadius: 9,
//               spreadRadius: 1,
//               color: ColorConstants().secondaryColor.withOpacity(0.25),
//             )
//           ]),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           HeadingWidget(title: title, color: ColorConstants().primaryColor),
//           const SizedBox(
//             height: 5,
//           ),
//           Row(
//             children: [
//               Text(
//                 "Completed",
//                 style: TextStyle(
//                     color: ColorConstants().secondaryColor,
//                     fontWeight: FontWeight.w500,
//                     fontSize: responsiveFontSize14),
//               ),
//               const SizedBox(
//                 width: 20,
//               ),
//               Container(
//                 padding: EdgeInsets.only(
//                     left: responsivePadding20,
//                     right: responsivePadding20,
//                     top: responsivePadding10,
//                     bottom: responsivePadding10),
//                 decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(10),
//                     color: ColorConstants().secondaryColor.withOpacity(0.2)),
//                 child: Text(
//                   "Due by Oct 20 2024",
//                   style: TextStyle(
//                       color: ColorConstants().secondaryColor,
//                       fontWeight: FontWeight.w400,
//                       fontSize: responsiveFontSize14),
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(
//             height: 20,
//           ),
//           Container(
//             height: 120,
//             decoration: BoxDecoration(
//                 image: const DecorationImage(
//                   image: AssetImage("assets/images/document.jpeg"),
//                   fit: BoxFit.cover,
//                 ),
//                 borderRadius: BorderRadius.circular(10),
//                 border: Border.all(
//                     color: ColorConstants().secondaryColor.withOpacity(0.2))),
//             alignment: Alignment.center,
//             child: const Text(
//               "Document",
//               style: TextStyle(
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
