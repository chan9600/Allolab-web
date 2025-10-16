import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/ContentApi.dart';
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
  });

  static MyContent fromJson(Map<String, dynamic> json) {
    return MyContent(
      title: json["title"],
      description: json["description"],
      imageUrl: json["imageurl"],
      viewCount: json["viewCount"] ?? 0,
      likeCount: json["likeCount"] ?? 0,
      shareCount: json["shareCount"] ?? 0,
      createdAt: DateTime.parse(json["createdAt"]),
      viewType: json["viewType"],
      contentType: json["content_types"]["contentType"],
    );
  }
}

class ContentListPage extends StatelessWidget {
  const ContentListPage({Key? key}) : super(key: key);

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

  @override
  Widget build(BuildContext context) {
    final primary = Colors.green.shade700;
    
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title:  Text('My Content'.tr),
        elevation: 0.6,
      ),
      body: FutureBuilder<List<MyContent>>(
        future: fetchContentList(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.error_outline, size: 48, color: Colors.red.shade300),
                  const SizedBox(height: 16),
                  Text('Error loading content'.tr,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () {
                      // Refresh the page
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const ContentListPage()),
                      );
                    },
                    child: Text('Try Again'.tr),
                  ),
                ],
              ),
            );
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.article_outlined, size: 64, color: Colors.grey.shade400),
                  const SizedBox(height: 16),
                  Text('No content found'.tr,
                      style: Theme.of(context).textTheme.headlineSmall),
                  const SizedBox(height: 8),
                  Text('Create your first content to get started'.tr,
                      style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            );
          }

          final contentList = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: contentList.length,
            itemBuilder: (context, index) {
              return _buildContentCard(context, contentList[index], primary);
            },
          );
        },
      ),
    );
  }

  Widget _buildContentCard(BuildContext context, MyContent content, Color primary) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          // Navigate to content details page
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with image
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: content.imageUrl != null && content.imageUrl!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: content.imageUrl!,
                            width: 96,
                            height: 120,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) => Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.error),
                            ),
                          )
                        : Container(
                            width: 96,
                            height: 120,
                            color: Colors.grey.shade200,
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey.shade400,
                            ),
                          ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(0, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          content.title.tr,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          content.description.tr,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        // const SizedBox(height: 8),
                        // Text(
                        //   'View Details',
                        //   style: TextStyle(
                        //     fontSize: 12,
                        //     fontWeight: FontWeight.w500,
                        //     color: primary,
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // // Badges
            // Padding(
            //   padding: const EdgeInsets.symmetric(horizontal: 12),
            //   child: Row(
            //     children: [
            //       _Badge(
            //         title: 'Category Type',
            //         value: content.contentType,
            //         icon: Icons.campaign,
            //         primary: primary,
            //       ),
            //       const SizedBox(width: 12),
            //       _Badge(
            //         title: 'Content Type',
            //         value: content.viewType,
            //         icon: content.viewType.toLowerCase() == 'reels'
            //             ? Icons.movie_filter
            //             : Icons.article,
            //         primary: primary,
            //       ),
            //     ],
            //   ),
            // ),

            // Stats
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatItem(
                    icon: Icons.remove_red_eye,
                    value: content.viewCount.toString(),
                    label: 'Views',
                    primary: primary,
                  ),
                  _StatItem(
                    icon: Icons.favorite,
                    value: content.likeCount.toString(),
                    label: 'Likes',
                    primary: primary,
                  ),
                  _StatItem(
                    icon: Icons.share,
                    value: content.shareCount.toString(),
                    label: 'Shares',
                    primary: primary,
                  ),
                  _StatItem(
                    icon: Icons.access_time,
                    value: timeago.format(content.createdAt),
                    label: 'Posted',
                    primary: primary,
                  ),
                ],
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
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.symmetric(vertical: 12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            children: [
              Text(
                title.tr,
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
              const SizedBox(height: 8),
              Icon(icon, color: primary, size: 20),
              const SizedBox(height: 4),
              Text(
                value.tr,
                style: TextStyle(
                  color: primary,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  const _StatItem({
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
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.12),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: primary, size: 16),
        ),
        const SizedBox(height: 4),
        Text(
          value.tr,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: primary,
          ),
        ),
        Text(
          label.tr,
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }
}