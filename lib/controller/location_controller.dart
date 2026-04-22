import 'package:mygenie_restaurant/controller/cart_controller.dart';
import 'package:mygenie_restaurant/data/api/api_checker.dart';
import 'package:mygenie_restaurant/data/model/response/address_model.dart';
import 'package:mygenie_restaurant/data/model/response/get_delivery_charge_response.dart';
import 'package:mygenie_restaurant/data/model/response/prediction_model.dart';
import 'package:mygenie_restaurant/data/model/response/response_model.dart';
import 'package:mygenie_restaurant/data/model/response/search_address_detail_model.dart';
import 'package:mygenie_restaurant/data/repository/location_repo.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LocationController extends GetxController implements GetxService {
  final LocationRepo locationRepo;
  LocationController({required this.locationRepo});
  bool _isLoading = false;
  bool get isLoading => _isLoading;
  GetDeliveryChargesResponse? _getDeliveryChargesResponse;

  List<AddressModel> _addressList = [];
  List<AddressModel> get addressList => _addressList;
  GetDeliveryChargesResponse? get getDeliveryChargesResponse =>
      _getDeliveryChargesResponse;

  List<PredictionModel> _predictionList = [];

  Future<void> getAddressList(String phoneNumber, {String? dialCode}) async {
    _addressList = [];
    Response response =
        await locationRepo.getAllAddress(phoneNumber, dialCode??'+91');
    if (response.statusCode == 200) {
      response.body['addresses'].forEach((address) {
        _addressList.add(AddressModel.fromJson(address));
      });
    } else if (response.statusText == 'No user register with this mobile no') {
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<SearchAddressDetailModel?> getSearchAddressDetail(
      String placeId) async {
    SearchAddressDetailModel? placeDetail;
    Response response = await locationRepo.addressDetail(placeId);
    if (response.statusCode == 200) {
      placeDetail = SearchAddressDetailModel.fromJson(response.body);
    } else {
      ApiChecker.checkApi(response);
    }
    return placeDetail;
  }

  Future<ResponseModel> addAddress(AddressModel addressModel, bool fromCheckout,
      int restaurantZoneId) async {
    _isLoading = true;
    update();
    Response response = await locationRepo.addAddress(addressModel);
    _isLoading = false;
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      if (fromCheckout &&
          !response.body['zone_ids'].contains(restaurantZoneId)) {
        responseModel = ResponseModel(
            false, 'Your selected location is from different zone');
      } else {
        await getAddressList(Get.find<CartController>().selectedCustomer == null
            ? addressModel.contactPersonNumber!
            : Get.find<CartController>().selectedCustomer!.phone);

        // Get.find<OrderController>().setAddressIndex(0);
        String message = response.body["message"];
        responseModel = ResponseModel(true, message);
      }
    } else {
      responseModel = ResponseModel(
          false,
          response.statusText == 'Out of coverage!'
              ? 'service_not_available_in_this_area'.tr
              : response.statusText);
    }
    update();
    return responseModel;
  }

  Future<void> getDeliveryCharges(
      {double? addLat, double? addLong, String? restId}) async {
    Response response = await locationRepo.getDeliveryCharges(
        'destination_lat=$addLat&destination_lng=$addLong&restaurant_id=$restId');
    if (response.statusCode == 200) {
      _getDeliveryChargesResponse =
          GetDeliveryChargesResponse.fromJson(response.body);
    } else {
      ApiChecker.checkApi(response);
    }
    update();
  }

  Future<ResponseModel> updateAddress(AddressModel addressModel,
      bool fromCheckout, int restaurantZoneId) async {
    _isLoading = true;
    update();
    Response response = await locationRepo.updateAddress(addressModel);
    _isLoading = false;
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      if (fromCheckout &&
          !response.body['zone_ids'].contains(restaurantZoneId)) {
        responseModel = ResponseModel(
            false, 'Your selected location is from different zone');
      } else {
        await getAddressList(Get.find<CartController>().selectedCustomer == null
            ? addressModel.contactPersonNumber!
            : Get.find<CartController>().selectedCustomer!.phone);

        // Get.find<OrderController>().setAddressIndex(0);
        String message = response.body["message"];
        responseModel = ResponseModel(true, message);
      }
    } else {
      responseModel = ResponseModel(
          false,
          response.statusText == 'Out of coverage!'
              ? 'service_not_available_in_this_area'.tr
              : response.statusText);
    }
    update();
    return responseModel;
  }

  Future<ResponseModel> deleteAddress(int id, int i) async {
    _isLoading = true;
    update();
    Response response = await locationRepo.deleteAddress(id);
    _isLoading = false;
    ResponseModel responseModel;
    if (response.statusCode == 200) {
      // Get.find<OrderController>().setAddressIndex(0);
      String message = response.body["message"];

      responseModel = ResponseModel(true, message);
      _addressList.removeAt(i);
    } else {
      responseModel = ResponseModel(false, response.statusText);
    }
    update();
    return responseModel;
  }

  clearAddressList() {
    _addressList = [];
    update();
  }

  Future<List<PredictionModel>> searchLocation(
      BuildContext context, String text) async {
    if (text.isNotEmpty) {
      Response response = await locationRepo.searchLocation(text);
      if (response.statusCode == 200 && response.body['status'] == 'OK') {
        _predictionList = [];
        response.body['predictions'].forEach((prediction) =>
            _predictionList.add(PredictionModel.fromJson(prediction)));
      } else {
        // showCustomSnackBar(
        //     response.body['error_message'] ?? response.bodyString);
      }
    }
    return _predictionList;
  }
}
