import 'package:custom_rating_bar/custom_rating_bar.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../core/color_constants.dart';

class UserReviewWidget extends StatelessWidget {
  UserReviewWidget({
    super.key,
    required this.character,
    required this.name,
    required this.review,
    required this.imageUrl,
    required this.rating,
  });

  String name;
  String review;
  String character;
  String imageUrl;
  int rating;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 8),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: ColorConstants().secondaryColor.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              imageUrl.isEmpty || imageUrl == ""
                  ? Container(
                      width: 40,
                      height: 50,
                      color: ColorConstants().primaryColor,
                      alignment: Alignment.center,
                      child: Text(
                        character,
                        style: TextStyle(
                          color: ColorConstants().white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    )
                  : Image.network(
                      imageUrl,
                    ),
              const SizedBox(
                width: 10,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: responsiveFontSize14,
                      ),
                    ),
                    Text(
                      review,
                      maxLines: 3,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: responsiveFontSize11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 15,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              RatingBar.readOnly(
                filledIcon: Icons.star,
                emptyIcon: Icons.star_border,
                size: 20,
                initialRating: rating.toDouble(),
                maxRating: 5,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
