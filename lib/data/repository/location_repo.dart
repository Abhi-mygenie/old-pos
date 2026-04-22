import 'package:mygenie_restaurant/data/api/api_client.dart';
import 'package:mygenie_restaurant/data/model/response/address_model.dart';
import 'package:mygenie_restaurant/util/app_constants.dart';
import 'package:get/get.dart';
import 'package:get/get_connect/http/src/response/response.dart';

class LocationRepo {
  final ApiClient apiClient;
  LocationRepo({required this.apiClient});

  Future<Response> getAllAddress(String phoneNumber, String dialCode) {
    return apiClient.postData(
      AppConstants.GET_ADDRESS_LIST_URI,
      {'custmer_mobile': phoneNumber, 'dial_code': dialCode},
    );
  }

  Future<Response> addressDetail(String placeId) {
    return apiClient.getData(
      '${AppConstants.GET_ADDRESS_DETAIL_URI}$placeId',
    );
  }

  Future<Response> getDeliveryCharges(String url) {
    return apiClient.getData(
      '${AppConstants.getDeliveryChargesUri}?$url',
    );
  }

  Future<Response> addAddress(AddressModel addressModel) {
    return apiClient.postData(
      AppConstants.ADD_ADDRESS_URI,
      addressModel.toJson(),
    );
  }

  Future<Response> updateAddress(AddressModel addressModel) {
    return apiClient.postData(
      '${AppConstants.UPDATE_ADDRESS_URI}/${addressModel.id}',
      addressModel.toJson(),
    );
  }

  Future<Response> deleteAddress(int id) {
    return apiClient.deleteData(
      '${AppConstants.DELETE_ADDRESS_URI}/$id',
    );
  }

  Future<Response> searchLocation(String text) {
    return apiClient.getData(
      '${AppConstants.SEARCH_LOCATION_URI}?search_text=$text',
    );
  }
}
