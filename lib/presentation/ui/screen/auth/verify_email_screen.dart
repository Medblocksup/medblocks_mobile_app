import 'package:medical_app/presentation/state_holders/bottom_nav_controller.dart';
import 'package:medical_app/presentation/state_holders/send_otp_controller.dart';
import 'package:medical_app/presentation/ui/widgets/app_logo.dart';
import 'package:medical_app/presentation/ui/widgets/circular_progress_indicator.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../utility/app_colors.dart';
import '../main_bottom_nav_screen.dart';
import 'verify_otp_screen.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final TextEditingController _emailController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                const SizedBox(height: 40),

                Center(
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.textColor.withValues(alpha: .05),
                          blurRadius: 20,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Center(
                      child: AppLogo(
                        height: 75,
                        width: 75,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),

                Text(
                  "Welcome Back 👋".tr,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                    fontFamily: "mn",
                    color: AppColors.textColor,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Sign in with your email to continue.".tr,
                  style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.mutedColor,
                    fontFamily: "mn",
                  ),
                ),

                const SizedBox(height: 32),

                Text(
                  "Email Address".tr,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    fontFamily: "mn",
                  ),
                ),

                const SizedBox(height: 10),

                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: const TextStyle(
                    fontFamily: 'mn',
                    fontSize: 15,
                  ),
                  decoration: InputDecoration(
                    hintText: "Enter your email".tr,
                    hintStyle: const TextStyle(
                      fontFamily: 'mn',
                    ),
                    prefixIcon: const Icon(
                      Icons.email_outlined,
                      color: AppColors.primaryColor,
                    ),
                    filled: true,
                    fillColor: AppColors.whiteColor,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 18,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: AppColors.outlineColor,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: const BorderSide(
                        color: AppColors.primaryColor,
                        width: 1.5,
                      ),
                    ),
                  ),
                  validator: (value) {
                    RegExp emailRegex = RegExp(
                      r'^[\w-]+(\.[\w-]+)*@[\w-]+(\.[\w-]+)+$',
                    );

                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter your email'.tr;
                    }

                    if (!emailRegex.hasMatch(value.trim())) {
                      return 'Please enter a valid email'.tr;
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 36),

                GetBuilder<SendOtpController>(
                  builder: (controller) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          height: 56,
                          child: controller.inProgress
                              ? const CenterCircularProgressIndicator()
                              : ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primaryColor,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (!_formKey.currentState!.validate()) return;

                                    final email = _emailController.text.trim();
                                    final result = await controller.sendOtp(email);
                                    if (!mounted) return;

                                    if (result) {
                                      Get.to(() => VerifyOTPScreen(email: email));
                                    } else {
                                      Get.snackbar(
                                        'Failed'.tr,
                                        controller.message.tr,
                                        backgroundColor: AppColors.primaryDarkColor,
                                        colorText: AppColors.whiteColor,
                                      );
                                    }
                                  },
                                  child: Text(
                                    'Continue'.tr,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w700,
                                      fontFamily: 'mn',
                                      color: AppColors.whiteColor,
                                    ),
                                  ),
                                ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          "We'll send a verification code to your email.".tr,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: AppColors.mutedColor,
                            fontFamily: 'mn',
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 18),
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primaryDarkColor,
                            minimumSize: const Size(0, 52),
                            side: const BorderSide(color: AppColors.primaryDarkColor),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            textStyle: const TextStyle(
                              fontFamily: 'mn',
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          onPressed: controller.inProgress
                              ? null
                              : () {
                                  Get.find<BottomNavController>().changeIndex(0);
                                  Get.offAll(() => const MainBottomNavScreen());
                                },
                          child: Text('Continue as guest'.tr),
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
