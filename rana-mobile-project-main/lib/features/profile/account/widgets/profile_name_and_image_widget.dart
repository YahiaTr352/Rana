import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/routes.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/cached_image_widget.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ProfileNameAndImageWidget extends StatelessWidget {
  const ProfileNameAndImageWidget();

  @override
  Widget build(BuildContext context) {
    AppController controller = Get.find();
    return InkWell(
      onTap: ()async=> Nav.to(Pages.editProfile),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 25,horizontal: 20),
        child: Row(
          children: [
            Obx(
               ()=> CachedImageWidget(
                imageUrl: controller.user.avatarOriginal.value,
                width: 44,
                height: 44,
                isCircular: true,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10,),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Obx(
                      ()=> Text(
                        controller.user.name.value,
                        style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppStyle.blackTextColor),
                      )
                  ),
                  const SizedBox(height: 2,),
                  Text(
                    controller.user.email,
                    style: Theme.of(context).textTheme.bodyMedium!.copyWith(color: AppStyle.secondaryColor),
                  ),
                ],
              ),
            ),

            AppButton(
              text: 'edit profile'.tr,
              onTap: ()async=> Nav.to(Pages.editProfile),
              borderColor: AppStyle.whiteColor,
              height: 30,
              padding: EdgeInsets.symmetric(horizontal: 10),
              withLoading: false,
              enabled: false,
            ),
          ],
        ),
      ),
    );
  }
}
