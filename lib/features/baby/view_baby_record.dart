import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/get_core.dart';
import 'package:savemom/api/requests/user/pregnancy_api.dart';
import 'package:savemom/features/baby/add_baby_drawer.dart';
import 'package:savemom/model/baby_record.dart';

class BabyRecordView extends StatelessWidget {
  final BabyRecord babyRecord;

  const BabyRecordView({
    Key? key,
    required this.babyRecord,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(babyRecord.name.tr),
        elevation: 0,

        actions: [
          IconButton(onPressed: (){
            Get.to(()=> AddBabyRecordPage(record: babyRecord,));
          }, icon: Icon(Icons.edit)),
          IconButton(onPressed: (){

          _showDeleteConfirmation(context);

          }, icon: Icon(Icons.delete)),

        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card with Baby Name and Basic Info
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: LinearGradient(
                    colors: [Colors.pink.shade50, Colors.blue.shade50],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.child_care,
                      size: 60,
                      color: Colors.pink.shade300,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      babyRecord.name.tr,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Born on ${_formatDate(babyRecord.deliveryDate)}'.tr,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Basic Information Section
            _buildSection(
              title: 'Basic Information',
              icon: Icons.info_outline,
              children: [
                _buildInfoRow('ID', babyRecord.id),
                _buildInfoRow('Gender', babyRecord.gender ?? 'Not specified'),
                _buildInfoRow('Blood Group', babyRecord.bloodGroup ?? 'Not specified'),
                _buildInfoRow('Weight', babyRecord.weight != null 
                    ? '${babyRecord.weight!.toStringAsFixed(2)} kg' 
                    : 'Not recorded'),
                _buildInfoRow('Condition', babyRecord.condition ?? 'Not specified'),
              ],
            ),

            const SizedBox(height: 16),

            // Delivery Information Section
            _buildSection(
              title: 'Delivery Information',
              icon: Icons.local_hospital,
              children: [
                _buildInfoRow('Type of Delivery', babyRecord.typeOfDelivery),
                _buildInfoRow('Delivery Date', _formatDateTime(babyRecord.deliveryDate)),
                if (babyRecord.entityId != null)
                  _buildInfoRow('Entity ID', babyRecord.entityId!),
              ],
            ),

            // Photos Section
            if (babyRecord.photo != null && babyRecord.photo!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildMediaSection(
                title: 'Photos',
                icon: Icons.photo_library,
                mediaList: babyRecord.photo!,
                isVideo: false,
              ),
            ],

            // Videos Section
            if (babyRecord.video != null && babyRecord.video!.isNotEmpty) ...[
              const SizedBox(height: 16),
              _buildMediaSection(
                title: 'Videos',
                icon: Icons.video_library,
                mediaList: babyRecord.video!,
                isVideo: true,
              ),
            ],

            const SizedBox(height: 20),
          ],
        ),
      ),

    );
  }

  Widget _buildSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.pink.shade400, size: 24),
                const SizedBox(width: 8),
                Text(
                  title.tr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:'.tr,
              style: const TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.tr,
              style: TextStyle(
                color: Colors.grey.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaSection({
    required String title,
    required IconData icon,
    required List<String> mediaList,
    required bool isVideo,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.pink.shade400, size: 24),
                const SizedBox(width: 8),
                Text(
                  title.tr,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const Spacer(),
                Text(
                  '${mediaList.length} ${mediaList.length == 1 ? 'item'.tr : 'items'.tr}',
                  style: TextStyle(
                    color: Colors.grey.shade600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: mediaList.length,
                itemBuilder: (context, index) {
                  return Container(
                    width: 100,
                    height: 100,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey.shade200,
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          isVideo ? Icons.play_circle_outline : Icons.image,
                          size: 40,
                          color: Colors.grey.shade500,
                        ),
                        if (isVideo)
                          Positioned(
                            bottom: 4,
                            right: 4,
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: Colors.black54,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(
                                Icons.videocam,
                                size: 12,
                                color: Colors.white,
                              ),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDateTime(DateTime date) {
    return '${date.day}/${date.month}/${date.year} at ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }



  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete Record'.tr),
        content: Text('Are you sure you want to delete ${babyRecord.name}\'s birth record? This action cannot be undone.'.tr),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child:  Text('Cancel'.tr),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final req = await PregnancyApi.deleteBirthRecord(babyRecord.id);
              Get.back();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade400,
              foregroundColor: Colors.white,
            ),
            child:  Text('Delete'.tr),
          ),
        ],
      ),
    );
  }
}