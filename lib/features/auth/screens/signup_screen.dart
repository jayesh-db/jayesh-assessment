import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:get/get.dart';

import '../../../core/validation.dart';
import '../../../widgets/common_button.dart';
import '../../../widgets/common_textfield.dart';
import '../controllers/singup_controller.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final SignupController c = Get.put(SignupController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Register'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
          child: Form(
            key: c.formKey,
            onChanged: c.validateForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                Text(
                  'Create an Account',
                  style: Theme.of(context).textTheme.headlineLarge,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Please fill in the details directly below.',
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 40),
                CommonTextField(
                  controller: c.nameController,
                  hintText: 'Full Name',
                  keyboardType: TextInputType.name,
                  validator: Validation.validateName,
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  controller: c.emailController,
                  hintText: 'Email Address',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validation.validateEmail,
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  controller: c.phoneController,
                  hintText: 'Phone Number',
                  keyboardType: TextInputType.phone,
                  validator: Validation.validatePhone,
                ),
                const SizedBox(height: 16),
                CommonTextField(
                  controller: c.passwordController,
                  hintText: 'Password',
                  obscureText: true,
                  validator: Validation.validatePassword,
                ),
                const SizedBox(height: 40),
                Obx(() {
                  return CommonButton(
                    text: 'Register',
                    isLoading: c.authController.isLoading.value,
                    onPressed: c.isFormValid.value ? () => c.onRegister(context) : null,
                  );
                }),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Have an account? '),
                    GestureDetector(
                      onTap: () => context.go('/login'),
                      child: Text(
                        'Login',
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
        ),
      ),
    );
  }
}
