// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:rana/core/style/style.dart';
// import 'package:rana/core/widgets/app_drop_down.dart';
// import 'package:rana/core/widgets/app_drop_down_search.dart';
// import 'package:rana/core/widgets/button.dart';
// import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';
//
// import 'setting_controller.dart';
//
// class SettingPage extends StatelessWidget {
//   const SettingPage();
//
//   @override
//   Widget build(BuildContext context) {
//     SettingController controller = Get.put(SettingController());
//     return Scaffold(
//       body: Column(
//         children: [
//           AppBarNavBar(
//             centerWidget: Text(
//               'Setting'.tr,
//               style: Theme.of(context).textTheme.titleLarge!.copyWith(
//                   color: AppStyle.blackTextColor,
//                   fontWeight: AppFontWeight.medium
//               ),
//             ),
//             trailingIcon: SizedBox(width: 35,height: 35,),
//             leadingIcon: Icon(Icons.arrow_back),
//             trailingOnTap: () {},
//             leadingOnTap: () {Get.back();},
//           ),
//           Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 18),
//             child: Column(
//               children: [
//                 const SizedBox(
//                   height: 30,
//                 ),
//                 Align(
//                   alignment: AlignmentDirectional.topStart,
//                   child: Text(
//                     'Language'.tr,
//                     style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 SizedBox(height: 10),
//                 dropDownWidgt(
//                   hintText: "Language".tr,
//                   listValue: controller.languages.map((e) => e).toList(),
//                   chosenValue: controller.chosenLanguage,
//                   afterSelection: (language){
//                     controller.onSelectLanguage(language);
//                   },
//                 ),
//                 const SizedBox(
//                   height: 30,
//                 ),
//                 Align(
//                   alignment: AlignmentDirectional.topStart,
//                   child: Text(
//                     'Currency'.tr,
//                     style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
//                   ),
//                 ),
//                 SizedBox(height: 10),
//                 dropDownWidgt(
//                   hintText: "Currency".tr,
//                   listValue: controller.currencies.map((e) => e).toList(),
//                   chosenValue: controller.chosenCurrency,
//                   afterSelection: (currency){
//                     controller.onSelectCurrency(currency);
//                   },
//                 ),
//                 SizedBox(height: 50),
//                 AppButton(
//                   text: 'Save'.tr,
//                   height: 55,
//                   margin: EdgeInsets.zero,
//                   style: Theme.of(context).textTheme.titleSmall!.copyWith(
//                     color: AppStyle.whiteColor,
//                     fontWeight: FontWeight.bold,
//                   ),
//                   withLoading: true,
//                   enabled: true,
//                   radius: 6,
//                   onTap: ()async=> controller.changeSettings(),
//                 ),
//               ],
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }
