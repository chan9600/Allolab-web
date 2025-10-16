

import 'package:flutter/material.dart';
import 'package:get/get.dart';

Widget buildStandardTile(
  String icon,
  String title,
  String? description,
  Function fn,
  BuildContext context,
) {
  return Card(
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
    margin: const EdgeInsets.only(bottom: 8),
    child: ListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),

      leading: Image.asset(
        "assets/$icon",
        width: 45,
      ),
      title: Text(
        title.tr,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 20,
        ),
      ),
      subtitle: description==null? null : Text(
        description.tr,
        style: const TextStyle(fontSize: 12),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios,
        size: 20,
      ),
      onTap: () => fn(),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      tileColor: Colors.white,
    ),
  );
}