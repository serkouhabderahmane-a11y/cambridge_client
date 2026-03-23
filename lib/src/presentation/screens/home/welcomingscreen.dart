import 'package:canbridge_clean/main.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/location_search_text_field.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_button.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Welcomepage extends StatefulWidget {
  final Future<void> Function({
    List<int>? category,
    List<int>? language,
    double? latitude,
    double? longitude,
    double? minPrice,
    double? maxPrice,
  }) onConfirm;

  const Welcomepage({
    super.key,
    required this.onConfirm,
  });

  @override
  _WelcomepageState createState() => _WelcomepageState();
}

class _WelcomepageState extends State<Welcomepage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController pickupController = TextEditingController();
  final TextEditingController countryController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController languageController = TextEditingController();
  final TextEditingController personsCountController = TextEditingController();

  double? latitude;
  double? longitude;
  double? minPrice;
  double? maxPrice;
  List<int>? selectedCategories;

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

  List<String> selectedLanguageNames = [];
  List<int> selectedLanguageIds = [];
  List<String> selectedCountryNames = [];
  List<int> selectedCountryIds = [];

  @override
  void initState() {
    super.initState();
    _loadSavedData();
  }

  Future<void> _loadSavedData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      pickupController.text = prefs.getString('pickup_address') ?? '';
      countryController.text = prefs.getString('country_origin') ?? '';
      cityController.text = prefs.getString('city_destination') ?? '';
      languageController.text = prefs.getString('languages') ?? '';
      personsCountController.text =
          (prefs.getInt('persons_count2') ?? 0).toString();
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('pickup_address', pickupController.text);
    await prefs.setString('country_origin', countryController.text);
    await prefs.setString('city_destination', cityController.text);
    await prefs.setString('languages', languageController.text);
    await prefs.setString('persons_count', personsCountController.text);
  }

  @override
  void dispose() {
    pickupController.dispose();
    countryController.dispose();
    cityController.dispose();
    languageController.dispose();
    personsCountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        leading: const BackButton(),
        title: const Text("Other details"),
        centerTitle: true,
        elevation: 0,
      ),
      body: Form(
        key: _formKey,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildLabel("Pickup address"),
              LocationSearchTextFieldWidget(
                controller: pickupController, disablePadding: true,
                pickupLocation:
                    true, // You can change this flag depending on your logic
                onLocationSelected: (location) {
                  latitude = location.latitude;
                  longitude = location.longitude;
                  print("Selected Pickup Address: ${location}");
                },
              ),
              const SizedBox(height: 16),
              _buildLabel("City destination"),
             /* LocationSearchTextFieldWidget(
                disablePadding: true,
                controller: cityController,
                pickupLocation: false,
                onLocationSelected: (location) {
                  print("Selected Destination City: ${location}");
                },
              ),
              const SizedBox(height: 16),*/
              _buildLabel("Country of origin"),
              GestureDetector(
                onTap: () => _showSelectableBottomSheet(
                  context,
                  countriesList,
                  "Select Country of Origin",
                  selectedCountryIds,
                  selectedCountryNames,
                  countryController,
                  singleSelection: true, // only one country
                ),
                child: TextFieldWidget(
                  hintText: "Select your country",
                  controller: countryController,
                  isPassword: false,
                  validationFunction: _basicValidation,
                  textInputType: TextInputType.text,
                  textFieldWidth: MediaQuery.of(context).size.width,
                  onValueChange: (value) {},
                  maxLines: 1,
                  borderCircular: 10,
                  icon: Icon(Icons.flag_outlined,
                      color: ColorConstants().primaryColor),
                  showIcon: true,
                  isEnabled: false,
                  filledColor: ColorConstants().white,
                ),
              ),
              const SizedBox(height: 16),
              _buildLabel("Languages"),
              GestureDetector(
                onTap: () => _showSelectableBottomSheet(
                  context,
                  languagesList,
                  "Select Preferred Languages",
                  selectedLanguageIds,
                  selectedLanguageNames,
                  languageController,
                  singleSelection: false,
                ),
                child: TextFieldWidget(
                  hintText: "Select preferred languages",
                  controller: languageController,
                  isPassword: false,
                  validationFunction: _basicValidation,
                  textInputType: TextInputType.text,
                  textFieldWidth: MediaQuery.of(context).size.width,
                  onValueChange: (value) {},
                  maxLines: 1,
                  borderCircular: 10,
                  icon: Icon(Icons.language,
                      color: ColorConstants().primaryColor),
                  showIcon: true,
                  isEnabled: false,
                  filledColor: ColorConstants().white,
                ),
              ),
              const SizedBox(height: 16),
              _buildLabel("Number of passangers"),
              GestureDetector(
                onTap: () => _showPersonsBottomSheet(context),
                child: TextFieldWidget(
                  hintText: "Number of passangers",
                  controller: personsCountController,
                  isPassword: false,
                  validationFunction: _basicValidation,
                  textInputType: TextInputType.number,
                  textFieldWidth: MediaQuery.of(context).size.width,
                  onValueChange: (value) {},
                  maxLines: 1,
                  borderCircular: 10,
                  icon: Icon(Icons.people_outline,
                      color: ColorConstants().primaryColor),
                  showIcon: true,
                  isEnabled: false,
                  filledColor: ColorConstants().white,
                ),
              ),
              const Spacer(),
              Consumer(builder: (context, ref, child) {
                return TextButtonWidget(
                  buttonWidth: MediaQuery.of(context).size.width,
                  onPressed: () async {
                    FocusScope.of(context).unfocus();
                    if (_formKey.currentState!.validate()) {
                      await _saveData();
                      _showLoadingDialog();

                      await widget.onConfirm(
                        category: selectedCategories ?? [1, 2, 3],
                        language: selectedLanguageIds,
                        latitude: latitude,
                        longitude: longitude,
                        minPrice: minPrice,
                        maxPrice: maxPrice,
                      );

                      _hideLoadingDialog();
                      if (mounted) Navigator.pop(context);
                    }
                  },
                  text: 'Confirm',
                  fontSize: responsiveFontSize20,
                  padding: responsivePadding15,
                  hasShadow: false,
                  isFilled: true,
                  buttonColor: ColorConstants().primaryColor,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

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

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
  }

  void _hideLoadingDialog() {
    Navigator.of(context, rootNavigator: true).pop();
  }

  String? _basicValidation(String? value) =>
      value == null || value.isEmpty ? 'This field is required' : null;

  void _showPersonsBottomSheet(BuildContext context) {
    int adults = 0;
    int children = 0;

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
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(mainAxisAlignment: MainAxisAlignment.end, children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const CircleAvatar(
                      radius: 14,
                      backgroundColor: Color(0xFFF2F2F2),
                      child: Icon(Icons.close, size: 16, color: Colors.black),
                    ),
                  )
                ]),
                const SizedBox(height: 10),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text("Number of persons",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: responsiveFontSize15)),
                ),
                const SizedBox(height: 20),
                _buildCounterRow("Adults", adults, () {
                  if (adults > 0) setState(() => adults--);
                }, () => setState(() => adults++)),
                const SizedBox(height: 20),
                _buildCounterRow("Children", children, () {
                  if (children > 0) setState(() => children--);
                }, () => setState(() => children++)),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A90E2),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(40)),
                    ),
                    onPressed: () {
                      personsCountController.text =
                          (adults + children).toString();
                      Navigator.pop(context);
                    },
                    child: Text("Save",
                        style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: responsiveFontSize15,
                            color: Colors.white)),
                  ),
                ),
              ],
            ),
          );
        });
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
}

class LanguageItem {
  final int id;
  final String name;
  LanguageItem({required this.id, required this.name});
}
