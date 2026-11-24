import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:rana/core/utils/validator.dart';
import 'package:rana/core/widgets/app_drop_down_search.dart';
import 'package:rana/core/widgets/button.dart';
import 'package:rana/core/widgets/country_picker_widget.dart';
import 'package:rana/features/profile/address/controllers/add_edit_address_controller.dart';
import 'package:rana/features/profile/address/models/address_model.dart';
import 'package:rana/features/profile/address/models/city_model.dart';
import 'package:searchfield/searchfield.dart';
import '../../../core/style/style.dart';
import '../../nav_bar_pages/home/widget/app_bar_nav_bar.dart';

class AddEditAddressPage extends StatelessWidget {
  final AddressModel? addressModel;
  const AddEditAddressPage({this.addressModel});

  @override
  Widget build(BuildContext context) {
    AddEditAddressController controller = Get.put(AddEditAddressController())..initial(addressModel);
    return Scaffold(
      body: SingleChildScrollView(
        child: WillPopScope(
          onWillPop: ()async{
            Get.back(result: false);
            return true;
          },
          child: Form(
            key: controller.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                AppBarNavBar(
                  centerWidget: Text(
                    'Add New Address'.tr,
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
                      ////////////////////////////////
                      SizedBox(height: 15),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          'country'.tr,
                          style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      SizedBox(height: 6),
                      Obx(
                           (){
                            if(controller.countriesLoading){
                              return TextFormField(
                                controller: TextEditingController(),
                                validator: Validator.notNullValidation,
                                decoration: InputDecoration(
                                  enabled: false,
                                  hintText: "country".tr,
                                ),
                              );
                            }else{
                              return AppDropDownSearchWidget(
                                hint: "country".tr,
                                items: controller.countries.map((e) => e.name).toList(),
                                chosenValue: controller.selectedCountry!=''?controller.selectedCountry:'',
                                selectedIndex: (index){
                                  controller.onCountrySelected(controller.countries[index].id);
                                },
                                isChanged: true,
                                validator: Validator.notNullValidation,
                              );
                            }
                          }
                      ),
                      ////////////////////////////////
                      SizedBox(height: 15),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          'city'.tr,
                          style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      SizedBox(height: 6),
                      Obx(
                        ()=> SearchField<CityModel>(
                          controller: controller.cityController,
                          suggestions: controller.cities
                              .map((e) => SearchFieldListItem<CityModel>(
                              e.name,
                              item: e,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10,),
                                child: Text(e.name,overflow: TextOverflow.ellipsis),
                              ),
                            ),
                          ).toList(),
                          suggestionsDecoration: SuggestionDecoration(
                            border: Border.all(color: AppStyle.primaryColor),
                          ),
                          itemHeight: 40,
                          hint: 'city'.tr,
                          validator: (input){
                            print('input is $input');
                            if(input==null||input.isEmpty){
                              print('city validator is ${Validator.notNullValidation(input)}');
                              return Validator.notNullValidation(input);
                            }else{
                              return Validator.cityValidation(input,controller.cityId);
                            }
                          },
                          onSuggestionTap: (SearchFieldListItem<CityModel> city) {
                            controller.onCitySelected(city.item?.id??0,city.item?.name??'');
                          },
                          maxSuggestionsInViewPort: 5,
                        ),
                      ),
                      ////////////////////////////////
                      SizedBox(height: 15),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          'address'.tr,
                          style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      SizedBox(height: 6),
                      Obx(
                        ()=> SearchField<String>(
                          controller: controller.addressController,
                          suggestions: controller.address
                              .map(
                                (e) => SearchFieldListItem<String>(
                              e,
                              item: e,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(e),
                              ),
                            ),
                          ).toList(),
                          suggestionsDecoration: SuggestionDecoration(
                            border: Border.all(color: AppStyle.primaryColor),
                          ),
                          itemHeight: 40,
                          hint: 'address'.tr,
                          validator: Validator.notNullValidation,
                          onSuggestionTap: (SearchFieldListItem<String> e) {
                            controller.addressController.text = e.item!;
                          },
                          onSearchTextChanged: (input){
                            controller.loadAddressByCountry();
                          },
                        ),
                      ),
                      ////////////////////////////////
                      SizedBox(height: 15),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          'street'.tr,
                          style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      SizedBox(height: 6),
                      Obx(
                        ()=> SearchField<String>(
                          controller: controller.streetController,
                          suggestions: controller.streets
                              .map(
                                (e) => SearchFieldListItem<String>(
                              e,
                              item: e,
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Row(
                                  children: [
                                    Text(e),
                                  ],
                                ),
                              ),
                            ),
                          ).toList(),
                          suggestionsDecoration: SuggestionDecoration(
                            border: Border.all(color: AppStyle.primaryColor),
                          ),
                          validator: Validator.notNullValidation,
                          itemHeight: 40,
                          hint: 'street'.tr,
                          onSuggestionTap: (SearchFieldListItem<String> e) {
                            controller.streetController.text = e.item!;
                          },
                          onSearchTextChanged: (input){
                            controller.loadStreetsByCountry();
                          },
                        ),
                      ),
                      ////////////////////////////////
                      SizedBox(height: 15),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          'building number'.tr,
                          style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      SizedBox(height: 6),
                      TextFormField(
                        controller: controller.buildingNumberController,
                        validator: Validator.notNullValidation,
                        decoration: InputDecoration(
                          hintText: "building number".tr,
                        ),
                      ),
                      ////////////////////////////////
                      SizedBox(height: 15),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          'Floor Number'.tr,
                          style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      SizedBox(height: 6),
                      TextFormField(
                        controller: controller.floorController,
                        validator: Validator.notNullValidation,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          hintText: "Floor Number".tr,
                        ),
                      ),
                      ////////////////////////////////
                      SizedBox(height: 15),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          'Apartment Number'.tr,
                          style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      SizedBox(height: 6),
                      TextFormField(
                        controller: controller.apartmentNumberController,
                        validator: Validator.notNullValidation,
                        decoration: InputDecoration(
                          hintText: "Apartment Number".tr,
                        ),
                      ),
                      ////////////////////////////////
                      SizedBox(height: 15),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          'Phone'.tr,
                          style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      SizedBox(height: 6),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Obx(
                                ()=> CountryPickerWidget(
                                  hasError: controller.phoneError.isNotEmpty,
                                  onChanged: (countryCode){
                                    print(countryCode.phoneCode);
                                    controller.onCountryOnChange(countryCode);
                                  },
                                  height: 50,
                                  selectedCountry: controller.country.value,
                            ),
                          ),
                          const SizedBox(
                            width: 6,
                          ),
                          Obx(
                              ()=> Expanded(
                                child: TextFormField(
                                  controller: controller.phoneController,
                                  validator: (input){
                                    if(input==null||input.isEmpty){
                                      controller.phoneError= '${Validator.notNullValidation(input)}';
                                      return Validator.notNullValidation(input);
                                    }else{
                                      if(controller.checkIfCountryCodeIsNull()){
                                        controller.phoneError= 'You must select the country code'.tr;
                                        return 'You must select the country code'.tr;
                                      }else{
                                        controller.phoneError= '';
                                        return Validator.checkIfNumber(input);
                                      }
                                    }
                                  },
                                  keyboardType: TextInputType.phone,
                                  decoration: InputDecoration(
                                      hintText: "Phone".tr,
                                      errorText: controller.phoneError.isNotEmpty?controller.phoneError:null
                                  ),
                                ),
                              ),
                          )
                        ],
                      ),
                      ////////////////////////////////
                      SizedBox(height: 15),
                      Align(
                        alignment: AlignmentDirectional.topStart,
                        child: Text(
                          'Postal Code'.tr,
                          style: Get.textTheme.bodyLarge!.copyWith(color: AppStyle.blackTextColor),
                        ),
                      ),
                      SizedBox(height: 6),
                      TextFormField(
                        controller: controller.postalCodeController,
                        validator: Validator.notNullValidation,
                        decoration: InputDecoration(
                            hintText: "Postal Code".tr
                        ),
                      ),

                      ////////////////////////////////
                      const SizedBox(height: 20,),
                      AppButton(
                        text: controller.type=='add'?'add'.tr:'edit'.tr,
                        height: 50,
                        margin: EdgeInsets.zero,
                        withLoading: true,
                        enabled: true,
                        radius: 6,
                        onTap: ()async=> controller.addEditAddress(),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
