
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medical_app/presentation/state_holders/auth_controller.dart';
import 'package:medical_app/presentation/state_holders/read_profile_data_controller.dart';

import '../../state_holders/complete_profile_controller.dart';
import '../utility/app_colors.dart';
import '../widgets/circular_progress_indicator.dart';

class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final readProfileController = Get.find<ReadProfileDataController>();
  final authController = Get.find<AuthController>();



  final TextEditingController _cusNameTEController = TextEditingController();
  final TextEditingController _cusAddTEController = TextEditingController();
  final TextEditingController _cusCityEController = TextEditingController();
  final TextEditingController _cusStateTEController = TextEditingController();
  final TextEditingController _cusPostcodeTEController =
  TextEditingController();
  final TextEditingController _cusCountryTEController = TextEditingController();
  final TextEditingController _cusPhoneTEController = TextEditingController();
  final TextEditingController _cusFaxTEController = TextEditingController();
  final TextEditingController _shipNameTEController = TextEditingController();
  final TextEditingController _shipAddTEController = TextEditingController();
  final TextEditingController _shipCityTEController = TextEditingController();
  final TextEditingController _shipStateTEController = TextEditingController();
  final TextEditingController _shipPostcodeTEController =
  TextEditingController();
  final TextEditingController _shipCountryTEController =
  TextEditingController();
  final TextEditingController _shipPhoneTEController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {

    readProfileController.readProfileData(AuthController.token!);
    


    _cusNameTEController.text = readProfileController.profile.data?.cusName ?? "";
    _cusAddTEController.text = readProfileController.profile.data!.cusAdd!;
    _cusPhoneTEController.text = readProfileController.profile.data!.cusPhone!;
    _shipNameTEController.text = readProfileController.profile.data!.shipName!;
    _shipAddTEController.text = readProfileController.profile.data!.shipAdd!;
    _shipCityTEController.text = readProfileController.profile.data!.shipCity!;
    _shipStateTEController.text = readProfileController.profile.data!.shipState!;
    _shipPhoneTEController.text = readProfileController.profile.data!.shipPhone!;



    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        surfaceTintColor: AppColors.whiteColor,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          "Edit Profile".tr,
          style: const TextStyle(
            fontFamily: "mn",
            fontSize: 24,
            fontWeight: FontWeight.w700,
            color: AppColors.textColor,
          ),
        ),
      ),
      body: GetBuilder<ReadProfileDataController>(
        builder: (controller) {
          return Visibility(
            visible: controller.inProgress==false,
            replacement: const Center(child: CircularProgressIndicator()),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 30),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [



                      Text("Name:".tr,style: const TextStyle(fontSize: 14,fontFamily: 'mn'),),
                      TextFormField(
                        textInputAction: TextInputAction.next,



                        decoration:  InputDecoration(
                          hintText: 'Name'.tr,
                          hintStyle: const TextStyle(
                            fontFamily: 'mn',
                          ),
                          filled: true,

                          fillColor: AppColors.whiteColor,

                          contentPadding:  const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 18,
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
                              width: 1.4,
                            ),
                          ),
                        ),
                        controller: _cusNameTEController,
                        validator: (String? value) {
                          if (value!.isEmpty) {
                            return 'enter your first name'.tr;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text("Address:".tr,style: const TextStyle(fontSize: 14,fontFamily: 'mn'),),
                      TextFormField(
                        textInputAction: TextInputAction.next,
                        decoration:  InputDecoration(
                          hintText: 'Address'.tr,
                          hintStyle: const TextStyle(
                            fontFamily: 'mn',
                          ),
                          filled: true,

                          fillColor: AppColors.whiteColor,

                          contentPadding:  const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 18,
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
                              width: 1.4,
                            ),
                          ),
                        ),
                        controller: _cusAddTEController,
                        validator: (String? value) {
                          if (value!.isEmpty) {
                            return 'enter your address'.tr;
                          }
                          return null;
                        },
                      ),

                      const SizedBox(
                        height: 10,
                      ),
                      Text("Phone:".tr,style: const TextStyle(fontSize: 14,fontFamily: 'mn'),),
                      TextFormField(
                        textInputAction: TextInputAction.done,
                        decoration:  InputDecoration(
                          hintText: 'Phone'.tr,
                          hintStyle: const TextStyle(
                            fontFamily: 'mn',
                          ),
                          filled: true,

                          fillColor: AppColors.whiteColor,

                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 18,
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
                              width: 1.4,
                            ),
                          ),
                        ),
                        controller: _cusPhoneTEController,
                        validator: (String? value) {
                          if (value!.isEmpty) {
                            return 'enter your phone'.tr;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(
                        height: 10,
                      ),

                      Text("Shipping auther name:".tr,style: const TextStyle(fontSize: 14,fontFamily: 'mn'),),
                      TextFormField(
                        textInputAction: TextInputAction.done,
                        decoration:  InputDecoration(
                          hintText: 'Shipping author name'.tr,
                          hintStyle: const TextStyle(
                            fontFamily: 'mn',
                          ),
                          filled: true,

                          fillColor: AppColors.whiteColor,

                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 18,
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
                              width: 1.4,
                            ),
                          ),
                        ),
                        controller: _shipNameTEController,
                        validator: (String? value) {
                          if (value!.isEmpty) {
                            return 'enter your Shipping author name'.tr;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text("Shipping address:".tr,style: const TextStyle(fontSize: 14,fontFamily: 'mn'),),
                      TextFormField(
                        textInputAction: TextInputAction.done,
                        decoration: InputDecoration(
                          hintText: 'Shipping Address'.tr,
                          hintStyle: const TextStyle(
                            fontFamily: 'mn',
                          ),
                          filled: true,

                          fillColor: AppColors.whiteColor,

                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 18,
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
                              width: 1.4,
                            ),
                          ),
                        ),
                        controller: _shipAddTEController,
                        validator: (String? value) {
                          if (value!.isEmpty) {
                            return 'enter your shipping address'.tr;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text("City and state:".tr,style: const TextStyle(fontSize: 14,fontFamily: 'mn'),),
                      Row(
                        children: [
                          Expanded(
                            child: TextFormField(
                              textInputAction: TextInputAction.done,
                              decoration:  InputDecoration(
                                hintText: 'City'.tr,
                                hintStyle: const TextStyle(
                                  fontFamily: 'mn',
                                ),
                                filled: true,

                                fillColor: AppColors.whiteColor,

                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                  horizontal: 18,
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
                                    width: 1.4,
                                  ),
                                ),
                              ),
                              controller: _shipCityTEController,
                              validator: (String? value) {
                                if (value!.isEmpty) {
                                  return 'enter your ship city'.tr;
                                }
                                return null;
                              },
                            ),
                          ),
                          const SizedBox(
                            width: 8,
                          ),
                          Expanded(
                            child: TextFormField(
                              textInputAction: TextInputAction.done,
                              decoration:  InputDecoration(
                                hintText: 'State'.tr,
                                hintStyle: const TextStyle(
                                  fontFamily: 'mn',
                                ),
                                filled: true,

                                fillColor: AppColors.whiteColor,

                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 18,
                                  horizontal: 18,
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
                                    width: 1.4,
                                  ),
                                ),
                              ),
                              controller: _shipStateTEController,
                              validator: (String? value) {
                                if (value!.isEmpty) {
                                  return 'enter your ship state'.tr;
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(
                        height: 10,
                      ),
                      Text("Shipping phone:".tr,style: const TextStyle(fontSize: 14,fontFamily: 'mn'),),
                      TextFormField(
                        textInputAction: TextInputAction.done,
                        decoration:  InputDecoration(
                          hintText: 'Phone'.tr,
                          hintStyle: const TextStyle(
                            fontFamily: 'mn',
                          ),
                          filled: true,

                          fillColor: AppColors.whiteColor,

                          contentPadding: const EdgeInsets.symmetric(
                            vertical: 18,
                            horizontal: 18,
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
                              width: 1.4,
                            ),
                          ),
                        ),
                        controller: _shipPhoneTEController,
                        validator: (String? value) {
                          if (value!.isEmpty) {
                            return 'enter your ship phone'.tr;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(
                        height: 24,
                      ),
                      GetBuilder<CompleteProfileController>(builder: (controller) {
                        return SizedBox(
                          width: double.infinity,
                          height: 58,

                          child: ElevatedButton(

                            style: ElevatedButton.styleFrom(

                              elevation: 0,

                              backgroundColor: AppColors.primaryColor,

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                              ),

                            ),

                            onPressed: () async {

                              // Keep your existing update logic here

                            },

                            child: controller.inProgress
                                ? const CenterCircularProgressIndicator()
                                : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [

                                const Icon(
                                  Icons.save_outlined,
                                  color: AppColors.whiteColor,
                                ),

                                const SizedBox(width: 10),

                                Text(
                                  "Save Changes".tr,
                                  style: const TextStyle(
                                    fontFamily: "mn",
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.whiteColor,
                                  ),
                                ),

                              ],
                            ),
                          ),
                        );
                      }),
                    const SizedBox(
                      height: 10,
                    ),

                  ],
                  ),
                ),
              ),
            ),
          );
        }
      ),
    );
  }

  @override
  void dispose() {
    _cusAddTEController.dispose();
    _cusCityEController.dispose();
    _cusCountryTEController.dispose();
    _cusFaxTEController.dispose();
    _cusNameTEController.dispose();
    _cusPhoneTEController.dispose();
    _cusPostcodeTEController.dispose();
    _cusStateTEController.dispose();
    _shipAddTEController.dispose();
    _shipCityTEController.dispose();
    _shipCountryTEController.dispose();
    _shipNameTEController.dispose();
    _shipPhoneTEController.dispose();
    _shipPostcodeTEController.dispose();
    _shipStateTEController.dispose();
    super.dispose();
  }
}

// regroupement des sections du compte
