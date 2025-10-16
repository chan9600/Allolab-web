

 import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:savemom/Config/Colors.dart';

 final defaultImagePath = "assets/user1.png";

AssetImage getDefaultUserImageProvider () {

  return AssetImage(defaultImagePath,);
 }


 Image getDefaultUserImage ([double? width = 40]){

  return Image.asset(
    width: width, 
    defaultImagePath);
 }


   CircleAvatar renderUserImage ([String? imageurl,double? width = 40]){


return CircleAvatar(
  radius: width ?? 24.0, // default to 24 if null
  backgroundColor: Colors.transparent,
  child: ClipOval(
    child: CachedNetworkImage(
      imageUrl: imageurl ?? "",
      width: (width ?? 24.0) * 2,
      height: (width ?? 24.0) * 2,
      fit: BoxFit.cover,
      errorWidget: (context, url, error) {
        return Container(
          width: (width ?? 24.0) * 2,
          height: (width ?? 24.0) * 2,
          color: getPrimaryColor(context),
          child: Image.asset(
          defaultImagePath,
          fit: BoxFit.cover,

           ),
        );
      },

    ),
  ),
);



    

  return CircleAvatar(
  
    radius: width,
    backgroundImage: 
    imageurl == null || imageurl.isEmpty ?
    getDefaultUserImageProvider() :
        CachedNetworkImageProvider(imageurl,) 
  );
 }