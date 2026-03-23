import 'dart:convert';

import 'package:canbridge_clean/src/core/logout.dart';
import 'package:canbridge_clean/src/core/question.dart';
import 'package:canbridge_clean/src/data/models/add_service_response_model.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';
import 'package:canbridge_clean/src/data/network_repo/network_endpoints.dart';
import 'package:canbridge_clean/src/dependency_injection/di.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home_controller.dart';
import 'package:canbridge_clean/src/presentation/screens/home/welcome.dart';
import 'package:canbridge_clean/src/presentation/screens/home/welcomingscreen.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/filer.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/location_search_text_field.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/service_card.dart';
import 'package:canbridge_clean/src/presentation/widgets/customappbar.dart';
import 'package:canbridge_clean/src/presentation/widgets/full_screen_loader.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_button.dart';
import 'package:canbridge_clean/src/presentation/widgets/text_field.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_svg/svg.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../main.dart';
import '../../../core/color_constants.dart';
import '../../../data/storage/storage_keys.dart';
import '../../../dependency_injection/di_repo.dart';
import '../../widgets/drawer/drawer.dart';
import '../../widgets/no_data_found_widget.dart';
import '../profile/profile.dart';
import 'dart:math';

double calculateDistanceKm(double lat1, double lon1, double lat2, double lon2) {
  const R = 6371; // Earth radius in kilometers
  final dLat = _deg2rad(lat2 - lat1);
  final dLon = _deg2rad(lon2 - lon1);

  final a = sin(dLat / 2) * sin(dLat / 2) +
      cos(_deg2rad(lat1)) * cos(_deg2rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);

  final c = 2 * atan2(sqrt(a), sqrt(1 - a));
  return R * c; // distance in km
}

double _deg2rad(double deg) => deg * (pi / 180);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  static const routeName = "/Home-Screen";

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Controllers
  final TextEditingController searchController = TextEditingController();
  final TextEditingController minPriceController = TextEditingController();
  final TextEditingController maxPriceController = TextEditingController();

  // State variables
  List<int> service = [];
  List<String> language = [];
  String lat = "0";
  String long = "0";
  String filterdate = "";
  String date = DateTime.now().toString().split(" ")[0];
  String selectedDrawerItem = "Home";
  String tab = "Home";
  bool servicesLoading = false;
  List<ServicesData> allServicesData = []; // Replace with your model list
  String searchQuery = "";
  String selectedService = "All";
  List<ServicesData> filteredServices = [];
  void _filterByService(String serviceName) {
    setState(() {
      selectedService = serviceName;
      print(serviceName);
      filteredServices = allServicesData.where((service) {
        // Ensure subServices is not null or empty
        if (service.subServices == null || service.subServices!.isEmpty) {
          return false;
        }

        // Check if *any* subService category name matches the filter
        return service.subServices!.any((subService) =>
            subService.category?.name
                ?.toLowerCase()
                .contains(serviceName.toLowerCase()) ??
            false);
      }).toList();
    });
  }

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void updateDate(String newDate) => setState(() => date = newDate);
  void updateService(List<int> newService) =>
      setState(() => service = newService);
  void updateLanguage(List<String> newLanguage) =>
      setState(() => language = newLanguage);
  void updateDrawerItem(String drawerItem) =>
      setState(() => selectedDrawerItem = drawerItem);
  void updateTab(String newTab) => setState(() => tab = newTab);

  Map<String, dynamic> getFiltersJson() {
    Map<String, dynamic> filters = {};
    if (searchController.text.isNotEmpty) {
      filters["search"] = searchController.text;
    }
    if (minPriceController.text.isNotEmpty) {
      filters["min_price"] = minPriceController.text;
    }
    if (maxPriceController.text.isNotEmpty) {
      filters["max_price"] = maxPriceController.text;
    }
    if (service.isNotEmpty) {
      for (int i = 0; i < service.length; i++) {
        filters["category[$i]"] = service[i];
      }
    }
    if (language.isNotEmpty &&
        !(language.length == 1 && language[0] == "All")) {
      filters["language"] = language.join(",");
    }
    if (lat != "0") filters["latitude"] = lat;
    if (long != "0") filters["longitude"] = long;
    if (filterdate.isNotEmpty) filters["filter_date"] = filterdate;
    return filters;
  }

  List<Category> categories = [];
  bool isCategoriesLoading = false;
  Future<void> fetchAndFillCategories() async {
    print("🟡 [fetchAndFillCategories] START");

    setState(() {
      isCategoriesLoading = true;
    });
    print("⏳ isCategoriesLoading = true");

    try {
      final url = NetworkEndPoints().getCategoriesEndPoint();
      print("🌍 Categories API URL: $url");

      print("📡 Sending HTTP GET request...");
      final response = await http.get(Uri.parse(url));

      print("📬 Response received");
      print("📊 Status code: ${response.statusCode}");
      print("📄 Raw body: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        print("✅ Success status code");

        final jsonData = jsonDecode(response.body);
        print("🧩 JSON decoded successfully");
        print("🔑 Top-level keys: ${jsonData.keys}");

        final List data = jsonData['data'];
        print("📦 'data' field found");
        print("📦 Number of categories: ${data.length}");

        categories = [];
        for (var item in data) {
          try {
            final category = Category.fromJson(item);
            categories.add(category);
            print("➕ Category added: id=${category.id}, name=${category.name}");
          } catch (e) {
            print("⚠️ Failed to parse category item: $item");
            print("⚠️ Parsing error: $e");
          }
        }

        setState(() {
          isCategoriesLoading = false;
        });

        print("✅ Categories state updated");
        print("📊 Total categories loaded: ${categories.length}");
        print("⏹ isCategoriesLoading = false");

        print("➡️ Calling _checkUserLocationData()");
        _checkUserLocationData();

        print("🟢 [fetchAndFillCategories] END (SUCCESS)");
      } else {
        print("❌ API returned error status");
        print("❌ Status code: ${response.statusCode}");
        print("❌ Response body: ${response.body}");

        setState(() {
          isCategoriesLoading = false;
        });

        print("⏹ isCategoriesLoading = false");
        print("🟢 [fetchAndFillCategories] END (API ERROR)");
      }
    } catch (error, stackTrace) {
      print("🔥 EXCEPTION in fetchAndFillCategories");
      print("🔥 Error: $error");
      print("🔥 StackTrace: $stackTrace");

      setState(() {
        isCategoriesLoading = false;
      });

      print("⏹ isCategoriesLoading = false");

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong while fetching categories."),
        ),
      );

      print("🟢 [fetchAndFillCategories] END (EXCEPTION)");
    }
  }

  Future<void> fetchAndFillGigs({
    List<int>? category,
    List<int>? language,
    double? latitude,
    double? longitude,
    double? minPrice,
    double? maxPrice,
    double? distance, // ✅ Added optional distance parameter
  }) async {
    print("\n=== 🟦 fetchAndFillGigs() CALLED ===");
    print("Category IDs: $category");
    print("Language IDs: $language");
    print("Latitude: $latitude | Longitude: $longitude");
    print("Min price: $minPrice | Max price: $maxPrice");
    print("Distance: $distance");

    setState(() {
      servicesLoading = true;
    });
    print("servicesLoading set to TRUE");

    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      print("SharedPreferences instance retrieved.");

      String? token = prefs.getString('tokenClient');
      print(
          "Token found: ${token != null && token.isNotEmpty ? '✅ YES' : '❌ NO'}");

      if (token == null || token.isEmpty) {
        print("❌ No token found — aborting fetch.");
        setState(() => servicesLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Authentication token not found.")),
        );
        return;
      }

      final Map<String, String> requestHeader = {
        "Accept": "application/json",
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      print("✅ Request headers prepared: $requestHeader");

      // Build query parameters
      final Map<String, dynamic> queryParams = {};

      if (category != null && category.isNotEmpty) {
        for (int i = 0; i < category.length; i++) {
          queryParams['category[$i]'] = category[i].toString();
        }
      }

      if (language != null && language.isNotEmpty) {
        for (int i = 0; i < language.length; i++) {
          queryParams['languages[$i]'] = language[i].toString();
        }
      }
      queryParams['use_preferences'] = "1";

      if (latitude != null) queryParams['latitude'] = latitude.toString();
      if (longitude != null) queryParams['longitude'] = longitude.toString();
      if (minPrice != null) queryParams['min_price'] = minPrice.toString();
      if (maxPrice != null) queryParams['max_price'] = maxPrice.toString();

      // ✅ Add distance only if provided
      if (distance != null) queryParams['distance'] = distance.toString();
      //queryParams['distance'] = "120".toString();

      print("✅ Final query parameters: $queryParams");

      final String baseUrl = NetworkEndPoints().getGigsEndPoint();
      final uri = Uri.parse(baseUrl).replace(queryParameters: queryParams);
      print("🌍 Final request URL: $uri");

      print("🚀 Sending GET request...");
      final response = await http.get(uri, headers: requestHeader);
      print("📩 Response received. Status code: ${response.statusCode}");

      if (response.statusCode == 200) {
        print("✅ 200 OK — parsing JSON...");
        final jsonData = jsonDecode(response.body);

        if (jsonData['data'] is List) {
          print("📦 JSON data contains ${jsonData['data']} items.");
        } else {
          print("⚠️ jsonData['data'] is not a List: ${jsonData['data']}");
        }

        setState(() {
          allServicesData = (jsonData['data'] as List)
              .map((item) => ServicesData.fromJson(item))
              .toList();
          filteredServices = allServicesData;
          servicesLoading = false;
        });

        print("✅ Services loaded: ${allServicesData.length}");
        fetchAndFillCategories();
      } else {
        if (await handleUnauthorizedResponse(
          statusCode: response.statusCode,
          context: context,
        )) {
          setState(() => servicesLoading = false);
          return; // ⛔ stop execution
        }
        print("❌ Error ${response.statusCode} — response body:");
        print(response.body);
        setState(() => servicesLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content:
                Text("Error ${response.statusCode}: Failed to load services"),
          ),
        );
      }
    } catch (error, stackTrace) {
      setState(() => servicesLoading = false);
      print("💥 Exception caught:");
      print("Error: $error");
      print("Stack trace:\n$stackTrace");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Something went wrong while fetching services."),
        ),
      );
    } finally {
      print("🔚 fetchAndFillGigs() completed.\n");
    }
  }

  @override
  void initState() {
    super.initState();

    fetchAndFillGigs();
  }

  Future<void> _checkUserLocationData() async {
    final prefs = await SharedPreferences.getInstance();
    final pickup = prefs.getString('pickup_address') ?? '';
   // final city = prefs.getString('city_destination') ?? '';

    // ✅ If either field is empty → show dialog
    if (pickup.isEmpty  ) {
     Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => WelcomeFullScreen(
      onSave: () {
        fetchAndFillGigs(); // callback to parent
      },
    ),
  ),
);
// _showWelcomeDialog();
    }
  }
void _showWelcomeDialog() async {
  final data = await _loadWelcomeData();

  // ================= INIT (UNCHANGED LOGIC) =================
  final tempPickupController =
      TextEditingController(text: data["pickupAddress"] ?? "");
  final tempCityController =
      TextEditingController(text: data["cityAddress"] ?? "");
  final tempCountryController =
      TextEditingController(text: data["country"] ?? "");
  final tempLanguageController = TextEditingController(
    text: (data["languages"] as List<String>).join(", "),
  );
  final tempPersonsController =
      TextEditingController(text: data["persons"]?.toString() ?? "");

  double? pickupLat = data["pickupLat"];
  double? pickupLng = data["pickupLng"];
  double? cityLat = data["cityLat"];
  double? cityLng = data["cityLng"];

  List<String> tempLanguageNames =
      List<String>.from(data["languages"]);

  List<int> tempLanguageIds = [];
  List<int> tempCategoryIds = [];
  List<int> tempCountryIds = [];
  List<String> tempCountryNames = [];

  int currentStep = 0;
  bool isSaving = false;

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
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? "—" : value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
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


  Future<void> saveEverything(BuildContext context) async {
    if (!validateAll()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.redAccent,
          content: Text("Please complete all fields."),
        ),
      );
      return;
    }

    isSaving = true;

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
          'city_address', tempCityController.text);
      await prefs.setString(
          'city_destination', tempCityController.text);
      await prefs.setDouble('city_lat', cityLat??0);
      await prefs.setDouble('city_lng', cityLng??0);

      await prefs.setString(
          'country_name', tempCountryController.text);
      await prefs.setString(
          'country_origin', tempCountryController.text);

      await prefs.setStringList(
          'language_names', tempLanguageNames);
      await prefs.setString(
          'languages', tempLanguageNames.join(', '));

      final persons =
          int.tryParse(tempPersonsController.text) ?? 1;
      await prefs.setInt('persons_count2', persons);

      Navigator.of(context).pop();

      final distanceKm = calculateDistanceKm(
        pickupLat!,
        pickupLng!,
        cityLat??0,
        cityLng??0,
      );

      await fetchAndFillGigs(
        category:
            tempCategoryIds.isEmpty ? null : tempCategoryIds,
        language:
            tempLanguageIds.isEmpty ? null : tempLanguageIds,
        latitude: pickupLat,
        longitude: pickupLng,
        distance: distanceKm,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.redAccent,
          content:
              Text(e.toString().replaceAll("Exception: ", "")),
        ),
      );
    }

    isSaving = false;
  }

  // ================= DIALOG =================
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            content: SizedBox(
              width: 420,
              child: Stepper(
                currentStep: currentStep,
                onStepTapped: (i) =>
                    setState(() => currentStep = i),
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
                                  await saveEverything(context);
                                }
                              },
                        child: isSaving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2),
                              )
                            : Text(isLast ? "Save" : "Next"),
                      ),
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: () {
                          if (currentStep == 0) {
                            Navigator.of(context).pop();
                          } else {
                            setState(() => currentStep--);
                          }
                        },
                        child: Text(
                            currentStep == 0 ? "Cancel" : "Back"),
                      ),
                    ],
                  );
                },
                steps: [
                  Step(
                    title: const Text("Locations"),
                    content: _stepCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _sectionTitle(
                              "Pickup location",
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
                          const SizedBox(height: 24),
                          _sectionTitle(
                              "Destination city",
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
                          ),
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
                          _sectionTitle(
                              "Country of origin",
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
                              controller:
                                  tempCountryController,
                              hint: "Select country",
                              icon: Icons.flag_outlined,
                            ),
                          ),
                          const SizedBox(height: 24),
                          _sectionTitle(
                              "Languages spoken",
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
                              controller:
                                  tempLanguageController,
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
                          _sectionTitle(
                              "Group size",
                              Icons.people_outline),
                          GestureDetector(
                            onTap: () =>
                                _showPersonsBottomSheet(
                                    context,
                                    tempPersonsController),
                            child: _disabledPickerField(
                              context: context,
                              controller:
                                  tempPersonsController,
                              hint: "Number of persons",
                              icon: Icons.people_outline,
                              type:
                                  TextInputType.number,
                            ),
                          ),
                        /*  const SizedBox(height: 24),
                          _sectionTitle(
                              "Categories",
                              Icons.category_outlined),
                          ...categories.map((c) {
                            final selected =
                                tempCategoryIds
                                    .contains(c.id);
                            return CheckboxListTile(
                              value: selected,
                              dense: true,
                              contentPadding:
                                  EdgeInsets.zero,
                              title:
                                  Text(c.name ?? ""),
                              onChanged: (_) {
                                setState(() {
                                  selected
                                      ? tempCategoryIds
                                          .remove(c.id)
                                      : tempCategoryIds
                                          .add(
                                              c.id ?? 0);
                                });
                              },
                            );
                          }),*/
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
                          _sectionTitle(
                              "Summary",
                              Icons.check_circle_outline),
                          _reviewRow("Pickup",
                              tempPickupController.text),
                          _reviewRow("City",
                              tempCityController.text),
                          _reviewRow("Country",
                              tempCountryController.text),
                          _reviewRow(
                              "Languages",
                              tempLanguageNames
                                  .join(", ")),
                          _reviewRow("Persons",
                              tempPersonsController.text),
                          _reviewRow(
                              "Categories",
                              tempCategoryIds.length
                                  .toString()),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}


  Future<Map<String, dynamic>> _loadWelcomeData() async {
    final prefs = await SharedPreferences.getInstance();

    return {
      "pickupAddress": prefs.getString("pickup_address"),
      "pickupLat": prefs.getDouble("pickup_lat"),
      "pickupLng": prefs.getDouble("pickup_lng"),
      "cityAddress": prefs.getString("city_address"),
      "cityLat": prefs.getDouble("city_lat"),
      "cityLng": prefs.getDouble("city_lng"),
      "country": prefs.getString("country_name"),
      "languages": prefs.getStringList("language_names") ?? [],
      "persons": prefs.getInt("persons_count2"),
    };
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
  void _showPersonsBottomSheet(
    BuildContext context,
    TextEditingController personsController,
  ) {
    int adults = 0;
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
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: false,
      appBar: const CustomAppBar(title: "Home"),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Search and Filters
            Container(
              padding: EdgeInsets.all(responsivePadding20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search bar
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(50),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: searchController,
                      onChanged: (value) => setState(() => searchQuery = value),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: 'Search for Services',
                        contentPadding: EdgeInsets.all(responsivePadding20),
                        hintStyle: TextStyle(
                          color: ColorConstants().secondaryColor,
                          fontSize: responsiveFontSize16,
                          fontWeight: FontWeight.w400,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide:
                              const BorderSide(color: Colors.transparent),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: BorderSide(
                            color: ColorConstants().primaryColor,
                            width: 2.0,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10.0),
                          borderSide: const BorderSide(
                              color: Colors.transparent, width: 2.0),
                        ),
                        suffixIcon: InkWell(
                          onTap: () {
   Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => WelcomeFullScreen(
      onSave: () {
        fetchAndFillGigs(); // callback to parent
      },
    ),
  ),
);                          },
                          child: Container(
                            margin: const EdgeInsets.all(8),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: Colors.grey[100]!,
                                width: 1,
                              ),
                            ),
                            child: Image.asset(
                              'assets/images/Group (6).png',
                              width: 20,
                              height: 20,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  // Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        FilterChipWidget(
                          filterText: Constants().getDisplayName("all services"),
                          isSelected: selectedService == "All",
                          onTap: () {
                            setState(() {
                              selectedService = "All";
                              filteredServices =
                                  allServicesData; // show everything
                            });
                          },
                          imageAssetPath: "Xr.png",
                        ),
                        const SizedBox(width: 10),
                        FilterChipWidget(
                          filterText: Constants().getDisplayName("airport pickup"),
                          isSelected: selectedService == "Airport pickup",
                          onTap: () {
                            _filterByService("Airport pickup");
                          },
                          imageAssetPath: "fD4ZHR.png",
                        ),
                        const SizedBox(width: 10),
                        FilterChipWidget(
                          filterText: Constants().getDisplayName("paper service"),
                          isSelected: selectedService == "Paper Service",
                          onTap: () {
                            _filterByService("Paper Service");
                          },
                          imageAssetPath: "Group (7).png",
                        ),
                        const SizedBox(width: 10),
                        FilterChipWidget(
                          filterText: Constants().getDisplayName("ride"),
                          isSelected: selectedService == "Ride service",
                          onTap: () {
                            _filterByService("Ride");
                          },
                          imageAssetPath: "ride.png",
                        ),
                        const SizedBox(width: 10),
                        FilterChipWidget(
                          filterText: Constants().getDisplayName("others"),
                          isSelected: selectedService == "Others",
                          onTap: () {
                            _filterByService("Others");
                          },
                          imageAssetPath: "others.png",
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Services List
            Expanded(
              child: servicesLoading
                  ? const Center(child: CircularProgressIndicator())
                  : (filteredServices.isEmpty
                      ? const NoDataFoundWidget()
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: filteredServices
                              .where((service) => service.title!
                                  .toLowerCase()
                                  .contains(searchQuery.toLowerCase()))
                              .length,
                          itemBuilder: (context, index) {
                            var filteredList = filteredServices
                                .where((service) => service.title!
                                    .toLowerCase()
                                    .contains(searchQuery.toLowerCase()))
                                .toList();
                            return ServiceCardWidget(
                                packageId: filteredList[index].id ?? 0,
                                servicesData: filteredList[index]);
                          },
                        )),
            ),
          ],
        ),
      ),
    );
  }

  void _showServiceBottomSheet(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) {
        return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context)
                    .viewInsets
                    .bottom), // Moves up when keyboard appears
            child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20), // Adjust the value as needed
                    topRight: Radius.circular(20), // Adjust the value as needed
                  ),
                ),
                height: MediaQuery.of(context).size.height *
                    0.5, // 25% of screen height
                child: ServiceBottomSheet(
                  preSelectedServices: service,
                  serviceList: categories,
                  onServiceChanged: (services) {
                    service = services;
                    //  controller.handleGetGigsFiltred(getFiltersJson());
                  },
                )));
      },
    );
  }

  void _showPriceRangeBottomSheet(BuildContext context) {
    /* showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context)
                  .viewInsets
                  .bottom), // Moves up when keyboard appears
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            height: MediaQuery.of(context).size.height * 0.33,
            child: PriceRangeBottomSheet(
              minPriceController: minPriceController,
              maxPriceController: maxPriceController,
              onPriceChanged: (min, max) async {
                // await controller.handleGetGigsFiltred(getFiltersJson());
              },
            ),
          ),
        );
      },
    );*/
    Navigator.push(
        context,
        MaterialPageRoute(
            builder: (context) => Welcomepage(
                  onConfirm: ({
                    List<int>? category,
                    List<int>? language,
                    double? latitude,
                    double? longitude,
                    double? minPrice,
                    double? maxPrice,
                  }) {
                    return fetchAndFillGigs(
                      category: category,
                      language: language,
                      latitude: latitude,
                      longitude: longitude,
                      minPrice: minPrice,
                      maxPrice: maxPrice,
                    );
                  },
                )));
  }

  void _showLocationBottomSheet(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) {
        return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context)
                    .viewInsets
                    .bottom), // Moves up when keyboard appears
            child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20), // Adjust the value as needed
                    topRight: Radius.circular(20), // Adjust the value as needed
                  ),
                ),
                height: MediaQuery.of(context).size.height *
                    0.33, // 25% of screen height
                child: LocationBottomSheet(
                  controller: TextEditingController(),
                  searchFocusNode: FocusNode(),
                  onLocationChanged: (location) {
                    lat = location.latitude;
                    long = location.longitude;
                    // controller.handleGetGigsFiltred(getFiltersJson());
                  },
                )));
      },
    );
  }

  void _showLanguagesBottomSheet(BuildContext context) {
    showModalBottomSheet(
      isScrollControlled: true,
      context: context,
      builder: (context) {
        return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context)
                    .viewInsets
                    .bottom), // Moves up when keyboard appears
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20), // Adjust the value as needed
                  topRight: Radius.circular(20), // Adjust the value as needed
                ),
              ),
              height: MediaQuery.of(context).size.height *
                  0.5, // 50% of screen height
              child: LanguageBottomSheet(
                selectedLanguages: language, // Pass the selected languages list
                onLanguageChanged: (languages) {
                  // Handle the updated languages list here

                  language = languages;
                  //  controller.handleGetGigsFiltred(getFiltersJson());
                },
              ),
            ));
      },
    );
  }

  void _showDateBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.of(context)
                    .viewInsets
                    .bottom), // Moves up when keyboard appears
            child: Container(
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20), // Adjust the value as needed
                    topRight: Radius.circular(20), // Adjust the value as needed
                  ),
                ),
                child: CustomDatePicker(
                  onDateChanged: (selectedDate) {
                    //   controller.handleGetGigsFiltred(getFiltersJson());
                  },
                )));
      },
    );
  }
}

class FilterChipWidget extends StatelessWidget {
  final String filterText;
  final bool isSelected;
  final VoidCallback onTap;
  final String imageAssetPath;

  const FilterChipWidget({
    super.key,
    required this.filterText,
    required this.isSelected,
    required this.onTap,
    required this.imageAssetPath,
  });

  @override
  Widget build(BuildContext context) {
    final Color selectedColor = Colors.blue[900]!; // Darker blue when selected
    final Color unselectedColor = Colors.grey[800]!;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSelected
              ? [
                  const BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ]
              : [],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              "assets/images/$imageAssetPath",
              width: 20,
              height: 20,
              color: isSelected ? selectedColor : unselectedColor,
            ),
            const SizedBox(height: 8),
            Text(
              filterText,
              style: TextStyle(
                fontSize: responsiveFontSize11,
                fontWeight: FontWeight.w500,
                color: isSelected ? selectedColor : unselectedColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PreferencesService {
  final Dio dio;

  PreferencesService(this.dio);

  Future<void> savePreferences({
    required String country,
    required List<int> categories,
    required List<String> languages,
    required double pickupLat,
    required double pickupLng,
    required double dropLat,
    required double dropLng,
    required int adultsCount,
    required int kidsCount,
  }) async {
    print("\n================ 🔵 SAVE PREFERENCES START =================");

    // 🔹 Build request body
    final body = {
      "_method": "PUT",
      "country_of_origin": country,
      "preferred_categories": categories.isEmpty ? null : categories,
      "preferred_languages": languages,
      "pickup_coordinates": {
        "latitude": pickupLat,
        "longitude": pickupLng,
      },
      "dropoff_coordinates": {
        "latitude": dropLat,
        "longitude": dropLng,
      },
      "adults_count": adultsCount,
      "kids_count": kidsCount,
    };

    // 🔹 Print request info
    print("➡️ ENDPOINT: /customer/preferences");
    print("➡️ METHOD: POST");
    print("➡️ REQUEST BODY:");
    body.forEach((key, value) {
      print("   $key: $value");
    });

    print("➡️ REQUEST HEADERS:");
    dio.options.headers.forEach((key, value) {
      print("   $key: $value");
    });

    final stopwatch = Stopwatch()..start();

    try {
      print("🚀 Sending request...");

      final response = await dio.post(
        "https://canbridge.devarch-digital.com/api/customer/preferences",
        data: body,
        options: Options(
          headers: {
            "Accept": "application/json",
            "Content-Type": "application/json",
            "Authorization":
                'Bearer ${storage.getString(key: StorageKeys.accessToken)}',
          },
        ),
      );

      stopwatch.stop();

      // 🔹 Print response info
      print("\n================ 🟢 RESPONSE RECEIVED =================");
      print("⏱️ Duration: ${stopwatch.elapsedMilliseconds} ms");
      print("📡 STATUS CODE: ${response.statusCode}");
      print("📦 RESPONSE DATA:");

      if (response.data is Map || response.data is List) {
        print(response.data);
      } else {
        print(response.data.toString());
      }

      print("================ ✅ SAVE PREFERENCES SUCCESS =================\n");
    } on DioException catch (e, stackTrace) {
      stopwatch.stop();

      print("\n================ 🔴 DIO ERROR =================");
      print("⏱️ Duration: ${stopwatch.elapsedMilliseconds} ms");

      print("❌ ERROR TYPE: ${e.type}");
      print("❌ ERROR MESSAGE: ${e.message}");

      if (e.requestOptions != null) {
        print("\n➡️ REQUEST INFO:");
        print("   URL: ${e.requestOptions.uri}");
        print("   METHOD: ${e.requestOptions.method}");
        print("   DATA: ${e.requestOptions.data}");
        print("   HEADERS:");
        e.requestOptions.headers.forEach((key, value) {
          print("     $key: $value");
        });
      }

      if (e.response != null) {
        print("\n⬅️ SERVER RESPONSE:");
        print("   STATUS CODE: ${e.response?.statusCode}");
        print("   DATA: ${e.response?.data}");
        print("   HEADERS:");
        e.response?.headers.forEach((key, value) {
          print("     $key: $value");
        });

        throw Exception(
          e.response?.data is Map
              ? e.response?.data['message'] ?? "Failed to save preferences"
              : "Failed to save preferences",
        );
      } else {
        print("\n🌐 NO RESPONSE FROM SERVER (NETWORK ISSUE)");
        throw Exception("Network error or server unreachable");
      }
    } catch (e, stackTrace) {
      print("\n================ 💥 UNEXPECTED ERROR =================");
      print("ERROR: $e");
      print("STACK TRACE:\n$stackTrace");
      throw Exception("Unexpected error occurred");
    } finally {
      print("================ 🔚 SAVE PREFERENCES END =================\n");
    }
  }
}
