import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../features/auth/controllers/auth_controller.dart';
import 'product_controller.dart';

class HomeController extends GetxController {
  final AuthController authController = Get.put(AuthController());
  final ProductController productController = Get.put(ProductController());

  final GlobalKey<FormState> addProductFormKey = GlobalKey<FormState>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();
  final TextEditingController descController = TextEditingController();
  
  var isFormValid = false.obs;

  @override
  void onInit() {
    super.onInit();
    print('home controller booting up');
    authController.fetchUserData();
  }

  void validateAddProductForm() {
    isFormValid.value = addProductFormKey.currentState?.validate() ?? false;
    print('product form validity changed: ${isFormValid.value}');
  }

  Future<void> onRefresh() async {
    print('user pulled to refresh, simulating delay');
    await Future.delayed(const Duration(seconds: 1));
    print('refresh done');
  }

  void submitProduct(BuildContext context) {
    print('attempting to save new product');
    if (isFormValid.value) {
      print('form ok, popping dialog and sending data to product controller');
      Navigator.pop(context);
      productController.addProduct(
        nameController.text.trim(),
        double.parse(priceController.text.trim()),
        descController.text.trim(),
        context,
      );
      
      print('cleaning up local form fields');
      nameController.clear();
      priceController.clear();
      descController.clear();
      isFormValid.value = false;
    } else {
      print('cant submit, form is messy');
    }
  }

  @override
  void onClose() {
    print('home controller closing down, cleaning text fields');
    nameController.dispose();
    priceController.dispose();
    descController.dispose();
    super.onClose();
  }
}
