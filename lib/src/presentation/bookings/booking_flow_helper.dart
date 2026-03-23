import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';

// Normalize service names so synonyms like "Airport Pickup" and "Ride"
// are treated equivalently across the booking flow.
String _normService(String? value) {
  if (value == null) return "";

  final v = value.toLowerCase().trim();

  if (v.contains("airport")) return "airport pickup";
  if (v.contains("ride")) return "ride";
  if (v.contains("accommodation")) return "accommodation assistance";
  if (v.contains("paper")) return "paper service";
  if (v.contains("rental")) return "rental services";
  if (v.contains("other")) return "other services";

  return v;
}

String? getNextServiceTypeFromSelection(
  List<SubServices> selectedServices,
  List<dynamic>
      servicesdata, // Use dynamic to avoid circular import on ServiceBooking
  {
  required String treatAsDone,
}) {
  // canonical priority order
  final List<String> servicePriority = [
    'Ride',
    'Accommodation Assistance',
    'Rental Services',
    'Paper Service',
    'Other Services',
  ];

  final filledTypes =
      servicesdata.map((e) => (e as dynamic).serviceType).toSet();
  final filledLower = filledTypes
      .map((f) => _normService(f as String?))
      .where((f) => f.isNotEmpty)
      .toSet();

  final selectedCategoryNames = selectedServices
      .map((s) => s.category?.name)
      .where((n) => n != null)
      .map((n) => n!.trim())
      .toList();
  final selectedLower =
      selectedCategoryNames.map((s) => _normService(s)).toList();

  final simulatedFilledLower = {...filledLower, _normService(treatAsDone)};

  if (simulatedFilledLower.containsAll(selectedLower)) return null;

  for (final type in servicePriority) {
    final typeLower = type.toLowerCase();
    final isSelected = selectedLower.contains(typeLower);
    final isFilled = simulatedFilledLower.contains(typeLower);
    if (isSelected && !isFilled) return type;
  }

  // fallback: first selected that's not filled
  for (final name in selectedCategoryNames) {
    if (!simulatedFilledLower.contains(name.toLowerCase())) return name;
  }

  return null;
}

String? getNextServiceBySelectionOrder(
  List<SubServices> selectedServices,
  List<dynamic> servicesdata,
  SubServices? currentService,
) {
  print("========== getNextServiceBySelectionOrder START ==========");

  print("Selected services count: ${selectedServices.length}");
  print("Services data count: ${servicesdata.length}");
  print("Current service ID: ${currentService?.id}");
  print("Current service name: ${currentService?.category?.name}");

  if (selectedServices.isEmpty) {
    print("❌ selectedServices is EMPTY → returning NULL");
    return null;
  }

  // ───────── DEBUG: selected order ─────────
  print("---- Selected services order ----");
  for (int i = 0; i < selectedServices.length; i++) {
    final s = selectedServices[i];
    print("[$i] id=${s.id}, name=${s.category?.name}");
  }

  // ───────── FILLED SERVICES (BY ID) ─────────
  final Set<int> filledServiceIds = servicesdata
      .map((e) => (e as dynamic).serviceId)
      .whereType<int>()
      .toSet();

  print("Filled service IDs: $filledServiceIds");

  // ───────── START INDEX ─────────
  int startIndex = -1;

  if (currentService != null) {
    startIndex = selectedServices.indexWhere(
      (s) => s.id == currentService.id,
    );

    print("Resolved startIndex: $startIndex");

    if (startIndex == -1) {
      print("❌ currentService NOT FOUND → returning NULL");
      print("========== getNextServiceBySelectionOrder END ==========");
      return null;
    }
  }

  // ───────── PASS 1: FORWARD SCAN ─────────
  print("---- Forward scan ----");
  for (int i = startIndex + 1; i < selectedServices.length; i++) {
    final s = selectedServices[i];
    print("Checking [$i] → id=${s.id}, name=${s.category?.name}");

    if (!filledServiceIds.contains(s.id)) {
      print("✅ NEXT SERVICE FOUND (forward): ${s.category?.name}");
      print("========== getNextServiceBySelectionOrder END ==========");
      return s.category?.name;
    }
  }

  // ───────── PASS 2: WRAP-AROUND SCAN ─────────
  print("---- Wrap-around scan ----");
  for (int i = 0; i <= startIndex; i++) {
    final s = selectedServices[i];
    print("Checking [$i] → id=${s.id}, name=${s.category?.name}");

    if (!filledServiceIds.contains(s.id)) {
      print("✅ NEXT SERVICE FOUND (wrap-around): ${s.category?.name}");
      print("========== getNextServiceBySelectionOrder END ==========");
      return s.category?.name;
    }
  }

  // ───────── ALL SERVICES ARE FILLED ─────────
  print("✅ ALL services are already filled → returning NULL");
  print("========== getNextServiceBySelectionOrder END ==========");
  return null;
}

String _safeNormService(String? value) {
  if (value == null) return "";

  final v = value.toLowerCase().trim();

  if (v.contains("airport")) return "airport pickup";
  if (v.contains("ride")) return "ride";
  if (v.contains("accommodation")) return "accommodation assistance";
  if (v.contains("paper")) return "paper service";
  if (v.contains("rental")) return "rental services";
  if (v.contains("other")) return "other services";

  return v;
}
