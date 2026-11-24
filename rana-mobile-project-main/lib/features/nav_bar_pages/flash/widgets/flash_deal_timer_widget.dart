import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../core/style/style.dart';
import 'timer_item_widget.dart';


class FlashDealTimerWidget extends StatefulWidget {
  final int diffDays;
  final int diffHours;
  final int diffMin;
  final int diffSeconds;
  const FlashDealTimerWidget({required this.diffSeconds,required this.diffMin,required this.diffHours,required this.diffDays});

  @override
  _FlashDealTimerWidgetState createState() => _FlashDealTimerWidgetState();
}

class _FlashDealTimerWidgetState extends State<FlashDealTimerWidget> {


  int difference = 0;
  int currentSeconds = 0;

  late String timerHours = widget.diffHours.toString();
  late String timerMinutes = widget.diffMin.toString();
  late String timerSeconds = widget.diffSeconds.toString();
  late int days = widget.diffDays;

  startTimeout() {
    Timer.periodic(Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          currentSeconds = timer.tick;
          intToTimeLeft(difference);
          if (timer.tick >= difference) timer.cancel();
        });
      }
    });
  }

  intToTimeLeft(int value) {
    int h, m, s;
    int stepHour = 0;
    h = (value-currentSeconds) ~/ 3600;
    timerHours = h.toString();
    m = ((value-currentSeconds) - (h * 3600)) ~/ 60;
    timerMinutes = m.toString();
    s = (value-currentSeconds) - (h * 3600) - (m * 60);
    timerSeconds = s.toString();
    if(h>24){
      days = h  ~/ 24;
      stepHour = h % 24;
      timerHours = stepHour.toString();
    }
  }

  @override
  void initState() {
    super.initState();
    difference = (widget.diffMin*60)+(widget.diffHours*60*60)+(widget.diffDays*24*60*60)+widget.diffSeconds;
    startTimeout();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        TimerItemWidget(
          title: 'days'.tr,
          value: days.toString(),
        ),
        Text(
          ':',
          style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: AppStyle.primaryColor),
        ),
        TimerItemWidget(
          title: 'hours'.tr,
          value: timerHours,
        ),
        Text(
          ':',
          style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: AppStyle.primaryColor),
        ),
        TimerItemWidget(
          title: 'minutes'.tr,
          value: timerMinutes,
        ),
        Text(
          ':',
          style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: AppStyle.primaryColor),
        ),
        TimerItemWidget(
          title: 'seconds'.tr,
          value: timerSeconds,
        ),
      ],
    );
  }
}
