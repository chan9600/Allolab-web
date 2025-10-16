import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:savemom/features/analytics/contentAnalysis.dart';
import 'package:timeago/timeago.dart' as timeago;


class ContentAnalytics extends StatelessWidget {
  final MyContent content;
  
  const ContentAnalytics({
    required this.content,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final primary = Colors.green.shade700;

    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        leading: const BackButton(color: Colors.black87),
        title: Text(
          _truncateTitle(content.title).tr,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Content Preview Header
            _buildContentPreview(primary,context),
            const SizedBox(height: 24),

            // Category and Card Type Badges
            _buildBadges(primary),
            const SizedBox(height: 20),

            // Analytics Stats
            _buildAnalyticsStats(primary),
            const SizedBox(height: 24),

            
          ],
        ),
      ),
    );
  }

  Widget _buildContentPreview(Color primary, BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Content Image/Video Preview
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              alignment: Alignment.center,
              children: [
                content.imageUrl != null && content.imageUrl!.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: content.imageUrl!,
                        width: 100,
                        height: 130,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          width: 100,
                          height: 130,
                          color: Colors.grey.shade200,
                          child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: 100,
                          height: 130,
                          decoration: BoxDecoration(
                            color: primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey.shade400,
                            size: 32,
                          ),
                        ),
                      )
                    : Container(
                        width: 100,
                        height: 130,
                        decoration: BoxDecoration(
                          color: primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          content.viewType.toLowerCase() == 'reels'
                              ? Icons.videocam
                              : Icons.article,
                          color: primary,
                          size: 32,
                        ),
                      ),
                if (content.viewType.toLowerCase() == 'reels')
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    padding: const EdgeInsets.all(8),
                    child: const Icon(
                      Icons.play_arrow,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          
          // Content Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  content.title.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                    height: 1.3,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Text(
                  content.description.tr,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade700,
                    height: 1.4,
                  ),
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                InkWell(
                  onTap: () {
                    _showFullDescription(context);
                  },
                  child: Text(
                    'Read More'.tr,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: primary,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Posted ${timeago.format(content.createdAt)}'.tr,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBadges(Color primary) {
    return Row(
      children: [
        _Badge(
          title: 'Category Type',
          value: content.contentType,
          icon: Icons.campaign,
          primary: primary,
        ),
        const SizedBox(width: 12),
        _Badge(
          title: 'Card Type',
          value: content.viewType,
          icon: content.viewType.toLowerCase() == 'reels'
              ? Icons.videocam
              : Icons.article,
          primary: primary,
        ),
      ],
    );
  }

  Widget _buildAnalyticsStats(Color primary) {
    return Column(
      children: [
        _StatCard(
          icon: Icons.visibility,
          value: _formatNumber(content.viewCount),
          label: 'Views',
          primary: primary,
        ),
        const SizedBox(height: 12),
        // _StatCard(
        //   icon: Icons.public,
        //   value: _formatNumber(content.reachCount),
        //   label: 'Reach',
        //   primary: primary,
        // ),
        // const SizedBox(height: 12),
        _StatCard(
          icon: Icons.favorite,
          value: _formatNumber(content.likeCount),
          label: 'Likes',
          primary: primary,
        ),
        // const SizedBox(height: 12),
        // _StatCard(
        //   icon: Icons.share,
        //   value: _formatNumber(content.shareCount),
        //   label: 'Shares',
        //   primary: primary,
        // ),
        // const SizedBox(height: 12),
        // _StatCard(
        //   icon: Icons.schedule,
        //   value: _calculateAvgWatchTime(),
        //   label: 'Avg. Watch Time',
        //   primary: primary,
        // ),
      ],
    );
  }

  Widget _buildAdditionalInfo(Color primary) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Text(
          //   'Performance Insights',
          //   style: TextStyle(
          //     fontSize: 18,
          //     fontWeight: FontWeight.w700,
          //     color: Colors.black87,
          //   ),
          // ),
          // const SizedBox(height: 16),
          // _InsightItem(
          //   icon: Icons.trending_up,
          //   title: 'Engagement Rate',
          //   value: '${_calculateEngagementRate()}%',
          //   description: 'Based on likes and shares vs views',
          //   primary: primary,
          // ),
          // const SizedBox(height: 12),
          // _InsightItem(
          //   icon: Icons.people,
          //   title: 'Audience Reach',
          //   value: '${((content.reachCount / content.viewCount) * 100).toStringAsFixed(0)}%',
          //   description: 'Unique viewers vs total views',
          //   primary: primary,
          // ),
          // const SizedBox(height: 12),
          // _InsightItem(
          //   icon: Icons.calendar_today,
          //   title: 'Content Age',
          //   value: '${DateTime.now().difference(content.createdAt).inDays} days',
          //   description: 'Time since publication',
          //   primary: primary,
          // ),
       
       
        ],
      ),
    );
  }

  // Helper Methods
  String _truncateTitle(String title) {
    if (title.length <= 25) return title;
    return '${title.substring(0, 25)}...';
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }

  String _calculateAvgWatchTime() {
    // Calculate based on content type
    if (content.viewType.toLowerCase() == 'reels') {
      int baseTime = 15 + (content.likeCount ~/ 100);
      return '${baseTime}s';
    } else {
      int baseTime = 45 + (content.likeCount ~/ 50);
      return '${baseTime}s';
    }
  }

  double _calculateEngagementRate() {
    if (content.viewCount == 0) return 0.0;
    double engagements = (content.likeCount + content.shareCount).toDouble();
    return (engagements / content.viewCount * 100);
  }

  void _showFullDescription(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              content.title.tr,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: SingleChildScrollView(
                child: Text(
                  content.description.tr,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({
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
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 2,
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            Text(
              title.tr,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: primary.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: primary, size: 22),
            ),
            const SizedBox(height: 10),
            Text(
              value.tr,
              style: TextStyle(
                color: primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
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
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(12),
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
          padding: const EdgeInsets.only(top: 6),
          child: Text(
            label.tr,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _InsightItem extends StatelessWidget {
  const _InsightItem({
    required this.icon,
    required this.title,
    required this.value,
    required this.description,
    required this.primary,
    Key? key,
  }) : super(key: key);

  final IconData icon;
  final String title;
  final String value;
  final String description;
  final Color primary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: primary, size: 20),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title.tr,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    value.tr,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                description.tr,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}