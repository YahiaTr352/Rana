import 'package:country_pickers/country.dart';
import 'package:rana/core/constants/api.dart';
import 'package:rana/core/controllers/app_controller.dart';
import 'package:rana/core/controllers/data_controller.dart';
import 'package:rana/core/models/general/response_model.dart';
import 'package:rana/core/widgets/toast.dart';
import 'package:rana/features/profile/address/models/add_address_model.dart';
import 'package:rana/features/profile/address/models/address_model.dart';
import 'package:rana/features/profile/address/models/city_model.dart';
import 'package:rana/features/profile/address/models/country_model.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddEditAddressController extends GetxController{

  DataController dataController = Get.find();
  AppController appController = Get.find();
  final formKey = GlobalKey<FormState>();

  TextEditingController addressController = TextEditingController();
  TextEditingController streetController = TextEditingController();
  TextEditingController phoneController = TextEditingController();
  TextEditingController postalCodeController = TextEditingController();
  TextEditingController buildingNumberController = TextEditingController();
  TextEditingController cityController = TextEditingController();
  TextEditingController floorController = TextEditingController();
  TextEditingController apartmentNumberController = TextEditingController();


  late String type;
  late Map<String, dynamic> userMap;
  late AddAddressModel addAddressModel;

  Rxn<Country> country = Rxn<Country>();
  onCountryOnChange(Country selectedCountry){
    country.value = selectedCountry;
  }
  bool checkIfCountryCodeIsNull(){
    return country.value ==null;
  }

  late int countryId;
  bool countryInitial = false;
  int? cityId;
  
  String selectedCountry ='';
  RxString selectedCity = ''.obs;


  onCountryChange(Country selectedCountry){
    country.value = selectedCountry;
  }

  List<CountryModel> countries = [];
  RxBool _countriesLoading = false.obs;

  int? addressId;
  get countriesLoading => this._countriesLoading.value;
  set countriesLoading(value) => this._countriesLoading.value = value;

  RxList<String> _streets = RxList<String>([]);
  List<String> get streets => this._streets;
  set streets(value) => this._streets.value = value;

  RxBool _streetsLoading = true.obs;
  get streetsLoading => this._streetsLoading.value;
  set streetsLoading(value) => this._streetsLoading.value = value;

  RxList<CityModel> _cities = RxList<CityModel>([]);
  List<CityModel> get cities => this._cities;
  set cities(value) => this._cities.value = value;

  RxBool _citiesLoading = true.obs;
  get citiesLoading => this._citiesLoading.value;
  set citiesLoading(value) => this._citiesLoading.value = value;

  RxBool _addressLoading = false.obs;
  get addressLoading => this._addressLoading.value;
  set addressLoading(value) => this._addressLoading.value = value;

  RxList<String> _address = RxList<String>([]);
  List<String> get address => this._address;
  set address(value) => this._address.value = value;

  //========= Validator Variable =============

  Rx<String> _phoneError = ''.obs;
  String get phoneError => this._phoneError.value;
  set phoneError(String value) => this._phoneError.value = value;


  void loadCountriesData() async {
    countries =[];
    countriesLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: API.getCountries,
    );
    if(response.success){
      response.data.forEach((element) => countries.add(CountryModel.fromJson(element)));
      countriesLoading =false;
    }
  }


  void loadCitiesByCountriesData() async {
    cities =<CityModel>[];
    citiesLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: 'cities-by-country/'+countryId.toString(),
    );
    if(response.success){
      response.data.forEach((element) => cities.add(CityModel.fromJson(element)));
      citiesLoading =false;
    }
  }

  void loadStreetsByCountry() async {
    streets =<String>[];
    streetsLoading =true;
    ResponseModel response;
    response = await dataController.getData(
      url: 'search-address',
      param: {
        'country_id':countryId.toString(),
        'country_code': country.value==null?null:'+${country.value!.phoneCode}',
        'city': cityController.text,
        'search': streetController.text,
        'searchStreet': true
      }
    );
    if(response.success){
      response.data.forEach((element) => streets.add(element['description']));
      streetsLoading =false;
    }
  }

  void loadAddressByCountry() async {
    address =<String>[];
    addressLoading =true;
    ResponseModel response;
    response = await dataController.getData(
        url: 'search-address',
        param: {
          'country_id':countryId.toString(),
          'city': cityController.text,
          'search': addressController.text,
          'searchStreet': false
        }
    );
    if(response.success){
      response.data.forEach((element) => address.add(element['description']));
      addressLoading =false;
    }
  }

  onCountrySelected(int countryId){
    cityController.clear();
    addressController.clear();
    streetController.clear();
    this.countryId = countryId;
    countryInitial = true;
    selectedCity.value = '';
    cities=<CityModel>[];
    citiesLoading = true;
    loadCitiesByCountriesData();
  }

  onCitySelected(int cityId,String cityName){
    this.cityId = cityId;
    this.cityController.text = cityName;
    print('selected city is ${cityId}');
  }
  
  void addEditAddress() async {
    if(formKey.currentState!.validate()){
      print('all valid');
      try{
        initializeAddress();
        print('addEditAddress ${addAddressModel.addToJson()}');
        ResponseModel response;
        response = await dataController.postData(
            url: type=='add'?API.addAddress:API.editAddress,
            body: type=='add'?addAddressModel.addToJson():addAddressModel.editToJson()
        );
        if(response.result??false){
          Get.back();
          appController.showToast(Get.context!, message: response.message!,status: ToastStatus.success);
          Get.back(result: true);
        }else{
          Get.back();
          appController.showToast(Get.context!, message: response.message!);
        }
      }catch(e){
        Get.back();
      }
    }else{
      Get.back();
    }
  }


  @override
  void onInit() async {
    super.onInit();
    loadCountriesData();
  }

  initializeAddress(){
    addAddressModel = AddAddressModel(
        addressId: type=='edit'?addressId:null,
        userId: type=='edit'?appController.user.id:null,
        address: addressController.text,
        street: streetController.text,
        countryId: countryId,
        cityId: cityId!,
        postalCode: postalCodeController.text,
        phone: phoneController.text,
        buildingNumber: buildingNumberController.text,
        countryCode: '+${country.value!.phoneCode}',
        floor: floorController.text,
        apartmentNumber: apartmentNumberController.text,
    );
  }

  initial(AddressModel? addressModel){
    if(addressModel!=null){
      addressController.text = addressModel.address;
      cityController.text = addressModel.cityName;
      streetController.text = addressModel.street;
      buildingNumberController.text = addressModel.buildingNumber;
      floorController.text = addressModel.floor;
      apartmentNumberController.text = addressModel.apartmentNumber;
      phoneController.text = addressModel.phone;
      postalCodeController.text = addressModel.postalCode;
      countryId = addressModel.countryId;
      cityId = addressModel.cityId;
      selectedCountry = addressModel.countryName;
      selectedCity.value = addressModel.cityName;
      addressId = addressModel.id;
      type = 'edit';
      country.value = addressModel.countryCode==null?null:Country(
          isoCode: '',
          phoneCode: addressModel.countryCode??'',
          iso3Code: '',
          name: ''
      );
    }else{
      type = 'add';
    }
    if(type=='edit'){
      print('in edit condition');
      countryInitial =true;
      loadCitiesByCountriesData();
    }
  }

}