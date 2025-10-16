import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/utils.dart';



class SuggestedTopicsScreen extends StatelessWidget {

  Function fn;


  SuggestedTopicsScreen({required this.fn});

  final List<Map<String, String>> topics = [
    {
      'title': 'Pregnancy\nHealth Tips'.tr,
      'tag': 'Most Relevant'.tr,
      'image': 'https://images.pexels.com/photos/674010/pexels-photo-674010.jpeg?cs=srgb&dl=pexels-anjana-c-169994-674010.jpg&fm=jpg',
    },
    {
      'title': 'Baby Care'.tr,
      'tag': 'Most Recent'.tr,
      'image': 'https://images.pexels.com/photos/674010/pexels-photo-674010.jpeg?cs=srgb&dl=pexels-anjana-c-169994-674010.jpg&fm=jpg',
    },
  ];

  final List<String> options = [
    'Dealing with anxiety'.tr,
    'Postpartum Recovery'.tr,
    'Iron/Calcium'.tr,
  ];

@override
Widget build(BuildContext context) {
  final pageController = PageController(viewportFraction: 0.85);
  final Color primaryColor = Theme.of(context).primaryColor;

  return Expanded(
    child: Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

                      Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Get Started,".tr,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                   Text(
                    "How can I help you today ?".tr,
                    style: TextStyle(fontSize: 16, color: Colors.black87),
                  ),
                ],
              ),
            ),


          // Carousel Section
          SizedBox(
            height: 320,
            child: PageView.builder(
              padEnds: false,
              controller: pageController,

              itemCount: topics.length,
              itemBuilder: (context, index) {
                final topic = topics[index];
                return Padding(
                  padding: EdgeInsets.only(
                    left: index == 0 ? 0 : 12,
                    right: 12,
                  ),
                  child: GestureDetector(
                    onTap: () => fn(topic["title"]),
                    child: TopicCard(
                      title: topic['title']!,
                      tag: topic['tag']!,
                      imageUrl: topic['image']!,
                    ),
                  ),
                );
              },
            ),
          ),
          
          SizedBox(height: 24),

          // Horizontal Chips Section
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: options
                  .map(
                    (option) => GestureDetector(
                      onTap: () => fn(option),
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: Chip(
                          label: Text(
                            option.tr,
                            style: TextStyle(fontSize: 12, color: Colors.white),
                          ),
                          backgroundColor: primaryColor,
                          shape: StadiumBorder(),
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    ),
  );
}


}


class TopicCard extends StatelessWidget {
  final String title;
  final String tag;
  final String imageUrl;

  const TopicCard({
    required this.title,
    required this.tag,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 3 / 4,
      child: Container(
        margin: EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          image: DecorationImage(
            image: CachedNetworkImageProvider(imageUrl),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.3), BlendMode.darken),
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: 16,
              left: 16,
              child: GestureDetector(
                child: Container(
                
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(tag.tr, style: TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ),
            ),
            Positioned(
              bottom: 24,
              left: 16,
              child: Text(
                title.tr,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  height: 1.3,
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              right: 16,
              child: CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.black),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
