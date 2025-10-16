import 'package:flutter/material.dart';
import 'package:get/get_utils/src/extensions/export.dart';
import 'package:intl/intl.dart';
import 'package:savemom/api/requests/UserApi.dart';
import 'package:savemom/features/settings/change_password.dart';
import 'package:savemom/utils/date_time.dart';

class LoginHistoryEntry {
  final String ip;
  final DateTime createdAt;
  final String? city;

  LoginHistoryEntry({
    required this.ip,
    required this.createdAt,
    this.city,
  });
}

class LoginHistory extends StatelessWidget {
  const LoginHistory({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    
    return Scaffold(
      appBar: AppBar(title: Text("Security".tr),),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
      
          ChangePassword(),


                                      Padding(
            padding: const EdgeInsets.symmetric(horizontal:  24.0, vertical: 8),
            child: Text(
              'Recent Login Activity'.tr,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
                
              ),
            ),
          ),
      

          Expanded(
            child: SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal:  16.0),
                    child: FutureBuilder(
                      future: Userapi.getLoginHistory(), 
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(
                            child: Padding(
                              padding: EdgeInsets.all(48.0),
                              child: CircularProgressIndicator(),
                            ),
                          );
                        }
                        
                        if (snapshot.hasError) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    size: 48,
                                    color: theme.colorScheme.error,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    'Error loading login history'.tr,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${snapshot.error}'.tr,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.error,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                            
                        if (!snapshot.hasData || !snapshot.data!.success) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.history,
                                    size: 48,
                                    color: theme.colorScheme.outline,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    "No login history available".tr,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                            
                        final data = snapshot.data!;
                        final items = data.items as List;
                        
                        if (items.isEmpty) {
                          return Center(
                            child: Padding(
                              padding: const EdgeInsets.all(24.0),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.history,
                                    size: 48,
                                    color: theme.colorScheme.outline,
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    "No login history found".tr,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                            
                        // Convert API data to LoginHistoryEntry objects
                        final List<LoginHistoryEntry> loginHistoryList = items.map((item) {
                          return LoginHistoryEntry(
                            ip: item['ip'] ?? 'Unknown',
                            createdAt: formatDateTime(item['createdAt']),
                            city: item['city'],
                          );
                        }).toList();
                            
                        return Column(
                          children: [
                            ...loginHistoryList.map((entry) {
                              final formattedDate = DateFormat("dd MMM yyyy").format(entry.createdAt);
                              final formattedTime = DateFormat("HH:mm").format(entry.createdAt);
                        
                              return Container(
                                  margin: const EdgeInsets.only(bottom: 16.0),
                                  child:Card(
                                    elevation: 2,
                                    // shadowColor: Colors.black.withOpacity(0.1),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(20.0),
                                      child: Column(
                                        children: [
                                          // Header with date and status
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: primaryColor.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: Icon(
                                                  Icons.calendar_today,
                                                  color: primaryColor,
                                                  size: 18,
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              Expanded(
                                                child: Text(
                                                  formattedDate,
                                                  style: theme.textTheme.titleMedium?.copyWith(
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 15
                                                  ),
                                                ),
                                              ),
                                              Container(
                                                padding: const EdgeInsets.symmetric(
                                                  horizontal: 12,
                                                  vertical: 6,
                                                ),
                                                decoration: BoxDecoration(
                                                  color: Colors.green.withOpacity(0.1),
                                                  borderRadius: BorderRadius.circular(20),
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.check_circle,
                                                      color: Colors.green,
                                                      size: 16,
                                                    ),
                                                    const SizedBox(width: 4),
                                                    Text(
                                                      'Login'.tr,
                                                      style: theme.textTheme.bodySmall?.copyWith(
                                                        color: Colors.green,
                                                        fontWeight: FontWeight.w500,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 20),
                                          // Details section
                                          Column(
                                            children: [
                                              _buildDetailRow(
                                                Icons.access_time,
                                                'Time',
                                                formattedTime,
                                                theme,
                                              ),
                                              const SizedBox(height: 16),
                                              _buildDetailRow(
                                                Icons.location_on,
                                                'Location',
                                                entry.city ?? 'Unknown Location',
                                                theme,
                                              ),
                                              const SizedBox(height: 16),
                                              _buildDetailRow(
                                                Icons.computer,
                                                'IP Address',
                                                entry.ip,
                                                theme,
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                            }).toList(),
                            const SizedBox(height: 16),
                          ],
                        );
                      },
                    ),
                  ),

                            Padding(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 1,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.info_outline,
                        color: primaryColor,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'We keep track of your login activity to help protect your account.'.tr,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        
                ],
              ),
            ),
          ),
          // Info card at bottom

        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value, ThemeData theme) {
    return Row(
      children: [
        Icon(
          icon,
          color: theme.colorScheme.outline,
          size: 20,
        ),
        const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: Text(
            label.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value.tr,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}