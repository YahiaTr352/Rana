import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/constants/enum.dart';
import 'package:rana/core/style/decorations.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/app_text_feild.dart';
import 'package:rana/features/drawer/support_card/controllers/support_card_details_controller.dart';


class TypingCommentSectionWidget extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    SupportCardDetailController controller = Get.find();
    return Container(
      height: 50,
      margin: EdgeInsets.symmetric(horizontal: 20,vertical: 20),
      padding: EdgeInsets.symmetric(horizontal: 20),
      decoration: AppDecorations.borderedDecoration(8, AppStyle.dividerColor, AppStyle.whiteColor),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            icon: Icon(Icons.attach_file,color: AppStyle.primaryColor,),
            onPressed: ()=> controller.imgFromGallery(),
          ),
          const SizedBox(width: 10,),
          Expanded(
            child: AppTextField(
              controller.fieldController,
              type: FieldTypeEnum.BorderLess,
              hint: 'typing here'.tr,
            ),
          ),
          const SizedBox(width: 10,),
          IconButton(
            icon: Icon(Icons.send,color: AppStyle.primaryColor,),
            onPressed: ()=> controller.fieldController.text.isNotEmpty?controller.sendReplay():null,
          ),
        ],
      ),
    );
  }
}
