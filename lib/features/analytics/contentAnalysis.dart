import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:get/route_manager.dart';
import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/features/analytics/content_analytics.dart';
import 'package:savemom/utils/date_time.dart';
import 'package:timeago/timeago.dart' as timeago;

class MyContent {
  final String title;
  final String description;
  final String? imageUrl;
  final int viewCount;
  final int likeCount;
  final int shareCount;
  final DateTime createdAt;
  final String viewType;
  final String contentType;
  final int reachCount;
  

  MyContent({
    required this.title,
    required this.description,
    this.imageUrl,
    this.viewCount = 0,
    this.likeCount = 0,
    this.shareCount = 0,
    required this.createdAt,
    required this.viewType,
    required this.contentType,
    this.reachCount = 0,
    
  });

  static MyContent fromJson(Map<String, dynamic> json) {
    return MyContent(
      title: json["title"],
      description: json["description"],
      imageUrl: json["imageurl"],
      viewCount: json["viewCount"] ?? 0,
      likeCount: json["likeCount"] ?? 0,
      shareCount: json["shareCount"] ?? 0,
      createdAt: formatDateTime(json["createdAt"]),
      viewType: json["viewType"],
      contentType: json["content_types"]["contentType"],
      reachCount: json["reachCount"] ?? 0,
      
    );
  }
}

class MediaAnalyticsPage extends StatelessWidget {
  const MediaAnalyticsPage({Key? key}) : super(key: key);

  Future<List<MyContent>> fetchContentList() async {
    List<MyContent> contentList = [];

    try {
      final response = await Contentapi.getMyContent();
      for (var item in response.items) {
        contentList.add(MyContent.fromJson(item));
      }
    } catch (e) {
      debugPrint('Error fetching content: $e');
    }

    return contentList;
  }

  // Calculate analytics from content list
  Map<String, dynamic> calculateAnalytics(List<MyContent> contentList) {
    if (contentList.isEmpty) {
      return {
        'totalViews': 0,
        'totalReach': 0,
        'totalLikes': 0,
        'topCategory': 'N/A',
        'topCardType': 'N/A',
      };
    }

    int totalViews = contentList.fold(0, (sum, content) => sum + content.viewCount);
    int totalReach = contentList.fold(0, (sum, content) => sum + content.reachCount);
    int totalLikes = contentList.fold(0, (sum, content) => sum + content.likeCount);

    // Find most common content type and view type
    Map<String, int> contentTypeCounts = {};
    Map<String, int> viewTypeCounts = {};

    for (var content in contentList) {
      contentTypeCounts[content.contentType] = 
          (contentTypeCounts[content.contentType] ?? 0) + 1;
      viewTypeCounts[content.viewType] = 
          (viewTypeCounts[content.viewType] ?? 0) + 1;
    }

    String topCategory = contentTypeCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
    String topCardType = viewTypeCounts.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    return {
      'totalViews': totalViews,
      'totalReach': totalReach,
      'totalLikes': totalLikes,
      // Could be calculated from actual data
      'topCategory': topCategory,
      'topCardType': topCardType,
    };
  }

  @override
  Widget build(BuildContext context) {
    final primary = Colors.green.shade700;
    
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        leading: const BackButton(color: Colors.black87),
        title:  Text(
          'Media Analytics'.tr,
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: FutureBuilder<List<MyContent>>(
        future: fetchContentList(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return _buildErrorState(context);
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return _buildEmptyState(context);
          }

          final contentList = snapshot.data!;
          final analytics = calculateAnalytics(contentList);

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Badges
                _buildTopBadges(analytics, primary),
                const SizedBox(height: 20),
                
                // Analytics Stats
                _buildAnalyticsStats(analytics, primary),
                const SizedBox(height: 24),
                
                // Content List Section
                _buildContentListSection(contentList, primary),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopBadges(Map<String, dynamic> analytics, Color primary) {
    return Row(
      children: [
        _TopBadge(
          title: 'Top Category Type',
          value: analytics['topCategory'],
          icon: Icons.campaign,
          primary: primary,
        ),
        const SizedBox(width: 12),
        _TopBadge(
          title: 'Top Card Type',
          value: analytics['topCardType'],
          icon: analytics['topCardType']?.toLowerCase() == 'reels'
              ? Icons.videocam
              : Icons.article,
          primary: primary,
        ),
      ],
    );
  }

  Widget _buildAnalyticsStats(Map<String, dynamic> analytics, Color primary) {
    return Column(
      children: [
        _StatCard(
          icon: Icons.visibility,
          value: _formatNumber(analytics['totalViews']),
          label: 'Total Views',
          primary: primary,
        ),
        const SizedBox(height: 12),
        _StatCard(
          icon: Icons.public,
          value: _formatNumber(analytics['totalReach']),
          label: 'Total Reach',
          primary: primary,
        ),
        const SizedBox(height: 12),
        _StatCard(
          icon: Icons.favorite,
          value: _formatNumber(analytics['totalLikes']),
          label: 'Total Likes',
          primary: primary,
        ),
        const SizedBox(height: 12),
        // _StatCard(
        //   icon: Icons.schedule,
        //   value: analytics['avgWatchTime'],
        //   label: 'Avg. Watch Time',
        //   primary: primary,
        // ),
      ],
    );
  }

  Widget _buildContentListSection(List<MyContent> contentList, Color primary) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
    Text(
          'Content List'.tr,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 16),
        ...contentList.map((content) => _ContentListItem(
          content: content,
          primary: primary,
        )).toList(),
      ],
    );
  }

  Widget _buildErrorState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
          const SizedBox(height: 16),
          Text('Error loading analytics'.tr,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ElevatedButton(
            onPressed: () {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (context) => const MediaAnalyticsPage()),
              );
            },
            child:  Text('Try Again'.tr),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.analytics_outlined, size: 64, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text('No analytics data available',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text('Create content to see your analytics'.tr,
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

class _TopBadge extends StatelessWidget {
  const _TopBadge({
    required this.title,
    required this.value,
    required this.icon,
    required this.primary,
    Key? key,
  }) : super(key: key);

  final String title;
  final String value;
  final IconData icon;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              title.tr,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),



            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    // color: primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: primary, size: 20),
                ),

            const SizedBox(width: 8),



                            Text(
              value.tr,
              style: TextStyle(
                color: primary,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
         
              ],
            ),

          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.primary,
    Key? key,
  }) : super(key: key);

  final IconData icon;
  final String value;
  final String label;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primary, size: 24),
        ),
        title: Text(
          value.tr,
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: primary,
            height: 1.2,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            label.tr,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _ContentListItem extends StatelessWidget {
  const _ContentListItem({
    required this.content,
    required this.primary,
    Key? key,
  }) : super(key: key);

  final MyContent content;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: content.imageUrl != null && content.imageUrl!.isNotEmpty
              ? CachedNetworkImage(
                  imageUrl: content.imageUrl!,
                  width: 56,
                  height: 56,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    width: 56,
                    height: 56,
                    color: Colors.grey.shade200,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                  errorWidget: (context, url, error) => Container(
                    width: 56,
                    height: 56,
                    color: Colors.grey.shade200,
                    child: Icon(
                      Icons.image_not_supported,
                      color: Colors.grey.shade400,
                      size: 24,
                    ),
                  ),
                )
              : Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: primary.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Icon(
                    content.viewType.toLowerCase() == 'reels'
                        ? Icons.videocam
                        : Icons.article,
                    color: primary,
                    size: 24,
                  ),
                ),
        ),
        title: Text(
          content.title.tr,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            'Card Type : ${content.viewType}'.tr,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        trailing: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Icon(
            Icons.play_arrow,
            color: primary,
            size: 20,
          ),
        ),
        onTap: () {
          // Navigate to detailed analytics for this content
          Get.to(()=> ContentAnalytics(content: content));

        },
      ),
    );
  }
}