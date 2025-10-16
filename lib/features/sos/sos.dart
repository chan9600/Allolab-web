import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/sosApi.dart';
import 'package:savemom/features/sos/sos_detail.dart';

class SOSMainPage extends StatefulWidget {
  @override
  _SOSMainPageState createState() => _SOSMainPageState();
}

class _SOSMainPageState extends State<SOSMainPage> {
  int selectedIndex = 0;
  List<dynamic> sosAlerts = []; // Will hold the API data

  @override
  Widget build(BuildContext context) {
    return  SOSListView(
            sosAlerts: sosAlerts, 

            onAlertsLoaded: (alerts) {
              setState(() {
                sosAlerts = alerts;
              });
            },
          );
  }
}

class SOSListView extends StatefulWidget {
  final List<dynamic> sosAlerts;
  final Function(List<dynamic>) onAlertsLoaded;

  SOSListView({
    required this.sosAlerts, 
    required this.onAlertsLoaded,
  });

  @override
  State<SOSListView> createState() => _SOSListViewState();
}

class _SOSListViewState extends State<SOSListView> {
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSOSAlerts();
  }

  Future<void> _loadSOSAlerts() async {
    try {
      setState(() {
        isLoading = true;
      });
      
      final response = await SosApi.getReceived();
      
      if (response.success && response.items != null) {
        List<dynamic> alerts = response.items;
        
        // Transform the API data to match your UI structure
        List<Map<String, dynamic>> transformedAlerts = alerts.map((alert) {
          return _transformSOSAlert(alert);
        }).toList();
        
        widget.onAlertsLoaded(transformedAlerts);
      }
    } catch (e) {
      print('Error loading SOS alerts: $e');
      // Handle error - maybe show a snackbar or error message
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Map<String, dynamic> _transformSOSAlert(dynamic apiAlert) {

    String priority = 'High Priority';
    Color priorityColor = Color(0xFFE57373);
    
    // Format the time
    String formattedTime = _formatTime(apiAlert['createdAt']);
    
    return {
      'id': apiAlert['id'],
      'name': apiAlert['sender']['name'] ?? 'Unknown',
      'message': apiAlert['reason'] ?? 'No reason provided',
      'time': formattedTime,
      'priority': priority,
      'avatar': apiAlert['sender']['image'],
      'image': apiAlert['sender']['image'],
      'color': priorityColor,
      'bgColor': priorityColor,
      'lat': apiAlert['lat'],
      'lng': apiAlert['lng'],
      'createdAt': apiAlert['createdAt'],
      'senderId': apiAlert['sender']['id'],
      'phone':apiAlert['sender']['phone'] ?? 'No phone number'
    };
  }

  String _formatTime(String createdAt) {
    try {
      DateTime dateTime = DateTime.parse(createdAt);
      DateTime now = DateTime.now();
      
      // If it's today, show time only
      if (dateTime.day == now.day && 
          dateTime.month == now.month && 
          dateTime.year == now.year) {
        return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
      } else {
        // If it's not today, show date
        return '${dateTime.day}/${dateTime.month}';
      }
    } catch (e) {
      return 'Unknown';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('SOS'.tr),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                _buildPriorityIndicator(Color(0xFFE57373), 'High Priority'),
                SizedBox(width: 12),
                _buildPriorityIndicator(Color(0xFFFF8A65), 'Medium Priority'),
                SizedBox(width: 12),
                _buildPriorityIndicator(Color(0xFF81C784), 'Low Priority'),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _getTodayDate(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.black87,
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.refresh),
                  onPressed: _loadSOSAlerts,
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoading
                ? Center(
                    child: CircularProgressIndicator(),
                  )
                : widget.sosAlerts.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.info_outline,
                              size: 64,
                              color: Colors.grey,
                            ),
                            SizedBox(height: 16),
                            Text(
                              'No SOS alerts at the moment'.tr,
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadSOSAlerts,
                        child: ListView.builder(
                          itemCount: widget.sosAlerts.length,
                          itemBuilder: (context, index) {
                            return SOSAlertCard(
                              alert: widget.sosAlerts[index],
                              onTap: () => Get.to(() => SOSDetailView(alert: widget.sosAlerts[index], )),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  String _getTodayDate() {
    DateTime now = DateTime.now();
    List<String> months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                          'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return 'Today, ${months[now.month - 1]} ${now.day}';
  }

  Widget _buildPriorityIndicator(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        SizedBox(width: 6),
        Text(
          label.tr,
          style: TextStyle(
            fontSize: 12,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }
}

class SOSAlertCard extends StatelessWidget {
  final Map<String, dynamic> alert;
  final VoidCallback onTap;

  SOSAlertCard({required this.alert, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: alert['color'].withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(color: alert['color'], width: 2),
          ),
          child: Center(
            child: alert['image'] != null && alert['image'].isNotEmpty
                ? ClipOval(
                    child: CachedNetworkImage(
                      imageUrl: 
                      alert['image'],
                      width: 46,
                      height: 46,
                      fit: BoxFit.cover,
                      errorWidget: (context, error, stackTrace) {
                        return Text(
                          alert['name'][0],
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: alert['color'],
                          ),
                        );
                      },
                    ),
                  )
                : Text(
                    alert['name'][0],
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: alert['color'],
                    ),
                  ),
          ),
        ),
        title: Text(
          alert['name'],
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Text(
              alert['message'],
              style: TextStyle(
                fontSize: 14,
                color: Colors.black54,
              ),
            ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              alert['time'],
              style: TextStyle(
                fontSize: 12,
                color: Colors.black54,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(height: 4),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.black26,
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
