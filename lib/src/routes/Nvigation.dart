import 'package:canbridge_clean/src/core/color_constants.dart';
import 'package:canbridge_clean/src/presentation/screens/chat_contacts/chat_contacts.dart';
import 'package:canbridge_clean/src/presentation/screens/home/home.dart';
import 'package:canbridge_clean/src/presentation/screens/home/widgets/history.dart';
import 'package:canbridge_clean/src/presentation/screens/profile/parameters.dart';
import 'package:flutter/material.dart';

class BottomNavWrapper extends StatefulWidget {
  static const routeName = "/Navbar";

  final int initialIndex;

  const BottomNavWrapper({
    super.key,
    this.initialIndex = 0,
  });

  @override
  _BottomNavWrapperState createState() => _BottomNavWrapperState();
}

class _BottomNavWrapperState extends State<BottomNavWrapper> {
  late int _currentIndex;

  final List<Widget> _pages = [
    HomeScreen(),
    const OrdersPage(),
    const ChatContactsScreen(),
    SettingsPage(),
  ];

  final List<String> _labels = [
    'Home',
    'Orders',
    'Inbox',
    'Settings',
  ];

  final List<String> _images = [
    'assets/images/home10.png',
    'assets/images/orders.png',
    'assets/images/chat.png',
    'assets/images/settings.png',
  ];

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  @override
  void didUpdateWidget(covariant BottomNavWrapper oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialIndex != oldWidget.initialIndex) {
      setState(() {
        _currentIndex = widget.initialIndex;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: Colors.white,
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: ColorConstants().primaryColor,
        unselectedItemColor: Colors.black,
        items: List.generate(_labels.length, (index) {
          return BottomNavigationBarItem(
            icon: Image.asset(
              _images[index],
              width: 20,
              height: 20,
              color: _currentIndex == index
                  ? ColorConstants().primaryColor
                  : Colors.black,
            ),
            label: _labels[index],
          );
        }),
      ),
    );
  }
}
