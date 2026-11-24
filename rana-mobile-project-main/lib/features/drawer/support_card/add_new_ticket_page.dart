import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/style/style.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/features/drawer/support_card/controllers/add_new_ticket_controller.dart';
import 'package:rana/features/nav_bar_pages/home/widget/app_bar_nav_bar.dart';

class AddNewTicketPage extends StatelessWidget {
  const AddNewTicketPage();

  @override
  Widget build(BuildContext context) {
    AddNewTicketController controller = Get.put(AddNewTicketController());
    return Scaffold(
      body: SingleChildScrollView(
        child: WillPopScope(
          onWillPop: ()async{
            Get.back(result: false);
            return true;
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              AppBarNavBar(
                centerWidget: Text(
                  'Add New Ticket'.tr,
                  style: Theme.of(context).textTheme.titleLarge!.copyWith(
                      color: AppStyle.blackTextColor,
                      fontWeight: AppFontWeight.medium
                  ),
                ),
                trailingIcon: SizedBox(width: 35,height: 35,),
                leadingIcon: Icon(Icons.arrow_back),
                trailingOnTap: () {},
                leadingOnTap: () {Get.back(result: false);},
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20,vertical: 15),
                child: Column(
                  children: [
                    SizedBox(height: 16),
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Text(
                        'Add New Ticket'.tr,
                        style: Get.textTheme.titleLarge!.copyWith(color: AppStyle.blackTextColor,fontWeight: FontWeight.bold),
                      ),
                    ),
                    SizedBox(height: 25),

                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Text(
                        'Subject'.tr,
                        style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                      ),
                    ),
                    SizedBox(height: 12),
                    Obx(
                       ()=> TextFormField(
                        controller: controller.subject,
                        validator: Validator.notNullValidation,
                        decoration: InputDecoration(
                            hintText: "Subject".tr,
                            errorText: controller.subjectError.isNotEmpty?controller.subjectError:null
                        ),
                      ),
                    ),
                    ////////////////////////////////
                    SizedBox(height: 20),
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Text(
                        'Detail'.tr,
                        style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                      ),
                    ),
                    SizedBox(height: 12),
                    Obx(
                      ()=> TextFormField(
                        controller: controller.detail,
                        validator: Validator.notNullValidation,
                        decoration: InputDecoration(
                            hintText: "Detail".tr,
                            errorText: controller.detailError.isNotEmpty?controller.detailError:null
                        ),
                      ),
                    ),
                    ////////////////////////////////
                    SizedBox(height: 20),
                    Align(
                      alignment: AlignmentDirectional.topStart,
                      child: Text(
                        'choose a file'.tr,
                        style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                      ),
                    ),
                    SizedBox(height: 12),
                    Container(
                      height: 50,
                      decoration: BoxDecoration(
                        border: Border.all(color: AppStyle.lightGreyColor),
                      ),
                      // padding: EdgeInsets.symmetric(horizontal: 15,vertical: 12),
                      child: Row(
                        children: [
                          const SizedBox(width: 10,),
                          InkWell(
                            onTap: ()=> controller.imgFromGallery(),
                            child: Text(
                              'choose a file'.tr,
                              style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                            ),
                          ),
                          VerticalDivider(
                            color: AppStyle.lightGreyColor,
                          ),
                          Expanded(
                            child: Obx(
                                ()=> Text(
                                  controller.filename.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                            ),
                          )
                        ],
                      ),
                    ),
                    SizedBox(height: 12),
                    ////////////////////////////////
                    const SizedBox(height: 20,),
                    AppButton(
                      text: 'add'.tr,
                      height: 50,
                      margin: EdgeInsets.zero,
                      withLoading: true,
                      enabled: true,
                      radius: 6,
                      onTap: ()async=> controller.addNewTicket(),
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
