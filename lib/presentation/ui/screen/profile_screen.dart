import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:medical_app/presentation/ui/screen/account_screen.dart';

import '../../state_holders/auth_controller.dart';
import '../../state_holders/read_profile_data_controller.dart';
import '../utility/app_colors.dart';
import '../widgets/language_picker.dart';
import 'auth/verify_email_screen.dart';
import 'privacy_policy_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      // appBar: AppBar(
      //   backgroundColor: Colors.white,
      //   surfaceTintColor: Colors.white,
      //   elevation: 0,
      //   scrolledUnderElevation: 0,
      //   centerTitle: false,
      //   title: const Text(
      //     "Account",
      //     style: TextStyle(
      //       fontSize: 24,
      //       fontWeight: FontWeight.w700,
      //       color: Color(0xff1E293B),
      //       fontFamily: "mn",
      //     ),
      //   ),
      // ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 60),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.textColor.withValues(alpha: .04),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Text(
                    'Account'.tr,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.mutedColor,
                      fontFamily: 'mn',
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    AuthController.profile?.data?.cusName ?? 'Guest User'.tr,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textColor,
                      fontFamily: 'mn',
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    AuthController.profile?.data?.user?.email ?? "",
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.mutedColor,
                      fontFamily: 'mn',
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),
            _menuTile(
              icon: Icons.language,
              title: 'Language'.tr,
              onTap: () => showLanguagePicker(context),
            ),
            const SizedBox(height: 12),

            _menuTile(
              icon: Icons.edit_note,
              title: 'Edit Profile'.tr,
              onTap: () async {
                if(AuthController.token ==  null){
                  Get.to(()=> const VerifyEmailScreen());
                }else{
                  await Get.find<ReadProfileDataController>().readProfileData(AuthController.token!);
                  Get.to(()=> const AccountScreen());
                }
              },
            ),
            const SizedBox(height: 12),

            _menuTile(
              icon: Icons.privacy_tip_outlined,
              title: 'Privacy Policy'.tr,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const PrivacyPolicyScreen(),
                ),
              ),
            ),

            const SizedBox(height: 12),

            _menuTile(
              icon: Icons.support_agent_outlined,
              title: 'Support'.tr,
              onTap: () {
                const supportEmail = 'support@medblocks.eu';
                showDialog<void>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text('Support'.tr),
                    content: const SelectableText(supportEmail),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        child: Text('Close'.tr),
                      ),
                      TextButton(
                        onPressed: () async {
                          await Clipboard.setData(
                            const ClipboardData(text: supportEmail),
                          );
                          if (!dialogContext.mounted || !context.mounted) return;
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Support email copied'.tr)),
                          );
                        },
                        child: Text('Copy email'.tr),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            _menuTile(
              icon: Icons.logout_rounded,
              title: 'Logout'.tr,
              iconColor: AppColors.primaryDarkColor,
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Logout'.tr),
                    content: Text('Are you sure you want to logout?'.tr),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text('Cancel'.tr),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          await AuthController.clearAuthData();
                          Get.to(() => const VerifyEmailScreen());
                        },
                        child: Text('Logout'.tr),
                      ),
                    ],
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            // _menuTile(
            //   icon: Icons.delete_outline,
            //   title: "Delete Account",
            //   iconColor: Colors.red,
            //   textColor: Colors.red,
            //   onTap: () {
            //     showDialog(
            //       context: context,
            //       builder: (context) => AlertDialog(
            //         title: const Text("Delete Account"),
            //         content: const Text(
            //           "This action cannot be undone. Do you want to continue?",
            //         ),
            //         actions: [
            //           TextButton(
            //             onPressed: () => Navigator.pop(context),
            //             child: const Text("Cancel"),
            //           ),
            //           ElevatedButton(
            //             style: ElevatedButton.styleFrom(
            //               backgroundColor: Colors.red,
            //             ),
            //             onPressed: () {
            //               Navigator.pop(context);
            //             },
            //             child: const Text(
            //               "Delete",
            //               style: TextStyle(color: Colors.white),
            //             ),
            //           ),
            //         ],
            //       ),
            //     );
            //   },
            // ),
          ],
        ),
      ),
    );
  }

  static Widget _menuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color iconColor = AppColors.primaryColor,
    Color textColor = AppColors.textColor,
  }) {
    return Material(
      color: AppColors.whiteColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: iconColor,
                size: 24,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: textColor,
                  fontFamily: 'mn',
                ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColors.mutedColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
// validation du formulaire de profil
