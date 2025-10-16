import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SkeletonAppointmentCorousal extends StatelessWidget {
  final int itemCount;
  const SkeletonAppointmentCorousal({super.key, this.itemCount = 1});

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).primaryColor;
    var width = MediaQuery.of(context).size.width;
    int j = width < 600 ? 1 : 2;
    return Row(
      children: [
        for (int i = 0; i < j; i++)
          Expanded(
            flex: 1,
            child: SizedBox(
              height: MediaQuery.of(context).size.height / 2.2,
              child: Skeletonizer(
                  enabled: true,
                  child: Container(
                    margin: const EdgeInsets.only(left: 5, right: 5, top: 10),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                          top: 20.0, right: 20.0, left: 20.0, bottom: 20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Circle avatar skeleton
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 120,
                                      height: 18,
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                    const SizedBox(height: 6),
                                    Container(
                                      width: 80,
                                      height: 14,
                                      color: Colors.white.withOpacity(0.3),
                                    ),
                                  ],
                                ),
                              ),
                              // Status badge skeleton
                              Container(
                                width: 60,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Divider(
                              color: Colors.white.withOpacity(0.3), thickness: 2),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Icon(Icons.calendar_today,
                                  color: Colors.white.withOpacity(0.3), size: 18),
                              const SizedBox(width: 8),
                              Container(
                                width: 100,
                                height: 14,
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.access_time,
                                  color: Colors.white.withOpacity(0.3), size: 18),
                              const SizedBox(width: 8),
                              Container(
                                width: 80,
                                height: 14,
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.info_outline,
                                  color: Colors.white.withOpacity(0.3), size: 18),
                              const SizedBox(width: 8),
                              Container(
                                width: 120,
                                height: 14,
                                color: Colors.white.withOpacity(0.3),
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Container(
                                width: 140,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Container(
                                width: 140,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  )),
            ),
          )
      ],
    );
  }
}
