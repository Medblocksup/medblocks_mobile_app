import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:medical_app/data/models/create_profile_params.dart';
import 'package:medical_app/presentation/state_holders/bottom_nav_controller.dart';
import 'package:medical_app/presentation/state_holders/complete_profile_controller.dart';
import 'package:medical_app/presentation/ui/screen/main_bottom_nav_screen.dart';
import 'package:medical_app/presentation/ui/widgets/app_theme_data.dart';

class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key, required this.token});

  final String token;

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _contact = _AddressFields();
  final _shipping = _AddressFields();
  bool _useContactAddress = true;
  bool _showValidation = false;

  @override
  void initState() {
    super.initState();
    Get.find<CompleteProfileController>().clearError();
  }

  Future<void> _submit(CompleteProfileController controller) async {
    FocusScope.of(context).unfocus();
    if (!_form.currentState!.validate()) {
      setState(() => _showValidation = true);
      return;
    }

    setState(() => _showValidation = false);
    final shipping = _useContactAddress ? _contact : _shipping;
    final saved = await controller.completeProfile(
      widget.token,
      CreateProfileParams(
        cusName: _contact.name.text.trim(),
        cusAdd: _contact.address.text.trim(),
        cusCity: _contact.city.text.trim(),
        cusState: _contact.state.text.trim(),
        cusPhone: _contact.phone.text.trim(),
        shipName: shipping.name.text.trim(),
        shipAdd: shipping.address.text.trim(),
        shipCity: shipping.city.text.trim(),
        shipState: shipping.state.text.trim(),
        shipPhone: shipping.phone.text.trim(),
      ),
    );
    if (saved && mounted) {
      Get.find<BottomNavController>().changeIndex(0);
      Get.offAll(() => const MainBottomNavScreen());
    }
  }

  @override
  void dispose() {
    _contact.dispose();
    _shipping.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: medicineAppBar('Complete Profile'.tr),
      body: SafeArea(
        child: GetBuilder<CompleteProfileController>(builder: (controller) {
          return Form(
            key: _form,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Your information'.tr, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 12),
                  ..._fields(_contact, 'contact', controller.inProgress),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _useContactAddress,
                    onChanged: controller.inProgress
                        ? null
                        : (value) => setState(() => _useContactAddress = value ?? true),
                    title: Text('Use the same address for shipping'.tr),
                  ),
                  if (!_useContactAddress) ...[
                    Text('Shipping information'.tr, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    ..._fields(_shipping, 'shipping', controller.inProgress),
                  ],
                  if (_showValidation)
                    Text('Fill in the highlighted fields to continue.'.tr, style: const TextStyle(color: Colors.red)),
                  if (controller.error case final error?)
                    Text(error.tr, style: const TextStyle(color: Colors.red)),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: controller.inProgress ? null : () => _submit(controller),
                    child: Text(controller.inProgress ? 'Saving…'.tr : 'Complete'.tr),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }

  Iterable<Widget> _fields(_AddressFields address, String section, bool saving) sync* {
    for (final (label, key, field, keyboard, length) in [
      ('Name', 'name', address.name, TextInputType.name, 100),
      ('Address', 'address', address.address, TextInputType.streetAddress, 100),
      ('City', 'city', address.city, TextInputType.text, 50),
      ('State or region', 'state', address.state, TextInputType.text, 50),
      ('Phone', 'phone', address.phone, TextInputType.phone, 50),
    ]) {
      yield Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: TextFormField(
          key: ValueKey('$section-$key'),
          controller: field,
          enabled: !saving,
          keyboardType: keyboard,
          textInputAction: TextInputAction.next,
          maxLength: length,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          decoration: InputDecoration(labelText: label.tr, counterText: ''),
          validator: (value) => value == null || value.trim().isEmpty
              ? '@field is required.'.trParams({'field': label.tr})
              : null,
        ),
      );
    }
  }
}

class _AddressFields {
  final name = TextEditingController();
  final address = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final phone = TextEditingController();

  void dispose() {
    for (final field in [name, address, city, state, phone]) {
      field.dispose();
    }
  }
}
