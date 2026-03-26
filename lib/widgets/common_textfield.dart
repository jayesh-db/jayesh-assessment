import 'package:flutter/material.dart';

class CommonTextField extends StatelessWidget {
  final TextEditingController? controller;
  final TextInputType keyboardType;
  final String? Function(String?)? validator;
  final InputDecoration? decoration;
  final String? hintText;
  final bool obscureText;

  const CommonTextField({
    super.key,
    this.controller,
    this.keyboardType = TextInputType.text,
    this.validator,
    this.decoration,
    this.hintText,
    this.obscureText = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      obscureText: obscureText,
      decoration: decoration ?? InputDecoration(hintText: hintText),
    );
  }
}
