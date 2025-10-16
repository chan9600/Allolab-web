import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'package:intl/intl.dart';

class SyncPage extends StatefulWidget {
  const SyncPage({super.key});

  @override
  State<SyncPage> createState() => _SyncPageState();
}

class _SyncPageState extends State<SyncPage> {
  bool isSyncing = false;
  bool synced = false;
  int syncProgress = 0;
  DateTime? lastSyncedTime;
  Timer? _timer;

  void startSync() {
    if (isSyncing) return;
    
    setState(() {
      isSyncing = true;
      syncProgress = 0;
      synced = false;
    });
    
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      setState(() {
        syncProgress += 1;
        if (syncProgress >= 100) {
          syncProgress = 100;
          isSyncing = false;
          synced = true;
          lastSyncedTime = DateTime.now();
          timer.cancel();
        }
      });
    });
  }

  String get formattedLastSyncTime {
    if (lastSyncedTime == null) {
      return 'Never synced';
    }
    return DateFormat('MMM d, yyyy HH:mm:ss').format(lastSyncedTime!);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sync Data'.tr),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSyncing)
                Column(
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: 20),
                    Text(
                      'Syncing data...'.tr+' ${syncProgress}%',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: syncProgress / 100,
                      backgroundColor: Colors.grey[200],
                      valueColor: AlwaysStoppedAnimation<Color>(
                          Theme.of(context).primaryColor),
                      minHeight: 10,
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    Icon(
                      synced ? Icons.check_circle : Icons.cloud_sync,
                      size: 72,
                      color: synced ? Colors.green : Colors.grey,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      synced ? 'Sync Complete'.tr : 'Ready to Sync'.tr,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              const SizedBox(height: 40),
              Card(
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                  Row(
                        children: [
                          Icon(Icons.access_time, color: Colors.blue),
                          SizedBox(width: 8),
                          Text(
                            'Last Synced:'.tr,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formattedLastSyncTime,
                        style: TextStyle(
                          fontSize: 18,
                          color: lastSyncedTime == null ? Colors.red : Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                onPressed: isSyncing ? null : startSync,
                icon: const Icon(Icons.sync),
                label:  Text('Start Sync'.tr),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}