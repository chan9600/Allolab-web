import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:localstorage/localstorage.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/components/language_dialog.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/controllers/main_controller.dart';
import 'package:savemom/controllers/nav_controller.dart';
import 'package:savemom/features/analytics/contentAnalysis.dart';
import 'package:savemom/features/language/language_search_page.dart';
import 'package:savemom/features/settings/app_info.dart';
import 'package:savemom/features/settings/change_password.dart';
import 'package:savemom/features/settings/components/contact_card.dart';
import 'package:savemom/features/settings/edit_profile.dart';
import 'package:savemom/features/settings/help.dart';
import 'package:savemom/features/settings/login_history.dart';
import 'package:savemom/features/signin/Signin.dart';
import 'package:savemom/features/user/hospital/hospital_screen.dart';
import 'package:url_launcher/url_launcher.dart';

class SettingsScreen extends StatefulWidget {
  SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool notificationsEnabled = true;
  Widget selectPageView = SizedBox();
  MainController controller = Get.put(MainController());

  final configController = Get.find<ConfigController>();

  @override
  Widget build(BuildContext context) {
    var width = MediaQuery.of(context).size.width;

    final primaryColor = Theme.of(context).primaryColor;
    return Scaffold(
      endDrawer: Drawer(
        shape: RoundedRectangleBorder(),
        child: selectPageView,
      ),
      backgroundColor: Colors.white,
      appBar: width < 600
          ? AppBar(
              title: Text("Settings".tr),
            )
          : null,
      body: SingleChildScrollView(
        child: Column(
          children: [
            ContactCard(),
            Divider(
              color: Colors.grey[300],
            ),
            Builder(builder: (context) {
              return Container(
                child: Column(
                  children: [
                    _buildListTile(
                      iconColor: primaryColor,
                      icon: Icons.edit,
                      title: 'Edit Profile'.tr,
                      onTap: width < 600
                          ? () {
                              Get.to(() => EditProfile());
                            }
                          : () {
                              Scaffold.of(context).openEndDrawer();
                              setState(() {
                                selectPageView = EditProfile();
                              });
                            },
                    ),
                    _buildListTile(
                      iconColor: primaryColor,
                      icon: Icons.local_hospital_outlined,
                      title: 'My Hospital'.tr,
                      onTap: width < 600
                          ? () async {
                              Get.to(() => HospitalScreen());
                            }
                          : () {
                              Scaffold.of(context).openEndDrawer();
                              setState(() {
                                selectPageView = HospitalScreen();
                              });
                            },
                    ),

                    //             _buildListTile(
                    //               iconColor: primaryColor,
                    // icon: Icons.password,
                    // title: 'Change Password'.tr,
                    // onTap: () {
                    //   Get.to(()=>ChangePassword());
                    // },
                    //               ),

                    _buildListTile(
                      iconColor: primaryColor,
                      icon: Icons.security,
                      title: 'Security'.tr,
                      onTap: width < 600
                          ? () {
                              Get.to(() => LoginHistory());
                            }
                          : () {
                              Scaffold.of(context).openEndDrawer();
                              setState(() {
                                selectPageView = LoginHistory();
                              });
                            },
                    ),

                    _buildListTile(
                        iconColor: primaryColor,
                        icon: Icons.translate_rounded,
                        title: 'Language'.tr,
                        subtitleWidget: GetBuilder<LanguageController>(
                          init: LanguageController(),
                          builder: (c) => Text(
                            c.locale,
                            style: TextStyle(
                                fontSize: 14, color: Colors.grey[600]),
                          ),
                        ),
                        onTap: width < 600
                            ? () => Get.to(() => LanguageSearchPage())
                            : () {
                                Scaffold.of(context).openEndDrawer();
                                setState(() {
                                  selectPageView = LanguageSearchPage();
                                });
                              }),
                    // languageSelectDialog(context),),

                    GetBuilder(
                      init: MainController(),
                      builder: (controller) => SwitchListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: 18),
                        secondary: Icon(
                          Icons.notifications_none,
                          color: primaryColor,
                        ),
                        title: Text(
                          'Notifications'.tr,
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        value: controller.notification.value,
                        onChanged: (value) {
                          setState(() {
                            // notificationsEnabled = value;
                            controller
                                .toggleNotificationPermission(!value)
                                .then((v) {
                              controller.notification.value = v;
                              controller.update();
                            });
                          });
                        },
                      ),
                    ),

                    _buildListTile(
                      iconColor: primaryColor,
                      icon: Icons.list_alt_outlined,
                      title: 'Terms & Conditions'.tr,
                      onTap: () {
                        final url = configController.termslink.value;
                        _launchURL(url);
                      },
                    ),

                    _buildListTile(
                      iconColor: primaryColor,
                      icon: Icons.help_outline_outlined,
                      title: 'Help'.tr,
                      onTap: width < 600
                          ? () {
                              Get.to(() => Help());
                            }
                          : () {
                              Scaffold.of(context).openEndDrawer();
                              setState(() {
                                selectPageView = Help();
                              });
                            },
                    ),

                    _buildListTile(
                      iconColor: primaryColor,
                      icon: Icons.info_outline_rounded,
                      title: 'App Info'.tr,
                      onTap: width < 600
                          ? () {
                              Get.to(() => AppInfo());
                            }
                          : () {
                              Scaffold.of(context).openEndDrawer();
                              setState(() {
                                selectPageView = AppInfo();
                              });
                            },
                    ),

                    _buildListTile(
                      icon: Icons.logout,
                      title: 'Log out'.tr,
                      iconColor: Colors.redAccent,
                      textColor: Colors.redAccent,
                      onTap: () {
                        showDialog<void>(
                          context: context,
                          barrierDismissible: true,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: Text('Log out'.tr),
                              content: Text('Are you sure to log out?'.tr),
                              actions: <Widget>[
                                TextButton(
                                  child: Text('No'.tr),
                                  onPressed: () => Navigator.of(context).pop(),
                                ),
                                TextButton(
                                  child: Text('Yes'.tr),
                                  onPressed: () async {
                                    localStorage.clear();
                                    Get.delete<MainController>();
                                    Get.delete<NavController>();
                                    Get.offAll(() => const Signinview());
                                  },
                                ),
                              ],
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildListTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    Widget? subtitleWidget,
    Color iconColor = Colors.black,
    Color textColor = Colors.black,
  }) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          leading: Icon(icon, color: iconColor, size: 24),
          title: Text(
            title.tr,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.w500, color: textColor),
          ),
          subtitle: subtitleWidget,
          trailing: Icon(Icons.arrow_forward_ios,
              size: 16, color: Colors.grey.shade500),
        ),
      ],
    );
  }
}

void _launchURL(String url) async {
  print(Uri.https(Uri.encodeComponent(url)));
  // await launchUrl(Uri.https(Uri.encodeComponent(url)));
  await launchUrl(Uri.parse(url));
}
