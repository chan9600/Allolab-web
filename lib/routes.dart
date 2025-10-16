import 'package:get/get.dart';
import 'package:savemom/features/user/appointment/appointment_list.dart';
import 'package:savemom/features/user/appointment/create_appointment.dart';


class AppRoutes {
  static const String appointmentList = '/appointmentList';
  static const String appointmentCreate = '/appointmentCreate';

  static final routes = [
    GetPage(name: appointmentList, page: () => AppointmentList()),
    GetPage(name: appointmentCreate, page: () => CreateAppointment()),
  ];
}
