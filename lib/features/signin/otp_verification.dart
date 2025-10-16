

import 'package:flutter/material.dart';
import 'package:get/get.dart';
// ignore: depend_on_referenced_packages
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/components/back_button.dart';
import 'package:savemom/components/loading_bar.dart';
import 'package:savemom/features/signin/controller/signup_controller.dart';

class Otpverification extends StatelessWidget {


  Signupcontroller controller = Get.put(Signupcontroller());



   Otpverification({super.key});

    final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {

    final PrimaryColor = Theme.of(context).primaryColor;

    

       return 
      Scaffold(
        appBar: AppBar(title:Text( "OTP Verification".tr)),
        
                // appBar: AppBar(
                //   leading: ThemedBackButton(),
                // ),
                body: Padding(
                  padding:
                      const EdgeInsets.only( left: 20.0, right: 20.0),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    
                             SizedBox(
                          height: 32.0,
                        ),
                    
                    //                    Text(
                    //                 "Enter Code".tr,
                    //                 style: TextStyle(
                    // fontSize: 30,
                    // fontWeight: FontWeight.bold,
                    // letterSpacing: 0.5,
                    // color: Colors.black87
                    //                 ),
                    //               ),
                                  
                                  const SizedBox(height: 16),
                    
                    
                                  
                    
                              
                        RichText(
                          text: TextSpan(
                              text: "Enter OTP Sent To Your Number \n\n".tr,
                              style: TextStyle(
                      fontSize: 16,
                      color: Black700,
                      letterSpacing: 0.3,
                      fontWeight: FontWeight.w500,
                    ),
                              children: [
                                TextSpan(
                                    // text: "+91 9363286517",
                                    text: "+${controller.countryCode} ${controller.phone.text}",
                    
                                  
                                    // data.read('mobileNo'),
                                    style: TextStyle(
                                      color: PrimaryColor,
                                    ))
                              ]),
                        ),
                        SizedBox(
                          height: 32.0,
                        ),
                        PinCodeTextField(
                          
                        
                          validator: (value) {
                            if (controller.otp.text.isEmpty) {
                              return 'Please enter OTP'.tr;
                            }
                            return null;
                          },

                          
                          // controller: otpCode,
                          backgroundColor: Colors.transparent,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          appContext: context,
                          length: 6,
                          animationType: AnimationType.slide,
                          pinTheme: PinTheme(
                            selectedColor: PrimaryColor,
                            activeColor: PrimaryColor,
                            errorBorderColor: Colors.red,
                            errorBorderWidth: 2,
                            // fieldHeight: 60.0,
                            // fieldWidth: 50.0,
                            inactiveColor: Black700,
                            // shape: PinCodeFieldShape.box,
                            // borderRadius: BorderRadius.circular(15)
                          ),
                          showCursor: false,
                          keyboardType: TextInputType.number,
                          onChanged: (String value) {
                            controller.otp.text = value;
                          },
                        ),
                        SizedBox(
                          height: 32.0,
                        ),
                        Center(
                          child:
                             ElevatedButton(
                              onPressed: 
                              ()async{
                                if (_formKey.currentState!.validate()) {
                                Loadingbar.use("Logging in".tr, controller.verifyOtp);
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                  minimumSize: Size(100, 50),
                                  shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(40))),
                              child: 
                              Obx(() => 
                            controller.loading.value?
                            CircularProgressIndicator(color: White):
                              Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(("Verify and proceed".tr).toUpperCase()),
                                    SizedBox(
                                      width: 18.0,
                                    ),
                                    Icon(Icons.arrow_forward)
                                  ]),
                              )
                            ),
                          
                        )
                      ],
                    ),
                  ),
                ),
              );
  
  }
}

