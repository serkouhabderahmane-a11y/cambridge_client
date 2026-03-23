import 'package:canbridge_clean/src/data/models/add_service_response_model.dart';
import 'package:canbridge_clean/src/data/models/order_detail_response_model.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../../main.dart';
import '../../../../core/color_constants.dart';

class NewMissionWidget extends StatelessWidget {
  final OrderDetailResponseModel order; // Declare the 'order' field

  // Constructor for initializing the widget with 'order' parameter
  const NewMissionWidget({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 110,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black
                .withOpacity(0.6), // Darker shadow color with increased opacity
            blurRadius:
                12.0, // Larger blur for a softer, more spread-out shadow
            spreadRadius: 8, // Extra spread for a bigger shadow effect
            offset: const Offset(
                6, 10), // Adjusted position for a more prominent shadow
          ),
        ],

        /* border: Border(
          top: BorderSide(
            color: ColorConstants().primaryColor,
            width: 2.0,
          ),
        ),*/
      ),
      child: Stack(
        children: [
          // Charging background
          const Positioned.fill(
            child: AnimatedChargingBackground(),
          ),
          Container(
            padding: EdgeInsets.all(responsivePadding20),
            child: Row(
              children: [
                // First Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Row(
                        children: [
                          MovingArrow(),
                        ],
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: responsivePadding5,
                        ),
                        child: Text(
                          "Description for Milestone 1 for Sub-Service 1",
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: responsiveFontSize12,
                            color: ColorConstants()
                                .secondaryColor
                                .withOpacity(0.6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      "Should started at",
                      style: TextStyle(
                        color: ColorConstants().secondaryColor,
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize12,
                      ),
                    ),
                    Text(
                      "Dec 15, 2024",
                      style: TextStyle(
                        color: ColorConstants().fifthColor,
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Milestone? getNextMilestone(OrderDetailResponseModel order) {
    List<Milestone> upcomingMilestones = [];

    for (OrderDetailSubServices subService in order.subServices ?? []) {
      for (Milestone milestone in subService.milestones ?? []) {
        if (milestone.status == 'pending') {
          upcomingMilestones.add(milestone);
        }
      }
    }

    if (upcomingMilestones.isNotEmpty) {
      return upcomingMilestones.first;
    } else {
      return null;
    }
  }
}

class MovingArrow extends StatefulWidget {
  const MovingArrow({super.key});

  @override
  _MovingArrowState createState() => _MovingArrowState();
}

class _MovingArrowState extends State<MovingArrow>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _animation = Tween<double>(begin: -15, end: 15).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.translate(
            offset: Offset(_animation.value, 0),
            child: Row(
              children: [
                Icon(
                  Icons.arrow_forward,
                  size: 25,
                  weight: 50,
                  color: ColorConstants().primaryColor.withOpacity(0.7),
                ),
                const SizedBox(width: 8),
                Text(
                  "Next mission",
                  style: TextStyle(
                    color: ColorConstants().primaryColor,
                    fontSize: responsiveFontSize18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ));
      },
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class AnimatedChargingBackground extends StatefulWidget {
  const AnimatedChargingBackground({super.key});

  @override
  _AnimatedChargingBackgroundState createState() =>
      _AnimatedChargingBackgroundState();
}

class _AnimatedChargingBackgroundState extends State<AnimatedChargingBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (Rect bounds) {
            return LinearGradient(
              colors: [
                /*  ColorConstants().primaryColor.withOpacity(0.1),
                ColorConstants().primaryColor.withOpacity(0.1),
                ColorConstants().screenColor.withOpacity(0.1),*/
                ColorConstants().screenColor.withOpacity(0.1),
                ColorConstants().screenColor.withOpacity(0.1),
                ColorConstants().screenColor.withOpacity(0.1),
              ],
              stops: [
                _controller.value - 0.3,
                _controller.value,
                _controller.value + 0.3,
              ],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              tileMode: TileMode.mirror,
            ).createShader(bounds);
          },
          blendMode: BlendMode.srcATop,
          child: Container(color: ColorConstants().screenColor),
        );
      },
    );
  }
}
