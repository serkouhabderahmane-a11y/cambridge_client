import 'package:canbridge_clean/src/data/models/gig_model.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

double responsivePadding5 = 5;
double responsivePadding10 = 10;
double responsivePadding15 = 15;

double responsivePadding20 = 20;

double responsiveFontSize10 = 10;
double responsiveFontSize11 = 11;
double responsiveFontSize12 = 12;
double responsiveFontSize13 = 13;
double responsiveFontSize14 = 14;
double responsiveFontSize15 = 15;
double responsiveFontSize16 = 16;
double responsiveFontSize17 = 17;
double responsiveFontSize18 = 18;
double responsiveFontSize19 = 19;
double responsiveFontSize20 = 20;
double responsiveFontSize21 = 21;
double responsiveFontSize22 = 22;
double responsiveFontSize23 = 23;
double responsiveFontSize24 = 24;
double responsiveFontSize30 = 30;

class Constants {
  String token = "";
  List<GigModel> gigs = [];

  String getDisplayName(String? name) {
    if (name == null || name.isEmpty) return name ?? '';
    final normalized = name.toLowerCase().trim();
    
    const displayNames = {
      'all services': 'All Services',
      'airport pickup': 'Airport Pick Up',
      'paper service': 'Paper Service',
      'accommodation assistance': 'Rental Search Assistance',
      'rental services': 'Stay at my home',
      'ride': 'Ride Service',
      'others': 'Others',
      'other services': 'Other Services',
    };
    
    return displayNames[normalized] ?? name;
  }
String getOriginalName(String? displayName) {
  if (displayName == null || displayName.isEmpty) return displayName ?? '';
  final normalized = displayName.toLowerCase().trim();

  const reverseDisplayNames = {
    'all services': 'all services',
    'airport pick up': 'airport pickup',
    'paper service': 'paper service',
    'rental search assistance': 'accommodation assistance',
    'stay at my home': 'rental services',
    'ride service': 'ride',
    'others': 'others',
    'other services': 'other services',
  };

  return reverseDisplayNames[normalized] ?? displayName;
}
  String getIconForService(String service) {
    print("------------------" + service.toLowerCase());
    switch (service.toLowerCase()) {
      case "all services":
        return "assets/images/Xr.png";
      case "airport pickup":
        return "assets/images/fD4ZHR.png";
      case "paper service":
        return "assets/images/Group (7).png";
      case "accommodation assistance":
        return "assets/images/abdP9.png";

      case "rental services":
        return "assets/images/home10.png";
      case "ride":
        return "assets/images/ride.png";
      case "others":
        return "assets/images/others.png";
      default:
        return "assets/images/others.png"; // Fallback
    }
  }

  List services = [
    {
      "title": "Visa Application Assistance",
      "description":
          "Immigration services often guide applicants through the visa process by helping with document preparation, ensuring accuracy, and advising on the correct visa type (e.g., work, study, tourist). They help avoid common mistakes that could delay processing and provide support in navigating complex visa requirements.",
      "sub_services": [
        {
          "title": "Initial Eligibility Assessment",
          "description":
              "Reviewing the applicant’s qualifications to determine the most suitable visa type.",
          "mile_stone": [
            {
              "title": "Initial Assessment Completed",
              "description":
                  "Eligibility and visa type determined based on personal qualifications."
            }
          ]
        },
        {
          "title": "Document Preparation and Review",
          "description":
              "Helping gather required documents, completing application forms, and verifying accuracy.",
          "mile_stone": [
            {
              "title": "Application Submitted",
              "description":
                  "All documents and application forms have been prepared, verified, and submitted."
            }
          ]
        },
      ]
    },
    {
      "title": "Work Permit and Residency Application",
      "description":
          "For individuals looking to work or reside long-term in a new country, immigration services offer assistance with work permits and residency applications. This includes eligibility assessment, help with paperwork, and ongoing support through the application process to increase the chances of approval.",
      "sub_services": [
        {
          "title": "Job Offer Verification",
          "description":
              "For employment-based permits, verifying the job offer and ensuring compliance with local regulations.",
          "mile_stone": [
            {
              "title": "Job Offer Confirmed (If applicable)",
              "description":
                  "Job offer is confirmed and meets the country's work permit requirements."
            }
          ]
        },
      ]
    },
    {
      "title": "Citizenship Application Support",
      "description":
          "Immigration providers assist with citizenship applications for those seeking to permanently settle in a country. This service often includes preparing for citizenship tests, gathering required documents, and providing legal advice on the eligibility criteria, as well as guidance throughout each stage of the naturalization process.",
      "sub_services": [
        {
          "title": "Naturalization Eligibility Assessment",
          "description":
              "Reviewing eligibility based on residency duration, language proficiency, and other legal requirements.",
          "mile_stone": [
            {
              "title": "Eligibility Confirmed",
              "description":
                  "The applicant meets the criteria for naturalization, including residency and other requirements."
            }
          ]
        },
      ]
    },
  ];

  updateResponsiveVariables(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    responsivePadding5 = 5 * (screenWidth / 500);
    responsivePadding10 = 10 * (screenWidth / 500);
    responsivePadding15 = 15 * (screenWidth / 500);
    responsivePadding20 = 20 * (screenWidth / 500);

    responsiveFontSize10 = 10 * (screenHeight / 850);
    responsiveFontSize11 = 11 * (screenHeight / 850);
    responsiveFontSize12 = 12 * (screenHeight / 850);
    responsiveFontSize13 = 13 * (screenHeight / 850);
    responsiveFontSize14 = 14 * (screenHeight / 850);
    responsiveFontSize15 = 15 * (screenHeight / 850);
    responsiveFontSize16 = 16 * (screenHeight / 850);
    responsiveFontSize17 = 17 * (screenHeight / 850);
    responsiveFontSize18 = 18 * (screenHeight / 850);
    responsiveFontSize19 = 19 * (screenHeight / 850);
    responsiveFontSize20 = 20 * (screenHeight / 850);
    responsiveFontSize21 = 21 * (screenHeight / 850);
    responsiveFontSize22 = 22 * (screenHeight / 850);
    responsiveFontSize23 = 23 * (screenHeight / 850);
    responsiveFontSize24 = 24 * (screenHeight / 850);
    responsiveFontSize30 = 30 * (screenHeight / 850);
  }
}

String formatStatus(String status) {
  if (status.isEmpty) return status;

  return status
      .replaceAll('_', ' ')
      .toLowerCase()
      .split(' ')
      .map((word) =>
          word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : '')
      .join(' ');
}

class ServiceDisplayName extends StatelessWidget {
  final String? name;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;

  const ServiceDisplayName(
    this.name, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      Constants().getDisplayName(name),
      style: style,
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }
}
