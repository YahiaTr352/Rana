import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/drawer/support_card/models/support_card_model.dart';

import '../../../../core/widgets/cached_image_widget.dart';

class SupportCardTicketWidget extends StatelessWidget {
  final SupportCardModel supportCard;
  SupportCardTicketWidget({required this.supportCard,});


  @override
  Widget build(BuildContext context) {
    final ValueNotifier<bool> isExpanded = ValueNotifier(false);
    return ValueListenableBuilder(
      valueListenable: isExpanded,
      builder: (context,bool expanded,_){
        return Container(
          decoration: AppDecorations.borderedDecoration(0, AppStyle.dividerColor,AppStyle.whiteColor),
          child: Theme(
            data: ThemeData().copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              onExpansionChanged: (value) {
                isExpanded.value = value;
              },
              trailing: TextButton(
                child: Text(
                  supportCard.status,
                  style: Theme.of(context)
                      .textTheme
                      .labelLarge!
                      .copyWith(color: AppStyle.whiteColor),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: AppStyle.redColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: EdgeInsets.zero,
                ),
                onPressed: null,
              ),
              tilePadding: EdgeInsets.symmetric(horizontal: 10),
              childrenPadding: EdgeInsets.zero,
              title: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: AppStyle.primaryColor,
                    child: Center(child: Icon(expanded?Icons.keyboard_arrow_up:Icons.keyboard_arrow_down,color: Colors.white,size: 18,)),
                  ),
                  const SizedBox(width: 10,),
                  Expanded(
                    child: Text(
                      supportCard.subject,
                      maxLines: 1,
                      style: Theme.of(context).textTheme.bodySmall!.copyWith(
                          color: AppStyle.blackTextColor, fontWeight: AppFontWeight.medium),
                    ),
                  ),
                ],
              ),
              children: [
                Container(
                  color: AppStyle.whiteColor,
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(
                        color: AppStyle.dividerColor,
                        height: 30,
                      ),
                      Row(
                        children: [
                          Text(
                            'Ticket ID'.tr,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 20,),
                          Text(
                            '#${supportCard.code}',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(color: AppStyle.blackTextColor),
                          ),
                        ],
                      ),
                      Divider(
                        color: AppStyle.dividerColor,
                        height: 30,
                      ),
                      Row(
                        children: [
                          Text(
                            'Details'.tr,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 20,),
                          Text(
                            supportCard.details,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(color: AppStyle.blackTextColor),
                          ),
                        ],
                      ),

                      Divider(
                        color: AppStyle.dividerColor,
                        height: 30,
                      ),
                      Visibility(
                        visible: supportCard.files.isNotEmpty,
                        child: Row(
                          children: [
                            Text(
                              'Files'.tr,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium!
                                  .copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(width: 20,),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: CachedImageWidget(imageUrl: supportCard.files.isNotEmpty?supportCard.files[0]:'',width: 50,height: 70,),
                            )
                          ],
                        ),
                      ),
                      Visibility(
                        visible: supportCard.files.isNotEmpty,
                        child: Divider(
                          color: AppStyle.dividerColor,
                          height: 20,
                        ),
                      ),
                      // Row(
                      //   children: [
                      //     Text(
                      //       'Sending Date',
                      //       style: Theme.of(context)
                      //           .textTheme
                      //           .bodyMedium!
                      //           .copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
                      //     ),
                      //     const SizedBox(width: 20,),
                      //     Text(
                      //       supportCard.createdAt,
                      //       style: Theme.of(context)
                      //           .textTheme
                      //           .bodyMedium!
                      //           .copyWith(color: AppStyle.blackTextColor),
                      //     ),
                      //   ],
                      // ),
                      // SizedBox(height: 15,),
                      // Divider(
                      //   color: AppStyle.dividerColor,
                      //   height: 0,
                      // ),
                      SizedBox(height: 3,),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Options'.tr,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium!
                                .copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(width: 20,),
                          TextButton(
                            child: Row(
                              children: [
                                Text(
                                  'View Replays'.tr,
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodyMedium!
                                      .copyWith(color: AppStyle.primaryColor),
                                ),
                                const SizedBox(width: 2,),
                                Icon(Icons.keyboard_arrow_right_rounded,color: AppStyle.primaryColor,)
                              ],
                            ),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                            ),
                            onPressed: ()=> Nav.to(Pages.supportCardDetail,arguments: {"id":supportCard.id.toString()}),
                          )
                        ],
                      ),
                      const SizedBox(height: 5,),
                    ],
                  ),
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
