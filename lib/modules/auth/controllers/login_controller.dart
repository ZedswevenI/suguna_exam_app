import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:suguna_exam_app/data/services/sessions.dart';
import '../../../core/routes/app_routes.dart';
import '../../../core/services/assigment_api_services.dart';
import '../../../core/services/service_locator.dart';
import '../../../core/services/tablet_owner.dart';
import '../../../data/services/store_service.dart';

class LoginController extends GetxController {
  final usernameController = TextEditingController(
    text: kDebugMode ? '9020642480004' : "",
  );
  final passwordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  var isLoading = false.obs;
  var obscurePassword = true.obs;
  var loginSuccess = false.obs;

  final _apiService = ServiceLocator.get<AssignmentApiServices>();
  final StorageService _storage = StorageService();

  @override
  void onReady() {
    checkLogin();
    super.onReady();
  }


  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }

  void togglePasswordVisibility() {
    obscurePassword.value = !obscurePassword.value;
  }

  void gotoLogin(BuildContext? context) async {
    final enrolment = usernameController.text.trim();
    if (enrolment.isEmpty) {
      Get.snackbar(
        'Enrolment number required',
        'Please enter your enrolment number to login.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }
    final owner = await tabletOwner();
    if (owner != null && owner != enrolment) {
      Get.snackbar(
        'Another student',
        'This tablet belongs to another student.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: const Color(0xFFDC2626),
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return;
    }
    isLoading.value = true;
    try {
      final response = await _apiService.login(enrolment);
      if (response['status']) {
        Session.instance.currentUser = response;
        _storage.saveUser(response);
        Get.offAllNamed(AppRoutes.discussion, arguments: response);
      } else {
        Get.snackbar('Error', response['message']);
      }
    } catch (e) {
      Get.snackbar('Error', "$e");
    } finally {
      isLoading.value = false;
    }
  }

  void checkLogin() {
    if (_storage.isLoggedIn) {
      Session.instance.currentUser = _storage.getUser();
      Get.offAllNamed(AppRoutes.discussion);
    }
  }
}
