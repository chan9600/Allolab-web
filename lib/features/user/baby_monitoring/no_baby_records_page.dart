
import 'package:flutter/material.dart';

Widget noBabyPage(BuildContext context, Function fetchBabyRecords) {
 

return     
    Scaffold(

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/General/baby.png',
              width: 150,
              height: 150,
            ),
            const SizedBox(height: 20),
            const Text(
              'No Baby Records Found',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Please add a baby record to get started.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
       
          ],
        ),
      ),
    );
  
  


}
