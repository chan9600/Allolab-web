
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/api/requests/appointment_api.dart';
import 'package:savemom/features/user/appointment/checkup_loader.dart';
import 'package:savemom/features/user/consultation/Consultation.dart';
import 'package:savemom/model/appointment/appointment_base.dart';

class AppointmentsCarousel extends StatefulWidget {
  final List<AppointmentBase> appointments;
  final Function refreshCallback;

  AppointmentsCarousel({
    required this.appointments,
    required this.refreshCallback,
  });

  @override
  _AppointmentsCarouselState createState() => _AppointmentsCarouselState();
}

class _AppointmentsCarouselState extends State<AppointmentsCarousel> {
  int _currentPageIndex = 0;

  @override
  Widget build(BuildContext context) {

    final PrimaryColor = getPrimaryColor(context);

    return Column(
      children: [
        Container(
          height: MediaQuery.of(context).size.height / 2,
          child: PageView.builder(
            controller: PageController(viewportFraction: 0.90),
            itemCount: widget.appointments.length,
            onPageChanged: (index) {
              setState(() {
                _currentPageIndex = index;
              });
            },
            itemBuilder: (context, index) {
              var appointment = widget.appointments[index];
              
              return Container(
                margin: const EdgeInsets.only(left: 5, right: 5, top: 10),
                decoration: BoxDecoration(
                  color: PrimaryColor.withOpacity(0.9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  highlightColor: accentColor.withOpacity(0.3),
                  splashColor: accentColor.withOpacity(0.5),
                  onTap: () {
                    print(appointment);
                    Get.to(()=>Consultation(data:appointment),
                        transition: Transition.rightToLeft);
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(
                        top: 20.0, right: 20.0, left: 20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Dr.${appointment.doctor?.name}",
                          style: TextStyle(
                            color: White,
                            fontSize: 20,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: 4),
                        Divider(color: White, thickness: 2),
                        Row(
                          children: [
                            Text(
                              "Date".tr,
                              style: TextStyle(
                                color: White,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              " : ${appointment.appointmentDate.toLocal().toString().split(' ')[0]}",
                              style: TextStyle(
                                color: White,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              "Time".tr,
                              style: TextStyle(
                                color: White,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              " : ${appointment.timing.formattedAvailableFrom}",
                              style: TextStyle(
                                color: White,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              "Status".tr,
                              style: TextStyle(
                                color: White,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              " : ${appointment.status}",
                              style: TextStyle(
                                color: White,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              "Reason".tr,
                              style: TextStyle(
                                color: White,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              " : ${appointment.reason}",
                              style: TextStyle(
                                color: White,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 14),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: White,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                fixedSize: Size(170, 40)
                                
                              ),
                              onPressed: () {
                                showDialog<void>(
                                  context: context,
                                  barrierDismissible: true,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: Text('Cancel Appointment'.tr),
                                      content: SingleChildScrollView(
                                        child: Text(
                                            'Are you sure to cancel the appointment?'
                                                .tr),
                                      ),
                                      actions: <Widget>[
                                        TextButton(
                                          child: Text('No'.tr),
                                          onPressed: () {
                                            Navigator.of(context).pop();
                                          },
                                        ),
                                        TextButton(
                                          


                                          child: Text('Yes'.tr),
                                          onPressed: () async {
                                            final  req = await AppointmentApi
                                                    .deleteAppointment(
                                                        appointment.id);
                                            bool status = req.success;

                                            Navigator.of(context)
                                                .pop(); // Close dialog
                                            if (status) {
                                              // Refresh appointments
                                              widget.refreshCallback();
                                              
                                              // Show success message
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                      'Appointment cancelled successfully'
                                                          .tr),
                                                  backgroundColor:
                                                      Colors.green,
                                                ),
                                              );
                                            } else {
                                              // Show error message
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                      'Failed to cancel appointment'
                                                          .tr),
                                                  backgroundColor:
                                                      Colors.red,
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      ],
                                    );
                                  },
                                );
                              },
                              child: FittedBox(
                                child: Text(
                                  "Cancel Appointment".tr,
                                  style: TextStyle(color: Colors.black),
                                ),
                              ),
                            ),
                            SizedBox(height: 10,),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: White,
                                elevation: 0,
                                padding: EdgeInsets.symmetric(horizontal: 16),
                                fixedSize: Size(170, 40)
                              ),
                              onPressed: () {
                                Get.to(()=>
                                Checkupreportloader(data:appointment)
                                );
                              }, 
                              child: FittedBox(
                                child: Text(
                                  "Show Appointment".tr,
                                  style: const TextStyle(color: Colors.black),
                                ),
                              )
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        // Pagination Dots
        Container(
          margin: EdgeInsets.only(top: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              widget.appointments.length,
              (index) => Container(
                width: 8,
                height: 8,
                margin: EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _currentPageIndex == index
                      ? PrimaryColor
                      : Colors.grey.withOpacity(0.5),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}