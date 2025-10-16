import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SkeletonPregnancyList extends StatelessWidget {
  final int itemCount;
  const SkeletonPregnancyList({super.key, this.itemCount = 2});

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 16, bottom: 100),
        itemCount: itemCount,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Card(
              shadowColor: Colors.grey.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(Icons.pregnant_woman, color: Colors.grey[100], size: 24),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(width: 100, height: 18, color: Colors.grey[300]),
                                const SizedBox(height: 6),
                                Container(width: 60, height: 14, color: Colors.grey[200]),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          width: 60,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.grey[300],
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(width: 180, height: 14, color: Colors.grey[200]),
                    const SizedBox(height: 12),
                    Container(width: 180, height: 14, color: Colors.grey[200]),
                    const SizedBox(height: 12),
                    Container(width: 180, height: 14, color: Colors.grey[200]),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
