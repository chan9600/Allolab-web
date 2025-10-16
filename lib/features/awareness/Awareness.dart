
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:savemom/api/requests/ContentApi.dart';
import 'package:savemom/controllers/config_controller.dart';
import 'package:savemom/features/awareness/StoryPlayer.dart';
import 'package:savemom/features/home/home.dart';
import 'package:savemom/features/newsfeed/news_feed_card.dart';

class Awareness extends StatefulWidget {
  const Awareness({super.key});

  @override
  State<Awareness> createState() => _AwarenessState();
}

class _AwarenessState extends State<Awareness> {
  late PageController _pageViewController;

  @override
  void initState() {
    super.initState();
    _pageViewController = PageController();
  }

  @override
  void dispose() {
    _pageViewController.dispose();
    super.dispose();
  }


  ConfigController controller = Get.find<ConfigController>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // extendBodyBehindAppBar: true, // This allows content to flow behind the app bar

      appBar: AppBar(
        backgroundColor: Colors.black,
        title: Text("Awareness".tr,style: TextStyle(color: Colors.white),),
      ),
 
      body:
      controller.awarenessId== null ?
      CircularProgressIndicator()
      :
       FutureBuilder<List<HomeContent>>(
        future: 
        Contentapi.getById(controller.awarenessId!.value),
        builder: (context, snapshot) {
          if (snapshot.hasData) {
            final datas = snapshot.data;

            final data = datas!.where((v) => v.videoUrl !=null).toList();


            if(data.isEmpty){


              return Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.video_library_outlined,
                    size: 48,
                    color: Colors.white.withOpacity(0.6),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Sorry No Awareness Post".tr,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          );



            }


            return Stack(
              children: [
                // PageView
                PageView.builder(
                  itemCount: data.length,
                  controller: _pageViewController,
                  scrollDirection: Axis.vertical, // Optional: Make it scroll vertically like TikTok
                  itemBuilder: (context, index) => GestureDetector(
                    onTap: () {
                      _pageViewController.nextPage(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.linear,
                      );
                    },
                    child: Storyplayer(
                      url: data[index].videoUrl ?? "",
                      title: data[index].title,
                      description: data[index].description,
                    ),
                  ),
                ),


                

                Positioned(
                  right: 10,
                  top: 0,
                  bottom: 0,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: List.generate(
                          data.length,
                          (index) => Container(
                            width: 4,
                            height: 20,
                            margin: const EdgeInsets.symmetric(vertical: 2),
                            decoration: BoxDecoration(
                              color: _pageViewController.positions.isNotEmpty &&
                                      _pageViewController.page?.round() == index
                                  ? Colors.white
                                  : Colors.white.withOpacity(0.5),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }
          return Container(
            color: Colors.black,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.video_library_outlined,
                    size: 48,
                    color: Colors.white.withOpacity(0.6),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Sorry No Awareness Post".tr,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 20,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}