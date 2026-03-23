import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;

  const CustomAppBar({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      automaticallyImplyLeading: false,
      backgroundColor: Colors.white,
      elevation: 0,
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          SizedBox(
            height: 30,
            child: Image.asset("assets/images/logo.png"),
          ),

          // Title
          Text(
            title,
            style: TextStyle(
              fontSize: responsiveFontSize15,
              color: const Color(0xFF1B2E59), // or use your ColorConstants
              fontWeight: FontWeight.w500,
            ),
          ),

          // Icons
          Row(
            children: [
              InkWell(
                onTap: () {},
                child: Image.asset(
                  "assets/images/Vector (6).png",
                  width: 25,
                ),
              ),
              const SizedBox(width: 10),
              InkWell(
                onTap: () {},
                child: Image.asset(
                  "assets/images/Vector (7).png",
                  width: 25,
                ),
              ),
            ],
          ),
        ],
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          color: Colors.grey[300],
          height: 1,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 1);
}
