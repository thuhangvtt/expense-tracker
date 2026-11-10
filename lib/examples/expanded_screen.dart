import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../widgets/app_typography.dart';
class ExpandedScreen extends StatelessWidget{
  const ExpandedScreen({super.key});
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body:SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(
              width: 50,
              height: 20,
              child: Text("1"),
            ),
            Expanded(
              child:(Text("Quần áo",style: AppTypography.h3)),
            ),
            Text("500.000"),
          ],
        ),
      ),
    );
  }
}