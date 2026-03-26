import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';

class SignupController extends GetxController {
  final AuthController authController = Get.put(AuthController());

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  var isFormValid = false.obs;

  void validateForm() {
    isFormValid.value = formKey.currentState?.validate() ?? false;
    print('checking form validity: ${isFormValid.value}');
  }

  void onRegister(BuildContext context) {
    print('signup button clicked!');
    if (isFormValid.value) {
      print('form looks good, pinging auth controller');
      authController.registerUser(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        password: passwordController.text.trim(),
        context: context,
      );
    } else {
      print('form is invalid, ignoring click');
    }
  }

  @override
  void onClose() {
    print('cleaning up signup controllers');
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
