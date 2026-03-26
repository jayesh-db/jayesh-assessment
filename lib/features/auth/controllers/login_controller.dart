import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'auth_controller.dart';
import '../../../core/validation.dart';

class LoginController extends GetxController {
  final AuthController authController = Get.put(AuthController());

  final GlobalKey<FormState> emailFormKey = GlobalKey<FormState>();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  var isEmailFormValid = false.obs;

  final GlobalKey<FormState> phoneFormKey = GlobalKey<FormState>();
  final TextEditingController phoneController = TextEditingController();
  late List<TextEditingController> otpControllers;
  
  var isPhoneValid = false.obs;
  var isOtpValid = false.obs;
  var isOtpSent = false.obs;
  var timerStart = 30.obs;
  Timer? _timer;

  @override
  void onInit() {
    super.onInit();
    print('initializing login controller');
    otpControllers = List.generate(6, (index) => TextEditingController());
  }

  void validateEmailForm() {
    isEmailFormValid.value = emailFormKey.currentState?.validate() ?? false;
    print('email form valid? ${isEmailFormValid.value}');
  }

  void onEmailLogin(BuildContext context) {
    print('email login button tapped');
    if (isEmailFormValid.value) {
      authController.loginWithEmail(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
        context: context,
      );
    } else {
      print('email form is not valid yet');
    }
  }

  void validatePhone() {
    isPhoneValid.value = Validation.validatePhone(phoneController.text) == null;
    print('phone valid? ${isPhoneValid.value}');
  }

  void validateOtp() {
    String otp = otpControllers.map((c) => c.text).join();
    isOtpValid.value = otp.length == 6;
    print('otp valid? ${isOtpValid.value} (length: ${otp.length})');
  }

  void startTimer() {
    print('starting 30s countdown for otp');
    timerStart.value = 30;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (timerStart.value <= 0) {
        print('timer reached zero, user can resend now');
        timer.cancel();
      } else {
        timerStart.value--;
      }
    });
  }

  void sendOtp(BuildContext context) {
    print('send otp button clicked');
    if (isPhoneValid.value) {
      String phoneFormat = '+91${phoneController.text.trim()}';
      print('formatted phone: $phoneFormat');
      authController.loginWithPhone(phoneFormat, context);
      isOtpSent.value = true;
      startTimer();
    } else {
      print('bad phone number, ignoring');
    }
  }

  void verifyOtp(BuildContext context) {
    print('verify otp tapped');
    if (isOtpValid.value) {
      String otp = otpControllers.map((c) => c.text).join();
      print('sending otp $otp for verification');
      authController.verifyOTP(otp, context);
    }
  }

  void resetPhoneFlow() {
    print('user wants to change phone number, resetting states');
    isOtpSent.value = false;
    for (var c in otpControllers) {
      c.clear();
    }
    isOtpValid.value = false;
    _timer?.cancel();
  }

  @override
  void onClose() {
    print('killing login controller variables');
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    for (var c in otpControllers) {
      c.dispose();
    }
    _timer?.cancel();
    super.onClose();
  }
}
