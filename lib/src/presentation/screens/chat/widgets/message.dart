import 'package:canbridge_clean/src/core/constants.dart';
import 'package:flutter/material.dart';
import 'package:canbridge_clean/src/core/constants.dart';

import '../../../../core/color_constants.dart';
class MessageWidget extends StatelessWidget {
  final String message;
  final bool condition; // true = mine
  final String client;
  final String seller;
  final bool showAvatar;
  final bool isRead; // 🔹 NEW

  const MessageWidget({
    super.key,
    required this.message,
    required this.condition,
    required this.client,
    required this.seller,
    required this.showAvatar,
    required this.isRead,
  });

  @override
  Widget build(BuildContext context) {
    final avatarWidget = ClipOval(
      child: SizedBox.fromSize(
        size: const Size.fromRadius(15),
        child: Image.network(
          condition
              ? (client.isNotEmpty
                  ? client
                  : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png")
              : (seller.isNotEmpty
                  ? seller
                  : "https://cdn.pixabay.com/photo/2015/10/05/22/37/blank-profile-picture-973460_1280.png"),
          fit: BoxFit.cover,
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.symmetric(vertical: responsivePadding10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (condition) const Spacer(),

          /// 👤 LEFT AVATAR
          if (!condition)
            showAvatar ? avatarWidget : const SizedBox(width: 30),
          if (!condition) const SizedBox(width: 10),

          /// 💬 MESSAGE BUBBLE
          Column(
            crossAxisAlignment:
                condition ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: responsivePadding20,
                ),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  color: condition
                      ? ColorConstants().primaryColor
                      : ColorConstants().secondaryColor.withOpacity(0.05),
                ),
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.55,
                ),
                child: Text(
                  message,
                  style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: responsiveFontSize16,
                    color: condition
                        ? ColorConstants().screenColor
                        : ColorConstants().secondaryColor,
                  ),
                ),
              ),

              /// ✔ READ STATUS (only for my messages)
              if (condition)
                Padding(
                  padding: const EdgeInsets.only(top: 4, right: 4),
                  child: Icon(
                    isRead ? Icons.done_all : Icons.done,
                    size: 14,
                    color: isRead
                        ? Colors.lightBlueAccent
                        : Colors.white70,
                  ),
                ),
            ],
          ),

          if (condition) const SizedBox(width: 10),

          /// 👤 RIGHT AVATAR
          if (condition)
            showAvatar ? avatarWidget : const SizedBox(width: 30),
        ],
      ),
    );
  }
}
