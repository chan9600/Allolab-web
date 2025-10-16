import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/features/user/pregnancy_monitoring/mother/register_pregnancy_bottom.dart';

class NoPregnancyPage extends StatelessWidget {
  final Future<void> onRefresh;
  const NoPregnancyPage({super.key, required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Pregnancy Monitoring".tr),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/info/register_pregnancy.png",
                height: 200,
              ),
              const SizedBox(height: 32),
              Text(
                "No pregnancy record found".tr,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
             Text(
                "Register your pregnancy to track important milestones and health information".tr,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                icon: const Icon(Icons.add_circle_outline),
                label: Text("Register Pregnancy".tr, style: const TextStyle(fontSize: 16)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  showModalBottomSheet(
                    context: context,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    ),
                    builder: (context) => RegisterPregnancyBottom(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}