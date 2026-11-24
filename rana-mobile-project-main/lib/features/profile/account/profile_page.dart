import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/features/profile/account/controllers/profile_controller.dart';
import 'widgets/account_orders_section_widget.dart';
import 'widgets/profile_auth_section_widget.dart';
import 'widgets/profile_list_info_choices_widget.dart';
import 'widgets/profile_name_and_image_widget.dart';

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    ProfileController controller = Get.put(ProfileController());
    return SafeArea(
      child: Scaffold(
        body: SingleChildScrollView(
          child: Column(
            children: [
              const ProfileNameAndImageWidget(),
              const SizedBox(height: 10,),
              const AccountOrdersSectionWidget(),
              const SizedBox(height: 25,),
              Container(
                height: 10,
                color: AppStyle.spacesColor,
              ),
              const SizedBox(height: 40,),
              const profileListInfoChoicesWidget(),
              const SizedBox(height: 12,),
              const ProfileAuthSectionWidget(),
            ],
          ),
        ),
      ),
    );
  }
}
