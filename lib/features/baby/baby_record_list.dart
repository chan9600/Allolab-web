import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/api/response.dart';
import 'package:savemom/features/baby/view_baby_record.dart';
import 'package:savemom/model/baby_record.dart';

class BabyRecordList extends StatefulWidget {
  const BabyRecordList({super.key});

  @override
  State<BabyRecordList> createState() => _BabyRecordListState();
}

class _BabyRecordListState extends State<BabyRecordList> {
  // Add a key to force rebuild of FutureBuilder
  Key _futureBuilderKey = UniqueKey();
  
  // Method to refresh the data
  void _refreshData() {
    setState(() {
      _futureBuilderKey = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title:  Text(
          'Baby Records'.tr,
        ),
        actions: [
          // Optional: Add manual refresh button
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: FutureBuilder<APIResponse>(
        key: _futureBuilderKey, // Add key to force rebuild
        future: PregnancyApi.listBirthRecords(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return  Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: Colors.pink),
                  SizedBox(height: 16),
                  Text(
                    'Loading baby records...'.tr,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red[300],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading records'.tr,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${snapshot.error}'.tr,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child:  Text('Retry'.tr),
                  ),
                ],
              ),
            );
          } else if (snapshot.hasData) {
            final data = snapshot.data!;
            final bool success = data.success ?? false;
            final List<dynamic> items = data.items ?? [];

            if (!success || items.isEmpty) {
              return Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.baby_changing_station,
                      size: 80,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'No baby records found'.tr,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Baby records will appear here once available'.tr,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _refreshData,
                      child:  Text('Refresh'.tr),
                    ),
                  ],
                ),
              );
            }

            final records = items.map((item) => BabyRecord.fromJson(item)).toList();
            
            return RefreshIndicator(
              onRefresh: () async {
                _refreshData();
                // Small delay to ensure the refresh animation completes
                await Future.delayed(const Duration(milliseconds: 500));
              },
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: records.length,
                itemBuilder: (context, index) {
                  return BabyRecordCard(
                    record: records[index],
                    onRecordUpdated: _refreshData, // Pass refresh callback
                  );
                },
              ),
            );
          } else {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.baby_changing_station,
                    size: 80,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No baby records found'.tr,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _refreshData,
                    child: const Text('Refresh'),
                  ),
                ],
              ),
            );
          }
        },
      ),
    );
  }
}

class BabyRecordCard extends StatelessWidget {
  final BabyRecord record;
  final VoidCallback? onRecordUpdated; // Add callback for when record is updated

  const BabyRecordCard({
    super.key, 
    required this.record,
    this.onRecordUpdated,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () async {
          // Navigate to view page and wait for result
          final result = await Get.to(() => BabyRecordView(babyRecord: record));
          
          // Refresh the list when returning from view page
          // This ensures any changes made in the view page are reflected
          if (onRecordUpdated != null) {
            onRecordUpdated!();
          }
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with name and gender
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.pink[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      record.gender?.toLowerCase() == 'male' 
                        ? Icons.boy 
                        : record.gender?.toLowerCase() == 'female'
                          ? Icons.girl
                          : Icons.baby_changing_station,
                      color: Colors.pink[400],
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          record.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        if (record.gender != null)
                          Text(
                            record.gender!.toUpperCase(),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (record.photo?.isNotEmpty == true || record.video?.isNotEmpty == true)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (record.photo?.isNotEmpty == true) ...[
                            Icon(Icons.photo, size: 12, color: Colors.blue[600]),
                            const SizedBox(width: 2),
                            Text(
                              '${record.photo!.length}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.blue[600],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                          if (record.photo?.isNotEmpty == true && record.video?.isNotEmpty == true)
                            const SizedBox(width: 4),
                          if (record.video?.isNotEmpty == true) ...[
                            Icon(Icons.videocam, size: 12, color: Colors.blue[600]),
                            const SizedBox(width: 2),
                            Text(
                              '${record.video!.length}',
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.blue[600],
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Key information
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      Icons.calendar_today,
                      'Birth Date',
                      _formatDate(record.deliveryDate),
                      Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoItem(
                      Icons.scale,
                      'Weight',
                      record.weight != null ? '${record.weight} kg' : 'N/A',
                      Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: _buildInfoItem(
                      Icons.local_hospital,
                      'Delivery',
                      record.typeOfDelivery,
                      Colors.purple,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildInfoItem(
                      Icons.bloodtype,
                      'Blood Group',
                      record.bloodGroup ?? 'N/A',
                      Colors.red,
                    ),
                  ),
                ],
              ),
              
              if (record.condition != null) ...[
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.health_and_safety, size: 16, color: Colors.blue[600]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          record.condition!,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.blue[800],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  color: color.withOpacity(0.8),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.grey[800],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}