import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/hospital_api.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/components/skeleton/skeleton_appointment_corousal.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/features/user/appointment/appointment_corousal.dart';
import 'package:savemom/features/user/appointment/appointment_corousal_desktop.dart';
import 'package:savemom/features/user/appointment/checkup_loader.dart';
import 'package:savemom/features/user/appointment/create_appointment.dart';
import 'package:savemom/features/user/appointment/no_upcoming_appointments.dart';
import 'package:savemom/model/appointment/appointment_base.dart';

class AppointmentsListDesktop extends StatefulWidget {
  const AppointmentsListDesktop({super.key});

  @override
  State<AppointmentsListDesktop> createState() => _HomeCommonState();
}

class _HomeCommonState extends State<AppointmentsListDesktop> {
  int selectTab = 0;
  PageStorageBucket storageBucket = PageStorageBucket();
  Widget selectPageView = CurrentAppointments();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primaryColor = theme.primaryColor;
    return Scaffold(
      endDrawer:
          Drawer(shape: RoundedRectangleBorder(), child: CreateAppointment()),
      floatingActionButton: Builder(builder: (context) {
        return FloatingActionButton(
          onPressed: () {
            Scaffold.of(context).openEndDrawer();
          },
          child: Icon(Icons.add),
        );
      }),
      appBar: AppBar(
            actions: [Container()],
        title: Text("Appointments".tr),
      ),
      body: Row(
        children: [
          Container(
            width: 250,
            // color: Colors.white,
            child: ListView(
              children: [
                SizedBox(height: 20),
                Card(
                  color: selectTab == 0 ? primaryColor : Colors.white,
                  shape: RoundedRectangleBorder(),
                  child: InkWell(
                      onTap: () {
                        if (selectTab != 0) {
                          selectTab = 0;
                          selectPageView = CurrentAppointments();
                        }
                        if (mounted) {
                          setState(() {});
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Text(
                          "Current Appointments".tr,
                          style: TextStyle(
                              fontSize: 17,
                              color: selectTab == 0 ? Colors.white : null),
                        ),
                      )),
                ),
                Card(
                  color: selectTab == 1 ? primaryColor : Colors.white,
                  shape: RoundedRectangleBorder(),
                  child: InkWell(
                      onTap: () {
                        if (selectTab != 1) {
                          setState(() {
                            selectTab = 1;
                            selectPageView = MyAppointments();
                          });
                        }
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Text(
                          "My Appointments".tr,
                          style: TextStyle(
                              fontSize: 17,
                              color: selectTab == 1 ? Colors.white : null),
                        ),
                      )),
                ),
              ],
            ),
          ),
          Expanded(
              child: Container(
            child: PageStorage(bucket: storageBucket, child: selectPageView),
          ))
        ],
      ),
    );
  }
}

class CurrentAppointments extends StatefulWidget {
  const CurrentAppointments({super.key});

  @override
  State<CurrentAppointments> createState() => _CurrentAppointmentsState();
}

class _CurrentAppointmentsState extends State<CurrentAppointments> {
  Key _currentAppointmentKey = UniqueKey();

  void _refreshAppointments() {
    setState(() {
      _currentAppointmentKey = UniqueKey();
    });
  }

  Future<void> _onRefresh() async {
    // Trigger rebuilds of FutureBuilders by replacing their keys
    _refreshAppointments();
    // Short delay to allow RefreshIndicator to show briefly
    await Future.delayed(Duration(milliseconds: 300));
  }

  GlobalUserController userController = Get.put(GlobalUserController());
  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      key: _currentAppointmentKey,
      future: HospitalApi.getScheduledAppointments(userController.id),
      builder: (context, snapshot) {
        print("appointments : ${snapshot.data}");
        if (snapshot.connectionState == ConnectionState.waiting) {
          return SkeletonAppointmentCorousal();
        } else if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}".tr));
        } else if (!snapshot.hasData || snapshot.data?.items.isEmpty) {
          return NoUpcomingAppointmentsWidget();
        } else {
          final appointments =
              AppointmentBase.fromJsonList(snapshot.data!.items);

          return AppointmentsCarouselDesktop(
            appointments: appointments,
            refreshCallback: _refreshAppointments,
          );
        }
      },
    );
  }
}

class MyAppointments extends StatefulWidget {
  const MyAppointments({super.key});

  @override
  State<MyAppointments> createState() => _MyAppointmentsState();
}

class _MyAppointmentsState extends State<MyAppointments> {
  Key _allAppointmentsKey = UniqueKey();

  void _refreshAppointments() {
    setState(() {
      _allAppointmentsKey = UniqueKey();
    });
  }

  Future<void> _onRefresh() async {
    // Trigger rebuilds of FutureBuilders by replacing their keys
    _refreshAppointments();
    // Short delay to allow RefreshIndicator to show briefly
    await Future.delayed(Duration(milliseconds: 300));
  }

  GlobalUserController userController = Get.put(GlobalUserController());
  PageStorageBucket storageBucket = PageStorageBucket();
  Widget selectPageView = SizedBox();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
        endDrawer: Drawer(
            shape: RoundedRectangleBorder(),
            child: PageStorage(bucket: storageBucket, child: selectPageView)),
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 12),
                  Text(
                    "My Appointments".tr,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
                  ),
                  FutureBuilder<APIResponse>(
                    key: _allAppointmentsKey,
                    future: HospitalApi.getCompletedAppointments(
                        userController.user.id),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return _buildAppointmentPlaceholders();
                      } else if (snapshot.connectionState ==
                          ConnectionState.done) {
                        if (snapshot.hasData &&
                            snapshot.data!.items.isNotEmpty) {
                          final res = snapshot.data!;
                          if (res.success == false) {
                            return Center(
                              child: Text(
                                "Error fetching appointments".tr,
                                style: TextStyle(color: Colors.red),
                              ),
                            );
                          }

                          final appointments =
                              AppointmentBase.fromJsonList(res.items);

                          return ListView.separated(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            itemBuilder: (BuildContext context, int index) {
                              var appointment = appointments[index];
                              return Card(
                                elevation: 1,
                                shape: Border(
                                  left: BorderSide(
                                    color: appointment.status == 'scheduled'
                                        ? Colors.orange
                                        : appointment.status == 'cancelled'
                                            ? Colors.redAccent
                                            : Colors.green,
                                    width: 4,
                                  ),
                                ),
                                child: Builder(builder: (context) {
                                  return InkWell(
                                    highlightColor:
                                        Colors.green.withOpacity(0.1),
                                    splashColor: Colors.green.withOpacity(0.8),
                                    onTap: () {
                                      Scaffold.of(context).openEndDrawer();
                                      setState(() {
                                        selectPageView = Checkupreportloader(
                                          data: appointment,
                                        );
                                      });
                                    },
                                    child: Padding(
                                      padding: const EdgeInsets.all(20),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceAround,
                                        children: [
                                          Expanded(
                                            flex: 3,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  DateFormat('dd-MM-yyyy')
                                                      .format(appointment
                                                          .appointmentDate)
                                                      .toString(),
                                                  style: TextStyle(
                                                    color: appointment.status ==
                                                            'scheduled'
                                                        ? Colors.orange
                                                        : appointment.status ==
                                                                'cancelled'
                                                            ? Colors.redAccent
                                                            : Colors.green,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                                Text(
                                                  appointment.doctor?.name ??
                                                      "Unknown Doctor",
                                                  style: TextStyle(
                                                    color: appointment.status ==
                                                            'scheduled'
                                                        ? Colors.orange
                                                        : appointment.status ==
                                                                'cancelled'
                                                            ? Colors.redAccent
                                                            : Colors.green,
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w700,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            flex: 2,
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: <Widget>[
                                                Text(
                                                  "Appointment Status".tr,
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                SizedBox(height: 6.0),
                                                Text(
                                                  appointment.status
                                                      .toUpperCase()
                                                      .tr,
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 12,
                                                    color: appointment.status ==
                                                            'scheduled'
                                                        ? Colors.orange
                                                        : appointment.status ==
                                                                'cancelled'
                                                            ? Colors.redAccent
                                                            : Colors.green,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                }),
                              );
                            },
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    SizedBox(height: 10),
                            itemCount: appointments.length,
                          );
                        } else {
                          return _buildEmptyAppointmentsPlaceholder();
                        }
                      } else {
                        return _buildEmptyAppointmentsPlaceholder();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ));
  }

  Widget _buildAppointmentPlaceholders() {
    return ListView.separated(
      shrinkWrap: true,
      padding: EdgeInsets.all(10),
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (BuildContext context, int index) {
        return Card(
          elevation: 1,
          shape: Border(
            left: BorderSide(
              color: Colors.grey.shade300,
              width: 4,
            ),
          ),
          child: Padding(
            padding:
                const EdgeInsets.only(top: 20, left: 10, right: 20, bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: <Widget>[
                    Container(
                      width: 80,
                      height: 20,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    SizedBox(height: 8),
                    Container(
                      width: 100,
                      height: 18,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ],
                ),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 120,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        width: 80,
                        height: 16,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade300,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
      separatorBuilder: (BuildContext context, int index) =>
          SizedBox(height: 10),
      itemCount: 3, // Show 3 placeholder items
    );
  }

  Widget _buildEmptyAppointmentsPlaceholder() {
    return SizedBox(
      width: double.infinity,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.calendar_today_outlined,
              size: 80,
              color: Colors.grey.shade400,
            ),
            SizedBox(height: 16),
            Text(
              "No Appointments Found".tr,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 8),
            Text(
              "Your appointment history will appear here".tr,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade500,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
