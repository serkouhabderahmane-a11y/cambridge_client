import 'package:canbridge_clean/src/presentation/styling/inputs.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import 'package:flutter_stripe/flutter_stripe.dart';

class AddCardScreenProfile extends StatelessWidget {
  const AddCardScreenProfile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text(
            'Card Information',
            style: TextStyle(
              fontSize: FontSizes.large,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          // Stripe CardField wrapped in a container for checkout-cart styling
          Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                height: 60,
                child: CardField(
                  onCardChanged: (card) {
                    if (card != null && card.complete) {
                      print("Stripe Card details are complete");
                    }
                  },
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                    hintText: 'Enter your card details',
                  ),
                  style: TextStyle(
                    color: Colors.black87,
                    fontSize: responsiveFontSize16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ))
        ]));
  }
}
