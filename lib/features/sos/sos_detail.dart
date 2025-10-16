import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/features/chat/chat_page.dart';
import 'package:savemom/services/firebase.dart';
import 'package:url_launcher/url_launcher.dart';

class SOSDetailView extends StatelessWidget {
  final Map<String, dynamic> alert;

  SOSDetailView({required this.alert});

  Widget renderUserImage(String? imageUrl, double radius) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return getDefaultUserImage(radius);
    }
    
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        image: DecorationImage(
          image: NetworkImage(imageUrl),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget getDefaultUserImage(double? radius) {
    return Container(
      decoration: BoxDecoration(
        color: Color(0xFF4A6741),
        borderRadius: BorderRadius.circular(radius ?? 52),
      ),
      child: Center(
        child: Icon(
          Icons.person,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }

  // Function to open Google Maps with location
  Future<void> _openGoogleMaps() async {
    final double lat = alert['lat'];
    final double lng = alert['lng'];
    final String googleMapsUrl = 'https://www.google.com/maps/search/?api=1&query=$lat,$lng';
    
    if (await canLaunchUrl(Uri.parse(googleMapsUrl))) {
      await launchUrl(Uri.parse(googleMapsUrl), mode: LaunchMode.externalApplication);
    } else {
      // Fallback to native maps app
      final String fallbackUrl = 'geo:$lat,$lng';
      if (await canLaunchUrl(Uri.parse(fallbackUrl))) {
        await launchUrl(Uri.parse(fallbackUrl));
      }
    }
  }

  // Function to open directions in Google Maps
  Future<void> _openDirections() async {
    final double lat = alert['lat'];
    final double lng = alert['lng'];
    final String directionsUrl = 'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng';
    
    if (await canLaunchUrl(Uri.parse(directionsUrl))) {
      await launchUrl(Uri.parse(directionsUrl), mode: LaunchMode.externalApplication);
    }
  }

  // Function to make a phone call
  Future<void> _makePhoneCall() async {
    final String phoneNumber = alert['phone'];
    if (phoneNumber != null && phoneNumber.isNotEmpty && phoneNumber != 'No phone number') {
      final String phoneUrl = 'tel:$phoneNumber';
      if (await canLaunchUrl(Uri.parse(phoneUrl))) {
        await launchUrl(Uri.parse(phoneUrl));
      }
    } else {
      // Show snackbar if no phone number available
      // Note: You'll need to pass BuildContext to use this
      print('No phone number available');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(),
      body: Column(
        children: [
          Expanded(
            child: Column(
              children: [
                // Top colored section with user card
                Container(
                  color: alert['bgColor'],
                  padding: EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Container(
                      width: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Card(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        splashColor: alert['bgColor'],
                                        onTap: () async {
                                          // Handle tap - could navigate to update user or show options
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(20.0),
                                          child: Container(
                                            height: MediaQuery.of(context).size.height / 4,
                                            width: 100,
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                              children: [
                                                CircleAvatar(
                                                  backgroundColor: Colors.transparent,
                                                  radius: 52,
                                                  child: alert['image'] != null && alert['image'].isNotEmpty
                                                      ? ClipOval(
                                                          child: CachedNetworkImage(
                                                            imageUrl: alert['image'],
                                                            width: 104,
                                                            height: 104,
                                                            fit: BoxFit.cover,
                                                            errorWidget: (context, error, stackTrace) {
                                                              return Image.asset(
                                                                "assets/PatientId.png",
                                                                width: 72,
                                                                height: 100,
                                                              );
                                                            },
                                                          ),
                                                        )
                                                      : Image.asset(
                                                          "assets/PatientId.png",
                                                          width: 72,
                                                          height: 100,
                                                        ),
                                                ),
                                                SizedBox(height: 18),
                                                Text(
                                                  "Patient Name".tr,
                                                  style: TextStyle(fontSize: 16),
                                                ),
                                                Flexible(
                                                  child: Text(
                                                    alert['name'],
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.w500
                                                    ),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 16),
                                  Expanded(
                                    child: Card(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12)
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(12),
                                        splashColor: alert['bgColor'],
                                        onTap: () async {
                                          // Open Google Maps when location card is tapped
                                          await _openGoogleMaps();
                                        },
                                        child: Padding(
                                          padding: const EdgeInsets.all(20.0),
                                          child: Container(
                                            height: MediaQuery.of(context).size.height / 4,
                                            width: 120,
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                              children: [
                                                Container(
                                                  width: 104,
                                                  height: 104,
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey[100],
                                                    borderRadius: BorderRadius.circular(52),
                                                  ),
                                                  child: Icon(
                                                    Icons.location_on,
                                                    size: 50,
                                                    color: alert['color'],
                                                  ),
                                                ),
                                                SizedBox(height: 18),
                                                Text(
                                                  "Location",
                                                  style: TextStyle(fontSize: 16),
                                                ),
                                                Flexible(
                                                  child: Text(
                                                    "${alert['lat']?.toStringAsFixed(4)}, ${alert['lng']?.toStringAsFixed(4)}",
                                                    textAlign: TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w500
                                                    ),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                // White section with message and buttons
                Expanded(
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Time
                        Row(
                          children: [
                            Text(
                              'Time : '.tr,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              alert['time'],
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 24),
                        // Message
                        Text(
                          'Message'.tr,
                          style: TextStyle(
                            fontSize: 14,
                            color: alert['color'],
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          alert['message'],
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.black,
                          ),
                        ),
                        SizedBox(height: 32),
                        // Action buttons row 1
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 48,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    // Open Google Maps with location
                                    await _openGoogleMaps();
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: alert['color'],
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.location_on, size: 18),
                                      SizedBox(width: 8),
                                      Text(
                                        'Location'.tr,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Container(
                                height: 48,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    // Open directions in Google Maps
                                    await _openDirections();
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: alert['color'],
                                    side: BorderSide(color: alert['color']),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.directions, size: 18),
                                      SizedBox(width: 8),
                                      Text(
                                        'Directions'.tr,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16),
                        // Action buttons row 2
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 48,
                                child: OutlinedButton(
                                  onPressed: () async {
                                  
                          final cid = await OurFirebase.getConversationId(
                          Userapi.getUserID()! , alert["senderId"]);

                          if(cid==null){
                         Get.to(()=> 
                            ChatPage(conversationId: null, currentUserId: Userapi.getUserID() ?? "", 
                            otherUserId: alert["senderId"], name: alert["name"], image: alert["image"])
                            );
                          }else{

                            Get.to(()=>
                           ChatPage(conversationId: cid,
                            currentUserId: Userapi.getUserID() ?? "", 
                            otherUserId: alert["senderId"], name: alert["name"], image: alert["image"])
                            );
                          

                          }
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: alert['color'],
                                    side: BorderSide(color: alert['color']),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.chat_bubble_outline, size: 18),
                                      SizedBox(width: 8),
                                      Text(
                                        'Chat'.tr,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Container(
                                height: 48,
                                child: OutlinedButton(
                                  onPressed: () async {
                                    // Make phone call
                                    await _makePhoneCall();
                                  },
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: alert['color'],
                                    side: BorderSide(color: alert['color']),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.call, size: 18),
                                      SizedBox(width: 8),
                                      Text(
                                        'Call'.tr,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        // Removed the "Click to Resolve" button as requested
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}