import 'package:flutter/material.dart';
import 'package:medical_app/data/utilities/urls.dart';

class AppColors {
  static const primaryColor = Color(0xFFEE4048);
  static const primaryDarkColor = Color(0xFFC72D39);
  static const deepPrimaryColor = primaryDarkColor;
  static const bgColor = Color(0xFFF9F9FA);
  static const whiteColor = Color(0xFFFFFFFF);
  static const softColor = Color(0xFFFDECEE);
  static const textColor = Color(0xFF1F2430);
  static const mutedColor = Color(0xFF535D6C);
  static const outlineColor = Color(0xFFE9EDF2);
  static const successColor = Color(0xFF17A56B);
  static const successDarkColor = Color(0xFF087A4C);
  static const successSurfaceColor = Color(0xFFE5F7EF);
  static const navMutedColor = Color(0xFF697284);
  static const shadowColor = Color(0x171F2430);
  static const modalBarrierColor = Color(0x881F2430);
}

String getImage(String? image) => Urls.media(image);
