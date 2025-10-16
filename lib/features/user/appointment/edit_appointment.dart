

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'package:get/get.dart';
import 'package:dropdown_search/dropdown_search.dart';
import 'package:intl/intl.dart';
import 'package:savemom/Config/Colors.dart';
import 'package:savemom/Config/global_config.dart';
import 'package:savemom/api/requests/appointment_api.dart';
import 'package:savemom/api/requests/user/doctor_api.dart';
import 'package:savemom/api/requests/user/hospital_api.dart';

import 'package:savemom/components/snackbar.dart';
import 'package:savemom/controllers/globla_user_controller.dart';
import 'package:savemom/controllers/main_controller.dart';


import 'package:savemom/model/entity.dart';
import 'package:savemom/model/time_slots.dart';

class EditAppointment extends StatefulWidget {
  final String appointmentId;
  final String? summary;
  final DateTime? date;
  final String? ancid;
  final Entity? selectedDoctor;

  const EditAppointment({super.key, this.date, this.ancid, this.summary, this.selectedDoctor, required this.appointmentId});

  @override
  State<EditAppointment> createState() => _EditAppointmentState();
}

class _EditAppointmentState extends State<EditAppointment> {



final formKey = GlobalKey<FormState>();

  Entity? selectedHospital;

  Entity? selectedDoctor;

  DateTime? selectedDate;

  final dateController = TextEditingController();

  List<TimeSlots> timeSlots = [];

  void getTimeSlots () async {


    if(selectedDoctor == null || selectedDate == null){ 
      return;
    }

    final req = await DoctorApi.getDoctorTimeSlots(
      selectedDoctor!.id, 
      selectedDate!
    );

    if(req.success){
      timeSlots = TimeSlots.fromJsonArray(req.items);

      if(timeSlots.isEmpty){
        showTextToast(
          "No time slots available for this doctor on this date".tr,
          false,
          context
        );

        openDatePicker();

        selectedTimeSlot = null;


      }

      setState(() {
        
      });

  }
  }

  int? selectedTimeSlot;

  final descController = TextEditingController();

  bool isLoading = false;

void triggerTimeSlotDialog (context){

    showModalBottomSheet(
    context: context,
    builder: (context) => 
    SizedBox(
      height: MediaQuery.of(context).size.height / 2,
      child: SingleChildScrollView(
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
              padding: const EdgeInsets.all(20.0),
              child: Text(
                "Available slots".tr,
                style:const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 18),
              )),
              const  SizedBox(
            height: 10,
          ),
            Center(
              child: Wrap(
                        spacing: 10.0,
                        children: 
                List.generate(
                  timeSlots.length,
                  (index) => ChoiceChip(

                    checkmarkColor: Colors.white,
                    
                    shadowColor: Colors.grey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0)
                    ),
                    label: Text(
                      "${timeSlots[index].formattedAvailableFrom} : ${timeSlots[index].formattedAvailableTo}",
                      style: TextStyle(
                        fontSize: 12,
                        color: selectedTimeSlot==index ? White : Black800
                      ),
                    ),
                    selectedColor: getPrimaryColor(context),
                    backgroundColor: White,
                    selected: index == selectedTimeSlot,
                    onSelected: (value) {
                      
                        if (value) {
                          selectedTimeSlot = index;
                        } else {
                          selectedTimeSlot = null; // Or any invalid ID to deselect
                        }

                        setState(() {
                          
                        });

                        Navigator.pop(context);
                    
                    },
                    labelStyle: TextStyle(color: White),
                  ),
                )                             
                        ),
              ),
        
        ],
      )),
    ),
  
  
  );
                        
}

  void editAppointment() async {




     if(selectedTimeSlot == null){
        showToast("Please select a time slot".tr, false);
        return;
    }




    setState(() {
      isLoading = true;
    });

    if (formKey.currentState!.validate()) {
      if (selectedHospital == null) {
        showToast("Please select a hospital".tr, false);
        return;
      }

      if (selectedDoctor == null) {
        showToast("Please select a doctor".tr, false);
        return;
      }

      if (selectedTimeSlot == null) {
        setState(() {
          isLoading = false;
                            });
                            FocusScope.of(context).unfocus();
                             
                            showToast("Please select a time slot".tr, false);
                            return;
                          }



                        final appointmentData = {
                          "doctor_id": selectedDoctor!.id,
                          "appointment_date": selectedDate!.toIso8601String(),
                          "timing_id": timeSlots[selectedTimeSlot!].id,
                          "reason": descController.text,
                          "id" : widget.appointmentId,
                        };


                        final req = await AppointmentApi.updateAppointment(appointmentData);

                        if(req.success){
                          Get.back();
                        }


                        showToast(req.detail.tr, req.success);


                        }

    setState(() {
      isLoading = false;
    });
  }


  

  @override
  void initState() {
    super.initState();

    if(widget.selectedDoctor != null){
      selectedDoctor = widget.selectedDoctor;
    }

    if(widget.date != null){
      selectedDate = widget.date;
      dateController.text = DateFormat('dd-MM-yyyy').format(widget.date!);
    }

    // if(Get.find<MainController>().entityID.value != null){
    //   selectedHospital = Entity(
    //     id: Get.find<MainController>().entityID.value!,
    //     name: "Default Hospital",
    //     image: ""
    //   );
    // }

    if(selectedDoctor!=null && selectedDate != null){
      getTimeSlots();
    }
  }


  void openDatePicker() async {
    
    if(selectedHospital == null){
      showTextToast("Please select a hospital first".tr, false, context);
      return;
    }

    // Use widget.date if provided, else fallback to now
    DateTime initial, first, last;
    if (widget.date != null) {
      initial = widget.date!;
      first = widget.date!.subtract(Duration(days: 30));
      last = widget.date!.add(Duration(days: 60));
    } else {
      initial = DateTime.now();
      first = DateTime.now();
      last = DateTime.now().add(Duration(days: 60));
    }

    showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    ).then((selDate) {
      if(selDate!=null){
        print(selDate);
        selectedDate= selDate;
        dateController.text = DateFormat('dd-MM-yyyy').format(selDate);
        getTimeSlots();
      }
    });
  }
  @override
  Widget build(BuildContext context) {

    final PrimaryColor = getPrimaryColor(context);
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text("Appointment".tr),
        ),
                body: SingleChildScrollView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    
                      Container(
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white38.withOpacity(0.4),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(12)),
                        ),
                         child: Theme(
                          data: ThemeData(
                            textTheme:  TextTheme(
                                titleMedium: TextStyle(color: PrimaryColor)),
                          ),
      child: 
      DropdownSearch<Entity>(
      selectedItem: selectedHospital,
      compareFn: (item1, item2) => item1.name == item2.name,
      popupProps: PopupProps.modalBottomSheet(
        modalBottomSheetProps: ModalBottomSheetProps(
          shape: RoundedRectangleBorder(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
        ),
        showSearchBox: true,
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.search, color: Colors.grey),
            hintText: "Search hospital...".tr,
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      
        itemBuilder: (context, item, isSelected, isDisabled) {
          return ListTile(
            title: Text(
              item.name,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Theme.of(context).primaryColor : null,
              ),
            ),
            selected: isSelected,
            selectedTileColor: Theme.of(context).primaryColor.withOpacity(0.1),
      
            leading: CircleAvatar(
              
              child: CachedNetworkImage(
                fit: BoxFit.cover,
                imageUrl: item.image ?? "",
                placeholder: (context, url) => const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.error),
              ),
      
            ),
          );
        },
        searchDelay: const Duration(milliseconds: 300),
        title: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Text(
            "Select Hospital".tr,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ),
      ),
      dropdownBuilder: (context, selectedItem) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            selectedItem?.name ?? "",
            style: TextStyle(
              fontSize: 16,
              // color: selectedItem != null ? null : Theme.of(context).primaryColor.withOpacity(0.7),
            ),
          ),
        );
      },
      decoratorProps: DropDownDecoratorProps(
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              width: 2,
              color: Theme.of(context).primaryColor,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(
              // color: Theme.of(context).primaryColor.withOpacity(0.5),
            ),
          ),
          labelText: "Select Hospital".tr,
          labelStyle: TextStyle(
            // color: Theme.of(context).primaryColor,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
      
      filterFn: (item, filter) {
        if (filter == null || filter.isEmpty) {
          return true;
        }
        return item.name.toLowerCase().contains(filter.toLowerCase());
      },
      
      items: (filter, loadProps) async {
        
        final req = await HospitalApi.getHospitalsPaginated(1, filter,20);
        
        final items = req.map((v)=> Entity(id: v.id, name: v.name, image: v.logoImage)).toList();
      
        return items;
      
        },
      onChanged: (value) {
        if (value != null) {
          selectedHospital = value;
          // controller.fetchDoctors();
        }
      },
        )
      
      
      ),
      
                            
                            ),
      
      
                      SizedBox(
                          height: 18,
                      ),
      
            
                   
                         
                   
                    Container(
                        height: 60,
                        decoration: BoxDecoration(
                          color: Colors.white38.withOpacity(0.4),
                          borderRadius:
                              const BorderRadius.all(Radius.circular(12)),
                        ),
                         child: Theme(
                          data: ThemeData(
                            textTheme: TextTheme(
                                titleMedium: TextStyle(color: PrimaryColor)),
                          ),
                          child: 
      
      DropdownSearch<Entity>(
      selectedItem: selectedDoctor,
      compareFn: (item1, item2) => item1.name == item2.name,
      popupProps: PopupProps.modalBottomSheet(
        modalBottomSheetProps: const ModalBottomSheetProps(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
        ),
        showSearchBox: true,
        searchFieldProps: TextFieldProps(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search, color: Colors.grey),
            hintText: "Search doctor...".tr,
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: PrimaryColor, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
        itemBuilder: (context, item, isDisabled, isSelected) {
          return ListTile(
            title: Text(
              item.name.tr,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? Theme.of(context).primaryColor : null,
              ),
            ),
            selected: isSelected,
            selectedTileColor: Theme.of(context).primaryColor.withOpacity(0.1),
      
            leading: CircleAvatar(
              
              child: renderUserImage(item.image,null),
      
            ),
          );
        },
        searchDelay: const Duration(milliseconds: 300),
        title: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                spreadRadius: 1,
                blurRadius: 2,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Text(
            "Select Doctor".tr,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
      dropdownBuilder: (context, selectedItem) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            selectedItem?.name ?? "",
            style: const TextStyle(fontSize: 16),
          ),
        );
      },
      decoratorProps: DropDownDecoratorProps(
        decoration: InputDecoration(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:  BorderSide(width: 2, color: PrimaryColor),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            // borderSide: const BorderSide(color: Colors.grey),
          ),
          labelText: "Select Doctor".tr,
          // labelStyle: const TextStyle(color: Colors.grey),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
        ),
      ),
      filterFn: (item, filter) {
        if (filter == null || filter.isEmpty) {
          return true;
        }
        return item.name.toLowerCase().contains(filter.toLowerCase());
      },
      items:(filter, loadProps) async {
        if (selectedHospital == null) {
          return [];
        }
      
        final req = await DoctorApi.getDoctorsPaginated(selectedHospital!.id,1, filter);
      
        return req.success
            ? Entity.fromJsonArray(req.items)
            : [];
      } ,
      onChanged: (value) {
        if (value != null) {
          selectedDoctor = value;
      
          getTimeSlots();
      
        }
      },
        ),
      
      
      
                           
                            
                            )),
                      
                      
                      
                      SizedBox(
                          height: 18,
                        ),
                         TextFormField(
                                               controller: dateController,
                                               
                                               decoration: InputDecoration(
                            labelText: "Appointment Date".tr,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12)
                            )),
                                               readOnly: true,
                                               onTap: () {
                                                openDatePicker();
                                               },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                              return 'Please select Appointment Date'.tr;
                              }
                              return null;
                            },
                          ),
       
                     SizedBox(
                      height: 18,
                    ),
                     Visibility(
                      visible: timeSlots.isNotEmpty,
                      child: TextButton(
                          onPressed: (){
                            timeSlots.isEmpty ? showTextToast("No Slots Available".tr, false, context) : triggerTimeSlotDialog(context);
                          },
                           child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               Text(
                                  timeSlots.isEmpty? "No Slots Available".tr:"View Available Slots".tr,
                                  style: TextStyle(fontSize: 18),
                                  ),
      
                                      selectedTimeSlot !=null?
                    Column(
                      children: [
                       const SizedBox(height: 18,),
      
                        Wrap(
                          
                          children: [
                        
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                        
                              children: [
                                Text(
                                  "Time Slot:    ".tr,
                                  style:const TextStyle(fontSize: 14, fontWeight: FontWeight.bold,color: Colors.black),
                                ),
                        
                              Container(
                                padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 10),
      
                                decoration: BoxDecoration(
                              
                                  border: Border.all(),
                                
                                  borderRadius: BorderRadius.all( Radius.circular(20)),
                                  
                                ),
                                child: Text(
                                "${timeSlots[selectedTimeSlot as int].formattedAvailableFrom}-${timeSlots[selectedTimeSlot as int].formattedAvailableTo}",
                                style:const TextStyle(fontSize: 14,
                                fontWeight: FontWeight.bold,
                                ),
                               ),
                              ),
                              ],
                            ),
                        
                          ],
                        ),
                      ],
                    ):Container()
                    
      
      
      
                             ],
                           )),
                    ),
      
      
                    SizedBox(height: 18,),
      
                    
                                      TextFormField(
      
                      decoration: InputDecoration(
                          labelText: "Diagnosis Description".tr,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12)
                          )),
                      keyboardType: TextInputType.text,
                      controller: descController,
                      maxLines: 5,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter Diagnosis Description'.tr;
                        }
                        return null;
                      },
                    ),
      
                                      SizedBox(
                      height: 18,
                    ),
      
      
                    Center(
                      child: 
                      ElevatedButton(
                        onPressed: isLoading ? null : editAppointment,
                        child: isLoading
                            ? CircularProgressIndicator()
                            : Text("Edit Appointment".tr),
                      )
                    )
                  
                  
                  ],
                ),
              ),
            ),
          ),
      
      
        ),
    );
    }
}




