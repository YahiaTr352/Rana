// import 'package:rana/core/routes.dart';
// import 'package:rana/core/style/decorations.dart';
// import 'package:rana/core/style/style.dart';
// import 'package:rana/core/utils/ui_helper.dart';
// import 'package:rana/core/widgets/skeleton_widget.dart';
// import 'package:flutter/material.dart';
//
// class ProductListItemShimmer extends StatelessWidget {
//   const ProductListItemShimmer();
//
//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10),
//       child: Row(
//         children: [
//           SkeletonWidget(
//             width: 114,
//             height: 114,
//             radius: 0,
//           ),
//           const SizedBox(width: 10,),
//           Expanded(
//             child: Padding(
//               padding: const EdgeInsets.symmetric(vertical: 10),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                 children: [
//                   SkeletonWidget(
//                     width: 70,
//                     height: 10,
//                     radius: 0,
//                   ),
//                   const SizedBox(height: 12,),
//                   SkeletonWidget(
//                     width: double.infinity,
//                     height: 10,
//                     radius: 0,
//                   ),
//                   const SizedBox(height: 8,),
//                   SkeletonWidget(
//                     width: double.infinity,
//                     height: 10,
//                     radius: 0,
//                   ),
//                   const SizedBox(height: 8,),
//                   SkeletonWidget(
//                     width: 80,
//                     height: 10,
//                     radius: 0,
//                   ),
//                 ],
//               ),
//             ),
//           ),
//
//         ],
//       ),
//     );
//   }
// }
