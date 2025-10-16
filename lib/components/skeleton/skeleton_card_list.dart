import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class SkeletonCardList extends StatelessWidget {
  final int count;
  final double avatarRadius;
  final double cardHeight;
  final double cardWidth;
  final double spacing;
  final double padding;
  final bool isCircleAvatar;

  const SkeletonCardList({
    super.key,
    this.count = 4,
    this.avatarRadius = 20,
    this.cardHeight = 36,
    this.cardWidth = double.infinity,
    this.spacing = 16,
    this.padding = 16,
    this.isCircleAvatar = false,
  });

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      enabled: true,
      child: SingleChildScrollView(
        child: Column(
          children: List.generate(count, (index) => Padding(
            padding: EdgeInsets.symmetric(horizontal: padding, vertical: 6.0),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: avatarRadius * 2,
                          height: avatarRadius * 2,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: isCircleAvatar
                                ? BorderRadius.circular(avatarRadius)
                                : BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                height: 16,
                                width: 120,
                                color: Colors.grey[200],
                              ),
                              const SizedBox(height: 6),
                              Container(
                                height: 12,
                                width: 60,
                                color: Colors.grey[200],
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 20,
                          width: 60,
                          color: Colors.grey[200],
                        ),
                      ],
                    ),
                    SizedBox(height: spacing),
                    Container(
                      height: 14,
                      width: 180,
                      color: Colors.grey[200],
                    ),
                    SizedBox(height: spacing),
                    Container(
                      height: cardHeight,
                      width: cardWidth,
                      color: Colors.grey[200],
                    ),
                  ],
                ),
              ),
            ),
          )),
        ),
      ),
    );
  }
}
