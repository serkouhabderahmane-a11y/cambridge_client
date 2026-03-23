import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_clean/src/presentation/screens/home/welcomingscreen.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/location_search_text_field.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_button.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_field.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_field.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_button.dart';
class WelcomeFullScreen extends StatefulWidget {
  final VoidCallback onSave;

  const WelcomeFullScreen({
    Key? key,
    required this.onSave,
  }) : super(key: key);

  @override
  State<WelcomeFullScreen> createState() => _WelcomeFullScreenState();
}


class _WelcomeFullScreenState extends State<WelcomeFullScreen> {
  bool loading = true;
  // Language and country data
  List<LanguageItem> languagesList = [
    LanguageItem(id: 1, name: 'English'),
    LanguageItem(id: 2, name: 'Spanish'),
    LanguageItem(id: 3, name: 'French'),
    LanguageItem(id: 4, name: 'German'),
    LanguageItem(id: 5, name: 'Italian'),
    LanguageItem(id: 6, name: 'Portuguese'),
    LanguageItem(id: 7, name: 'Russian'),
    LanguageItem(id: 8, name: 'Arabic'),
    LanguageItem(id: 9, name: 'Chinese'),
    LanguageItem(id: 10, name: 'Japanese'),
  ];

  List<LanguageItem> countriesList = [
    LanguageItem(id: 1, name: 'Morocco'),
    LanguageItem(id: 2, name: 'France'),
    LanguageItem(id: 3, name: 'Spain'),
    LanguageItem(id: 4, name: 'Germany'),
    LanguageItem(id: 5, name: 'United States'),
    LanguageItem(id: 6, name: 'Canada'),
    LanguageItem(id: 7, name: 'Italy'),
    LanguageItem(id: 8, name: 'Brazil'),
    LanguageItem(id: 9, name: 'Japan'),
    LanguageItem(id: 10, name: 'China'),
  ];


  late TextEditingController tempPickupController;
  late TextEditingController tempCityController;
  late TextEditingController tempCountryController;
  late TextEditingController tempLanguageController;
  late TextEditingController tempPersonsController;

  double? pickupLat;
  double? pickupLng;
  double? cityLat;
  double? cityLng;

  List<String> tempLanguageNames = [];
  List<int> tempLanguageIds = [];
  List<int> tempCategoryIds = [];
  List<int> tempCountryIds = [];
  List<String> tempCountryNames = [];

  int currentStep = 0;
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final data = await _loadWelcomeData();

    tempPickupController =
        TextEditingController(text: data["pickupAddress"] ?? "");
    tempCityController =
        TextEditingController(text: data["city_destination"] ?? "");
    tempCountryController =
        TextEditingController(text: data["country"] ?? "");
final langs = List<String>.from(data["languages"] ?? []);

tempLanguageNames = langs;

// 🔥 rebuild IDs from names
tempLanguageIds = languagesList
    .where((l) => langs.contains(l.name))
    .map((l) => l.id)
    .toList();

tempLanguageController =
    TextEditingController(text: tempLanguageNames.join(", "));

    tempPersonsController =
        TextEditingController(text: data["persons"]?.toString() ?? "");

    pickupLat = data["pickupLat"];
    pickupLng = data["pickupLng"];
    cityLat = data["cityLat"];
    cityLng = data["cityLng"];

    tempLanguageNames = List<String>.from(data["languages"]);
if (tempPickupController.text.isNotEmpty &&
    tempCityController.text.isNotEmpty &&
    tempCountryController.text.isNotEmpty &&
    tempLanguageNames.isNotEmpty &&
    tempPersonsController.text.isNotEmpty) {
  currentStep = 3; // jump to Review
}

    setState(() => loading = false);
  }


  Future<Map<String, dynamic>> _loadWelcomeData() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      "pickupAddress": prefs.getString("pickup_address"),
      "pickupLat": prefs.getDouble("pickup_lat"),
      "pickupLng": prefs.getDouble("pickup_lng"),
      "city_destination": prefs.getString("city_destination"),
      "cityLat": prefs.getDouble("city_lat"),
      "cityLng": prefs.getDouble("city_lng"),
      "country": prefs.getString("country_name"),
      "languages": prefs.getStringList("language_names") ?? [],
      "persons": prefs.getInt("persons_count2"),
    };
  }

  // ================= HELPERS =================
  Widget _disabledPickerField({
    required BuildContext context,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType type = TextInputType.text,
  }) {
    return TextFieldWidget(
      controller: controller,
      maxLines: 1,
      textFieldWidth: MediaQuery.of(context).size.width,
      validationFunction: (_) {},
      hintText: hint,
      isEnabled: false,
      showIcon: true,
      icon: Icon(icon, color: ColorConstants().primaryColor),
      borderCircular: 10,
      filledColor: Colors.white,
      isPassword: false,
      textInputType: type,
      onValueChange: (_) {},
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: ColorConstants().primaryColor),
          const SizedBox(width: 8),
          Text(title,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _stepCard({required Widget child}) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: child,
      ),
    );
  }

  Widget _reviewRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(label,
                style:
                    TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          ),
          Expanded(
            child: Text(value.isEmpty ? "—" : value,
                style: const TextStyle(
                    fontSize: 14, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }
bool validateAll() {
  if (tempPickupController.text.isEmpty) {
    print("Pickup field is empty");
    return false;
  }

  if (pickupLat == null) {
    print("Pickup latitude is null");
    return false;
  }

  if (pickupLng == null) {
    print("Pickup longitude is null");
    return false;
  }
/*
  if (cityLat == null) {
    print("City latitude is null");
    return false;
  }

  if (cityLng == null) {
    print("City longitude is null");
    return false;
  }
*/
  if (tempCountryController.text.isEmpty) {
    print("Country field is empty");
    return false;
  }

  if (tempLanguageNames.isEmpty) {
    print("Language list is empty");
    return false;
  }

  if (tempPersonsController.text.isEmpty) {
    print("Persons field is empty");
    return false;
  }

  return true;
}

  Future<void> saveEverything() async {
    if (!validateAll()) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        backgroundColor: Colors.redAccent,
        content: Text("Please complete all fields."),
      ));
      return;
    }

    setState(() => isSaving = true);

    try {
      final preferencesService = PreferencesService(Dio());

      await preferencesService.savePreferences(
        country: tempCountryController.text,
        categories: tempCategoryIds,
        languages:
            tempLanguageNames.map((e) => e.toLowerCase()).toList(),
        pickupLat: pickupLat!,
        pickupLng: pickupLng!,
        dropLat: cityLat ?? 0,
        dropLng: cityLng??0,
        adultsCount:
            int.tryParse(tempPersonsController.text) ?? 1,
        kidsCount: 0,
      );

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString(
          'pickup_address', tempPickupController.text);
      await prefs.setDouble('pickup_lat', pickupLat!);
      await prefs.setDouble('pickup_lng', pickupLng!);

      await prefs.setString(
          'city_destination', tempCityController.text);
      await prefs.setDouble('city_lat', cityLat??0);
      await prefs.setDouble('city_lng', cityLng??0);

      await prefs.setString(
          'country_name', tempCountryController.text);
      await prefs.setStringList(
          'language_names', tempLanguageNames);
await prefs.setInt(
  'persons_count2',
  int.tryParse(tempPersonsController.text) ?? 1,
);

      Navigator.pop(context);
      widget.onSave();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        backgroundColor: Colors.redAccent,
        content:
            Text(e.toString().replaceAll("Exception: ", "")),
      ));
    }

    setState(() => isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(
          body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Complete Your Information")),
      body: Stepper(
        currentStep: currentStep,
        onStepTapped: (i) => setState(() => currentStep = i),
        controlsBuilder: (context, _) {
          final isLast = currentStep == 3;
          return Row(
            children: [
              ElevatedButton(
                onPressed: isSaving
                    ? null
                    : () async {
                        if (!isLast) {
                          setState(() => currentStep++);
                        } else {
                          await saveEverything();
                        }
                      },
                child: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child:
                            CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(isLast ? "Save" : "Next"),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: () {
                  if (currentStep == 0) {
                    Navigator.pop(context);
                  } else {
                    setState(() => currentStep--);
                  }
                },
                child:
                    Text(currentStep == 0 ? "Cancel" : "Back"),
              ),
            ],
          );
        },

        // 🔥 YOUR STEPS — COPIED 1:1
        steps: [
          Step(
            title: const Text("Locations"),
            content: _stepCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle("Pickup location",
                      Icons.location_on_outlined),
                  LocationSearchTextFieldWidget(
                    controller: tempPickupController,
                    pickupLocation: true,
                    onLocationSelected: (location) {
                      setState(() {
                        tempPickupController.text =
                            location.address ?? '';
                        pickupLat = location.latitude;
                        pickupLng = location.longitude;
                      });
                    },
                  ),
                 /* const SizedBox(height: 24),
                  _sectionTitle("Destination city",
                      Icons.flag_outlined),
                  LocationSearchTextFieldWidget(
                    controller: tempCityController,
                    pickupLocation: false,
                    onLocationSelected: (location) {
                      setState(() {
                        tempCityController.text =
                            location.address ?? '';
                        cityLat = location.latitude;
                        cityLng = location.longitude;
                      });
                    },
                  ),*/
                ],
              ),
            ),
          ),
          Step(
            title: const Text("Origin"),
            content: _stepCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle("Country of origin",
                      Icons.public),
                  GestureDetector(
                    onTap: () =>
                        _showSelectableBottomSheet(
                      context,
                      countriesList,
                      "Select Country",
                      tempCountryIds,
                      tempCountryNames,
                      tempCountryController,
                      singleSelection: true,
                    ),
                    child: _disabledPickerField(
                      context: context,
                      controller: tempCountryController,
                      hint: "Select country",
                      icon: Icons.flag_outlined,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _sectionTitle("Languages spoken",
                      Icons.language),
                  GestureDetector(
                    onTap: () =>
                        _showSelectableBottomSheet(
                      context,
                      languagesList,
                      "Select Languages",
                      tempLanguageIds,
                      tempLanguageNames,
                      tempLanguageController,
                      singleSelection: false,
                    ),
                    child: _disabledPickerField(
                      context: context,
                      controller: tempLanguageController,
                      hint: "Select languages",
                      icon: Icons.language,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Step(
            title: const Text("Preferences"),
            content: _stepCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle("Group size",
                      Icons.people_outline),
                  GestureDetector(
                    onTap: () =>
                        _showPersonsBottomSheet(
                            context,
                            tempPersonsController),
                    child: _disabledPickerField(
                      context: context,
                      controller: tempPersonsController,
                      hint: "Number of persons",
                      icon: Icons.people_outline,
                      type: TextInputType.number,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Step(
            title: const Text("Review"),
            content: _stepCard(
              child: Column(
                crossAxisAlignment:
                    CrossAxisAlignment.start,
                children: [
                  _sectionTitle("Summary",
                      Icons.check_circle_outline),
                  _reviewRow("Pickup",
                      tempPickupController.text),
                 /* _reviewRow("City",
                      tempCityController.text),*/
                  _reviewRow("Country",
                      tempCountryController.text),
                  _reviewRow("Languages",
                      tempLanguageNames.join(", ")),
                  _reviewRow("Persons",
                      tempPersonsController.text),
            
                ],
              ),
            ),
          ),
        ],
      ),
    );
  } void _showPersonsBottomSheet(
    BuildContext context,
    TextEditingController personsController,
  ) {
final existing = int.tryParse(personsController.text) ?? 0;
int adults = existing;
int children = 0;


    print("🟢 OPEN PERSONS BOTTOM SHEET");
    print("Initial controller value: ${personsController.text}");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  /// CLOSE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          print("🔴 Bottom sheet closed without saving");
                          Navigator.pop(context);
                        },
                        child: const CircleAvatar(
                          radius: 14,
                          backgroundColor: Color(0xFFF2F2F2),
                          child:
                              Icon(Icons.close, size: 16, color: Colors.black),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 10),

                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Number of persons",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: responsiveFontSize15,
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  /// ADULTS
                  _buildCounterRow(
                    "Adults",
                    adults,
                    () {
                      if (adults > 0) {
                        setState(() => adults--);
                        print("Adults decreased: $adults");
                      }
                    },
                    () {
                      setState(() => adults++);
                      print("Adults increased: $adults");
                    },
                  ),

                  const SizedBox(height: 20),

                  /// CHILDREN
                  _buildCounterRow(
                    "Children",
                    children,
                    () {
                      if (children > 0) {
                        setState(() => children--);
                        print("Children decreased: $children");
                      }
                    },
                    () {
                      setState(() => children++);
                      print("Children increased: $children");
                    },
                  ),

                  const SizedBox(height: 30),

                  /// SAVE
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4A90E2),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40),
                        ),
                      ),
                      onPressed: () {
                        final total = adults + children;

                        print("🟢 SAVE PRESSED");
                        print("Adults: $adults");
                        print("Children: $children");
                        print("Total persons: $total");

                        personsController.text = total.toString();

                        print("Controller updated → ${personsController.text}");

                        Navigator.pop(context);
                      },
                      child: Text(
                        "Save",
                        style: TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: responsiveFontSize15,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCounterRow(
      String label, int count, VoidCallback onRemove, VoidCallback onAdd) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label,
            style: TextStyle(
                fontSize: responsiveFontSize15,
                color: const Color(0xFF1A2B47),
                fontWeight: FontWeight.w500)),
        Row(
          children: [
            _roundIconButton(Icons.remove, onRemove),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text("$count",
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: responsiveFontSize15)),
            ),
            _roundIconButton(Icons.add, onAdd),
          ],
        ),
      ],
    );
  }

  Widget _roundIconButton(IconData icon, VoidCallback onPressed) =>
      GestureDetector(
        onTap: onPressed,
        child: Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFF2F2F2),
          ),
          padding: const EdgeInsets.all(6),
          child: Icon(icon, size: 18, color: Colors.black),
        ),
      );

  Widget _buildLabel(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 6.0),
        child: Text(text,
            style: TextStyle(
                fontWeight: FontWeight.w600, fontSize: responsiveFontSize15)),
      );

  void _showSelectableBottomSheet(
    BuildContext context,
    List<LanguageItem> items,
    String title,
    List<int> selectedIds,
    List<String> selectedNames,
    TextEditingController controller, {
    bool singleSelection = false,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(builder: (context, setState) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18)),
                const SizedBox(height: 16),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: items.map((item) {
                        final isSelected = selectedIds.contains(item.id);
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              if (singleSelection) {
                                selectedIds.clear();
                                selectedNames.clear();
                              }
                              if (isSelected) {
                                selectedIds.remove(item.id);
                                selectedNames.remove(item.name);
                              } else {
                                selectedIds.add(item.id);
                                selectedNames.add(item.name);
                              }
                              controller.text = selectedNames
                                  .join(singleSelection ? "" : ", ");
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(item.name,
                                    style: TextStyle(
                                        fontSize: responsiveFontSize15)),
                                Container(
                                  width: 24,
                                  height: 24,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? ColorConstants()
                                            .primaryColor
                                            .withOpacity(0.2)
                                        : Colors.transparent,
                                    border: Border.all(
                                      color: isSelected
                                          ? ColorConstants().primaryColor
                                          : Colors.grey.shade400,
                                    ),
                                  ),
                                  child: isSelected
                                      ? Icon(Icons.check,
                                          size: 16,
                                          color: ColorConstants().primaryColor)
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  onPressed: () {
                    controller.text =
                        selectedNames.join(singleSelection ? "" : ", ");
                    Navigator.pop(context);
                  },
                  text: 'Confirm',
                  fontSize: responsiveFontSize20,
                  padding: responsivePadding15,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                ),
              ],
            ),
          );
        });
      },
    );
  }

}
