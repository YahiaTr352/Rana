import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/cupertino.dart' as cupertino;

import '../widgets/button.dart';

extension DateUtils on DateTime {
  String getdayName(int index) {
    if (index == 1) {
      return 'Monday';
    } else if (index == 2) {
      return 'Tuesday';
    } else if (index == 3) {
      return 'Wednesday';
    } else if (index == 4) {
      return 'Thursday';
    } else if (index == 5) {
      return 'Friday';
    } else if (index == 6) {
      return 'Saturday';
    } else {
      return 'Sunday';
    }
  }

  String getMonthName(int index) {
    switch (index) {
      case 1:
        return 'January'.tr;
      case 2:
        return 'February'.tr;
      case 3:
        return 'March'.tr;
      case 4:
        return 'April'.tr;
      case 5:
        return 'May'.tr;
      case 6:
        return 'June'.tr;
      case 7:
        return 'July'.tr;
      case 8:
        return 'August'.tr;
      case 9:
        return 'September'.tr;
      case 10:
        return 'October'.tr;
      case 11:
        return 'November'.tr;
      case 12:
        return 'December'.tr;
      default:
        return '';
    }
  }

  bool get isToday {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dateToCheck = DateTime(this.year, this.month, this.day);
    if (today == dateToCheck) return true;
    return false;
  }

  static Future showPlatformDatePicker(BuildContext context,
          {DateTime? initialDate, DateTime? lastDate}) async =>
      GetPlatform.isIOS
          ? await cupertino.showCupertinoModalPopup<DateTime>(
              context: context,
              builder: (_) {
                DateTime? dateTime;
                return Container(
                  height: Get.height * .42,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(5),
                        topRight: Radius.circular(5)),
                    color: Get.theme.scaffoldBackgroundColor,
                  ),
                  padding: cupertino.EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      SizedBox(
                        height: Get.height * .3,
                        child: cupertino.CupertinoDatePicker(
                            mode: cupertino.CupertinoDatePickerMode.date,
                            minimumDate: DateTime(1900),
                            maximumDate:
                                lastDate ?? DateTime.now().add(28.days),
                            initialDateTime: initialDate ?? DateTime.now(),
                            onDateTimeChanged: (val) {
                              dateTime = val;
                            }),
                      ),
                      AppButton(
                        text: 'Confirm'.tr,
                        onTap: () async => Get.back<DateTime>(result: dateTime),
                      )
                    ],
                  ),
                );
              })
          : await showDatePicker(
              context: context,
              initialDate: initialDate ?? DateTime.now(),
              firstDate: DateTime(1900),
              lastDate: lastDate ?? DateTime.now().add(28.days),
            );
}
