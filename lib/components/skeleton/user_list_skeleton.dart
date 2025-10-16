import 'package:flutter/material.dart';
import 'package:skeletonizer/skeletonizer.dart';

class UserListSkeleton extends StatelessWidget {
  final int itemCount;
  const UserListSkeleton({Key? key, this.itemCount = 6}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Skeletonizer(
      child: ListView.separated(
        separatorBuilder: (context, index) => Divider(color: Colors.grey[300]),
        itemCount: itemCount,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        height: 12,
                        color: Colors.grey[300],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: 100,
                        height: 10,
                        color: Colors.grey[200],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 24,
                  height: 24,
                  color: Colors.grey[300],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
