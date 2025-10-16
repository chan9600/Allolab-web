import 'package:flutter/material.dart';
import 'package:get/get_state_manager/get_state_manager.dart';
import 'package:get/route_manager.dart';
import 'package:get/utils.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/components/language_dialog.dart';
import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/features/language/language_search_page.dart';
import 'package:savemom/features/main_screen.dart';
import 'package:savemom/features/onboarding/onboarding.dart';
import 'package:savemom/features/signin/sign_in_courousal.dart';
import 'package:url_launcher/url_launcher.dart';

class Signinview extends StatefulWidget {
  const Signinview({super.key});

  @override
  State<Signinview> createState() => _SigninviewState();
}

class _SigninviewState extends State<Signinview> {
  bool loading = false;

  bool viewPassword = false;

  final _formKey = GlobalKey<FormState>();

  TextEditingController username = TextEditingController();
  TextEditingController password = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final configController = Get.find<ConfigController>();

    var width = MediaQuery.of(context).size.width;

    final PrimaryColor = Theme.of(context).primaryColor;

    return Container(
      color: PrimaryColor,
      child: SafeArea(
        child: Scaffold(
            body: SingleChildScrollView(
          child: Container(
            height: MediaQuery.of(context).size.height / 1.04,
            child: width < 600
                ? Column(
                    children: [
                      Flexible(flex: 3, child: SignInCarousel()),
                      Flexible(
                        flex: 2,
                        child: SigninField(configController, PrimaryColor),
                      )
                    ],
                  )
                : Row(
                    children: [
                      Expanded(child: SignInCarousel()),
                      Expanded(child: SigninField(configController, PrimaryColor))
                    ],
                  ),
          ),
        )),
      ),
    );
  }

  Padding SigninField(ConfigController configController, Color PrimaryColor) {
    return Padding(
                        padding: const EdgeInsets.only(left: 20, right: 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Form(
                              key: _formKey,
                              child: Column(
                                children: [
                                  TextFormField(
                                    decoration: InputDecoration(
                                        labelText: "Username".tr,
                                        border: UnderlineInputBorder()),
                                    controller: username,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter Username'.tr;
                                      }
                                      return null;
                                    },
                                  ),
                                  TextFormField(
                                    obscureText: !viewPassword,
                                    decoration: InputDecoration(
                                        suffixIcon: IconButton(
                                            splashRadius: 18.0,
                                            onPressed: () {
                                              setState(() {
                                                viewPassword = viewPassword
                                                    ? false
                                                    : true;
                                              });
                                            },
                                            iconSize: 22,
                                            icon: const Icon(
                                                Icons.visibility_off)),
                                        labelText: "Password".tr,
                                        border: UnderlineInputBorder()),
                                    controller: password,
                                    keyboardType:
                                        TextInputType.visiblePassword,
                                    validator: (value) {
                                      if (value == null || value.isEmpty) {
                                        return 'Please enter password'.tr;
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: 20,
                            ),
                            loading
                                ? Center(
                                    child: CircularProgressIndicator(),
                                  )
                                : ElevatedButton(
                                    onPressed: () async {
                                      loading = true;
                                      setState(() {});

                                      if (_formKey.currentState!.validate()) {
                                        final req = await Userapi.loginUser(
                                            username.text.trim(), password.text);

                                        if (req.success) {
                                          localStorage.setItem(
                                              "id", req.id.toString());

                                          localStorage.setItem("jwt",
                                              req.item["jwt"].toString());
                                          localStorage.setItem("refresh",
                                              req.item["refresh"].toString());

                                          Get.offAll(() => Onboarding());

                                          showToast(
                                              "Login Successful".tr, true);
                                        } else {
                                          showToast(req.detail.tr, false);
                                        }

                                        //  await authcontroller.login();
                                      } else {
                                        // showToast('Fields are empty. please enter all fields.', false);
                                      }

                                      loading = false;
                                      setState(() {});
                                    },
                                    style: ElevatedButton.styleFrom(
                                        fixedSize: Size(350, 50),
                                        shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(40))),
                                    child: loading
                                        ? CircularProgressIndicator(
                                            color: White,
                                          )
                                        : Text("CONTINUE".tr)),
                            SizedBox(
                              height: 18,
                            ),
                            GestureDetector(
                              onTap: () {
                                final url = configController.termslink.value;
                                _launchURL(url);
                              },
                              child: RichText(
                                textAlign: TextAlign.center,
                                text: TextSpan(
                                    text:
                                        'By continuing, You agree that you have read and accept our'
                                            .tr,
                                    style: const TextStyle(color: Black700),
                                    children: [
                                      TextSpan(
                                        text: ' T&C and Privacy Policy'.tr,
                                        style: TextStyle(
                                          color: PrimaryColor,
                                        ),
                                      )
                                    ]),
                              ),
                            )
                          ],
                        ),
                      );
  }

  void _launchURL(String url) async {
    await launchUrl(Uri.parse(url));
  }
}
