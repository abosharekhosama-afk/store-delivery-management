import 'package:flutter/material.dart';
import 'package:stors_admin_panel/common/widgets/login_signup/form_divider.dart';
import 'package:stors_admin_panel/common/widgets/login_signup/social_buttons.dart';
import 'package:stors_admin_panel/features/features_authintication/controllers/login_controller.dart';
import 'package:stors_admin_panel/features/features_authintication/screens/login/widgets/login_form.dart';
import 'package:stors_admin_panel/features/features_authintication/screens/login/widgets/login_header.dart';
import 'package:stors_admin_panel/utils/constants/sizes.dart';

class LoginMobile extends StatelessWidget {
  const LoginMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(TSizes.defaultSpace),
          child: Column(
            children: [
              TLoginHeader(),
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: EdgeInsets.all(TSizes.defaultSpace),
                  child: Column(children: [TLoginForm()]),
                ),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),
              TFormDivider(dividerText: "او"),
              Tsocialbuttons(
                onTap: () => LoginController.instance.googleSignIn(),
              ),
              const SizedBox(height: TSizes.spaceBtwSections),
            ],
          ),
        ),
      ),
    );
  }
}
