import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
class SizedBoxScreen extends StatelessWidget{
  const SizedBoxScreen({super.key});
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: SizedBox(
            width: 16,
            height: 32,
            child: Text("1", style: AppTypography.bodySmall,),
          ),
        //có thể dùng làm khoảng cách giữa các widget
      ),
    );
  }
}