import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';

import '../../../core/validation.dart';
import '../../../widgets/common_button.dart';
import '../../../widgets/common_textfield.dart';
import '../../../widgets/otp_field.dart';
import '../controllers/login_controller.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Login'),
          centerTitle: true,
          elevation: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Email'),
              Tab(text: 'Phone OTP'),
            ],
          ),
        ),
        body: const SafeArea(
          child: TabBarView(
            children: [
              _EmailLoginView(),
              _PhoneLoginView(),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmailLoginView extends StatelessWidget {
  const _EmailLoginView();

  @override
  Widget build(BuildContext context) {
    final LoginController c = Get.put(LoginController());

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      child: Form(
        key: c.emailFormKey,
        onChanged: c.validateEmailForm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Text(
              'Welcome Back',
              style: Theme.of(context).textTheme.headlineLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              'Login securely with your Email.',
              style: Theme.of(context).textTheme.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            CommonTextField(
              controller: c.emailController,
              hintText: 'Email Address',
              keyboardType: TextInputType.emailAddress,
              validator: Validation.validateEmail,
            ),
            const SizedBox(height: 16),
            CommonTextField(
              controller: c.passwordController,
              hintText: 'Password',
              obscureText: true,
              validator: Validation.validatePassword,
            ),
            const SizedBox(height: 40),
            Obx(() => CommonButton(
                  text: 'Login',
                  isLoading: c.authController.isLoading.value,
                  onPressed: c.isEmailFormValid.value ? () => c.onEmailLogin(context) : null,
                )),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Don't have an account? "),
                GestureDetector(
                  onTap: () => context.go('/signup'),
                  child: Text(
                    'Register',
                    style: TextStyle(
                      color: Theme.of(context).primaryColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PhoneLoginView extends StatelessWidget {
  const _PhoneLoginView();

  @override
  Widget build(BuildContext context) {
    final LoginController c = Get.put(LoginController());

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 10),
          Text(
            'Welcome Back',
            style: Theme.of(context).textTheme.headlineLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Obx(() => Text(
                c.isOtpSent.value
                    ? 'Enter the 6-digit code sent to your phone'
                    : 'Login securely with your Phone.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              )),
          const SizedBox(height: 40),
          Obx(() {
            if (!c.isOtpSent.value) {
              return Column(
                children: [
                  Form(
                    key: c.phoneFormKey,
                    onChanged: c.validatePhone,
                    child: CommonTextField(
                      controller: c.phoneController,
                      hintText: 'Phone Number (10 digits)',
                      keyboardType: TextInputType.phone,
                      validator: Validation.validatePhone,
                    ),
                  ),
                  const SizedBox(height: 40),
                  CommonButton(
                    text: 'Login with OTP',
                    isLoading: c.authController.isLoading.value,
                    onPressed: c.isPhoneValid.value ? () => c.sendOtp(context) : null,
                  ),
                ],
              );
            } else {
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List.generate(
                      6,
                      (index) => OtpField(
                        controller: c.otpControllers[index],
                        autofocus: index == 0,
                        onChanged: (value) => c.validateOtp(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (c.timerStart.value > 0)
                    Text(
                      'Resend code in ${c.timerStart.value} seconds',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Theme.of(context).disabledColor),
                    )
                  else
                    GestureDetector(
                      onTap: () => c.sendOtp(context),
                      child: Text(
                        'Resend Code',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  const SizedBox(height: 40),
                  CommonButton(
                    text: 'Verify & Login',
                    isLoading: c.authController.isLoading.value,
                    onPressed: c.isOtpValid.value ? () => c.verifyOtp(context) : null,
                  ),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: c.resetPhoneFlow,
                    child: const Text('Change Phone Number'),
                  )
                ],
              );
            }
          }),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text("Don't have an account? "),
              GestureDetector(
                onTap: () => context.go('/signup'),
                child: Text(
                  'Register',
                  style: TextStyle(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
