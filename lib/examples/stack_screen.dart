import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
class StackScreen extends StatelessWidget{
  const StackScreen({super.key});
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: Stack(
            children: [
              Container(
                width: 200,
                height: 200,
                color: AppColor.error,
              ),
              Positioned(
                top: 50,
                left: 50,
                child: Container(
                  width: 100,
                  height: 100,
                  color: AppColor.info,
              ),
              ),
            ],
          )
      ),
    );
  }

}