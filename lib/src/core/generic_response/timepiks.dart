import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class TimePickerBottomSheet {
  static Future<TimeOfDay?> pick(
    BuildContext context, {
    TimeOfDay? initialTime,
    Color confirmColor = Colors.blue,
  }) {
    final TimeOfDay baseTime = initialTime ?? TimeOfDay.now();

    return showModalBottomSheet<TimeOfDay>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        int hour12 = baseTime.hourOfPeriod == 0 ? 12 : baseTime.hourOfPeriod;
        int minute = baseTime.minute;
        String period = baseTime.period == DayPeriod.am ? 'AM' : 'PM';

        return Container(
          height: 300,
          padding: const EdgeInsets.only(top: 12),
          child: Column(
            children: [
              Container(
                width: 50,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Row(
                  children: [
                    // ⏰ Hour
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(
                          initialItem: hour12 - 1,
                        ),
                        onSelectedItemChanged: (value) {
                          hour12 = value + 1;
                        },
                        children: List.generate(
                          12,
                          (i) => Center(
                            child: Text(
                              (i + 1).toString().padLeft(2, '0'),
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 🕑 Minute
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(
                          initialItem: minute,
                        ),
                        onSelectedItemChanged: (value) {
                          minute = value;
                        },
                        children: List.generate(
                          60,
                          (i) => Center(
                            child: Text(
                              i.toString().padLeft(2, '0'),
                              style: const TextStyle(fontSize: 18),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 🌗 AM / PM
                    Expanded(
                      child: CupertinoPicker(
                        itemExtent: 40,
                        scrollController: FixedExtentScrollController(
                          initialItem: period == 'AM' ? 0 : 1,
                        ),
                        onSelectedItemChanged: (value) {
                          period = value == 0 ? 'AM' : 'PM';
                        },
                        children: const [
                          Center(
                              child:
                                  Text("AM", style: TextStyle(fontSize: 18))),
                          Center(
                              child:
                                  Text("PM", style: TextStyle(fontSize: 18))),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: CupertinoButton(
                  color: confirmColor,
                  borderRadius: BorderRadius.circular(8),
                  onPressed: () {
                    int finalHour = hour12 % 12;
                    if (period == 'PM') finalHour += 12;

                    Navigator.pop(
                      context,
                      TimeOfDay(hour: finalHour, minute: minute),
                    );
                  },
                  child: const Text(
                    "Valider",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}
