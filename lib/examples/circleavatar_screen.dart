import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
class CircleavatarScreen extends StatelessWidget{
  const CircleavatarScreen({super.key});
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: CircleAvatar(
            radius: 40,//ban kinh
            backgroundColor: AppColor.info,
            foregroundColor: AppColor.success,// mau cua child
            ///backgroundImage: AssetImage(
            /// link anh
            ///),
            ///hoac
            ///backgroundImage: NetworkImage(
            ///imageURl,
            ///),
            //child nam giua avatar
            child: Icon(Icons.person),
          )
      ),
    );
  }
}