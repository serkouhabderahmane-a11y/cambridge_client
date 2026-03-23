import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/core/constants.dart';
import 'package:canbridge_clean/src/data/models/service_details_response_model.dart';

import 'package:canbridge_clean/src/presentation/bookings/rideView.dart';
import 'package:canbridge_clean/src/presentation/bookings/AirpportView.dart';
import 'package:canbridge_clean/src/presentation/bookings/colocation.dart';
import 'package:canbridge_clean/src/presentation/bookings/papaerservice.dart';
import 'package:canbridge_clean/src/presentation/bookings/other_service.dart';

class BookingTabsScreen extends StatefulWidget {
  final List<SubServices> selectedServices;
  final List<ServiceBooking> servicesdata;
  final int packageId;
  final int initialIndex;

  const BookingTabsScreen({
    super.key,
    required this.selectedServices,
    required this.servicesdata,
    required this.packageId,
    this.initialIndex = 0,
  });

  @override
  State<BookingTabsScreen> createState() => _BookingTabsScreenState();
}

class _BookingTabsScreenState extends State<BookingTabsScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  late final List<String> _titles;
  late final List<SubServices> _orderedServices;

  final List<int> _history = [];
  bool _suppressHistory = false;
  late int _lastIndex;

  @override
  void initState() {
    super.initState();

    debugPrint('🟡 ===== BookingTabsScreen INIT =====');
    debugPrint('🟡 incoming initialIndex: ${widget.initialIndex}');
    debugPrint('🟡 selectedServices order:');
    for (int i = 0; i < widget.selectedServices.length; i++) {
      debugPrint('   [$i] id=${widget.selectedServices[i].id}');
    }

    debugPrint('🟡 servicesdata order:');
    for (int i = 0; i < widget.servicesdata.length; i++) {
      debugPrint('   [$i] serviceId=${widget.servicesdata[i].serviceId}');
    }

    // 1️⃣ reorder services to match tab order
    _orderedServices = List<SubServices>.from(widget.selectedServices)
      ..sort((a, b) {
        final indexA =
            widget.servicesdata.indexWhere((s) => s.serviceId == a.id);
        final indexB =
            widget.servicesdata.indexWhere((s) => s.serviceId == b.id);

        debugPrint(
            '🔁 compare a=${a.id} (idx=$indexA) vs b=${b.id} (idx=$indexB)');

        return indexA.compareTo(indexB);
      });

    debugPrint('🟢 orderedServices AFTER sort:');
    for (int i = 0; i < _orderedServices.length; i++) {
      debugPrint('   [$i] id=${_orderedServices[i].id}');
    }

    // 2️⃣ remap initial index
    int safeInitialIndex = 0;

    if (widget.initialIndex >= 0 &&
        widget.initialIndex < widget.selectedServices.length) {
      final initialService = widget.selectedServices[widget.initialIndex];

      debugPrint(
          '🟠 initial service id from selectedServices = ${initialService.id}');

      final mappedIndex =
          _orderedServices.indexWhere((s) => s.id == initialService.id);

      debugPrint('🟠 mappedIndex in orderedServices = $mappedIndex');

      if (mappedIndex != -1) {
        safeInitialIndex = mappedIndex;
      }
    }

    debugPrint('🟢 FINAL safeInitialIndex = $safeInitialIndex');

    _titles = _orderedServices
        .map((s) => s.title ?? s.category?.name ?? 'Service')
        .toList();

    _tabController = TabController(
      length: _titles.length,
      vsync: this,
      initialIndex: 0,
    );

    debugPrint('🟢 TabController created with index=${_tabController.index}');

    _lastIndex = _tabController.index;

    _tabController.addListener(() {
      debugPrint(
          '🔵 TabController listener fired → index=${_tabController.index}, isChanging=${_tabController.indexIsChanging}');

      if (_tabController.indexIsChanging) return;

      if (_suppressHistory) {
        debugPrint('🔵 history suppressed');
        _suppressHistory = false;
        _lastIndex = _tabController.index;
        return;
      }

      _history.add(_lastIndex);
      _lastIndex = _tabController.index;

      debugPrint('🧭 history=$_history');
    });
  }

  @override
  void dispose() {
    debugPrint('🔴 BookingTabsScreen DISPOSE');
    _tabController.dispose();
    super.dispose();
  }

  // ---------------- PAGE FACTORY ----------------

  Widget _pageFor(SubServices service, int currentIndex) {
    final name = (service.title ?? service.category?.name ?? '').toLowerCase();

    debugPrint(
        '📄 build page for service id=${service.id} | currentIndex=$currentIndex');

    final bool isFirst = currentIndex == 0;
    final bool isLast = currentIndex == _orderedServices.length - 1;

    if (name.contains('airport')) {
      return AirportPickupScreen(
        selectedServices: _orderedServices,
        servicesdata: widget.servicesdata,
        packageId: widget.packageId,
        currentIndex: currentIndex,
        isFirst: isFirst,
        isLast: isLast,
        onNext: _handleNext,
        onPrevious: _handlePrevious,
      );
    }

    if (name.contains('ride')) {
      return RideScreen(
        selectedServices: _orderedServices,
        servicesdata: widget.servicesdata,
        packageId: widget.packageId,
        currentIndex: currentIndex,
        isFirst: isFirst,
        isLast: isLast,
        onNext: _handleNext,
        onPrevious: _handlePrevious,
      );
    }

    if (name.contains('accommodation') || name.contains('rental')) {
      return CoLocationScreen(
        selectedServices: _orderedServices,
        servicesdata: widget.servicesdata,
        packageId: widget.packageId,
        pageTitle: Constants().getDisplayName(service.title) ?? 'Accommodation',
        currentIndex: currentIndex,
        isFirst: isFirst,
        isLast: isLast,
        onNext: _handleNext,
        onPrevious: _handlePrevious,
      );
    }

    if (name.contains('paper')) {
      return PaperServiceScreen(
        selectedServices: _orderedServices,
        servicesdata: widget.servicesdata,
        packageId: widget.packageId,
        currentIndex: currentIndex,
        isFirst: isFirst,
        isLast: isLast,
        onNext: _handleNext,
        onPrevious: _handlePrevious,
      );
    }

    return OtherServicesScreen(
      selectedServices: _orderedServices,
      servicesdata: widget.servicesdata,
      packageId: widget.packageId,
      currentIndex: currentIndex,
      isFirst: isFirst,
      isLast: isLast,
      onNext: _handleNext,
      onPrevious: _handlePrevious,
    );
  }

  // ---------------- NAVIGATION ----------------

  void _handleNext() {
    final next = _tabController.index + 1;
    if (next < _tabController.length) {
      _tabController.animateTo(next);
    }
  }

  void _handlePrevious() {
    final prev = _tabController.index - 1;
    if (prev >= 0) {
      _tabController.animateTo(prev);
    } else {
      Navigator.pop(context);
    }
  }

  void _handleSystemBack() {
    debugPrint('🔙 SYSTEM BACK');
    if (_history.isNotEmpty) {
      final previousIndex = _history.removeLast();
      _suppressHistory = true;
      _tabController.animateTo(previousIndex);
    } else {
      Navigator.pop(context);
    }
  }

  // ---------------- UI ----------------

  @override
  Widget build(BuildContext context) {
    debugPrint('🧱 BUILD BookingTabsScreen');
    final colors = ColorConstants();

    return WillPopScope(
      onWillPop: () async {
        _handleSystemBack();
        return false;
      },
      child: Scaffold(
        backgroundColor: colors.background,
        appBar: AppBar(
          backgroundColor: colors.primaryColor,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back),
            onPressed: _handleSystemBack,
          ),
          centerTitle: true,
          title: const Text('Booking'),
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(56),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: IgnorePointer(
                ignoring: true,
                child: TabBar(
                  controller: _tabController,
                  isScrollable: true,
                  tabs: _titles.map((t) => Tab(text: Constants().getDisplayName(t))).toList(),
                ),
              ),
            ),
          ),
        ),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: TabBarView(
            controller: _tabController,
            physics: const NeverScrollableScrollPhysics(),
            children: _orderedServices.asMap().entries.map((entry) {
              return _KeepAliveWrapper(
                child: _pageFor(entry.value, entry.key),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ---------------- KEEP ALIVE ----------------

class _KeepAliveWrapper extends StatefulWidget {
  final Widget child;
  const _KeepAliveWrapper({required this.child});

  @override
  State<_KeepAliveWrapper> createState() => _KeepAliveWrapperState();
}

class _KeepAliveWrapperState extends State<_KeepAliveWrapper>
    with AutomaticKeepAliveClientMixin {
  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }

  @override
  bool get wantKeepAlive => true;
}
