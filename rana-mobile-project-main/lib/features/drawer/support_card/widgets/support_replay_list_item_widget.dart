import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:rana/features/drawer/support_card/models/support_card_replay_model.dart';

class SupportReplayListItemWidget extends StatelessWidget {
  final bool isSender;
  final bool showDate;
  final SupportCardReplayModel replayModel;
  const SupportReplayListItemWidget({required this.isSender,required this.showDate,required this.replayModel});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisAlignment: isSender?MainAxisAlignment.end:MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Visibility(
              visible: isSender==false,
              child: Padding(
                padding: EdgeInsetsDirectional.only(end: 10),
                child: CachedImageWidget(
                  imageUrl: replayModel.image??'',
                  width: 40,
                  height: 40,
                  isCircular: true,
                ),
              ),
            ),
            Container(
              width: 220,
              decoration: AppDecorations.oneSideRadiusDecoration(
                isSender?AppStyle.primaryColor:AppStyle.whiteBackgroundColor,
                10,
                bottomEnd: isSender?false:true,
                bottomStart: isSender?true:false,
                topStart: true,
                topEnd: true
              ),
              padding: EdgeInsets.symmetric(horizontal: 10,vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Html(
                    data: replayModel.reply,
                    style: isSender?{
                    "body": Style(
                        color: Colors.white,
                      ),
                    }:{}
                  ),
                  Visibility(
                    visible: replayModel.files.isNotEmpty,
                    child: Container(
                      width: Get.width,
                      padding: EdgeInsets.symmetric(horizontal: 10,vertical: 8),
                      color: AppStyle.whiteColor,
                      child: Wrap(
                        children: [
                          for(int i=0;i< replayModel.files.length;i++)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 2),
                              child: CachedImageWidget(imageUrl: replayModel.files[i],width: 50,height: 70,),
                            )
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

          ],
        ), 
        Visibility(visible: showDate,child: const SizedBox(height: 10,)),
        Visibility(visible: showDate,child: Text(replayModel.date,style: Theme.of(context).textTheme.labelMedium!.copyWith(fontWeight: AppFontWeight.bold,color: AppStyle.blackTextColor),))
      ],
    );
  }
}
