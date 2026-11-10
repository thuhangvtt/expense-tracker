import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
class AlignScreen extends StatelessWidget{
  const AlignScreen({super.key});
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: Column(
            children: [
              Container(
                height: 50,
                width: 70,
                padding: EdgeInsets.all(10),
                alignment: Alignment.topLeft,
                color: Colors.yellowAccent,
                child: Text("Tren Trai", style: AppTypography.body),
              ),
              SizedBox(height: 30),
              Container(
                height: 50,
                width: 70,
                padding: EdgeInsets.all(10),
                alignment: Alignment.center,
                color: AppColor.success,
                child: Text("Trung tam", style: AppTypography.body),
              ),
              SizedBox(height: 30),
              Container(
                height: 50,
                width: 70,
                padding: EdgeInsets.all(10),
                alignment: Alignment.topRight,
                color: Colors.purpleAccent,
                child: Text("Duoi Phai", style: AppTypography.body),
              ),
              SizedBox(height: 30),
            ],
          )
      ),
    );
  }
}