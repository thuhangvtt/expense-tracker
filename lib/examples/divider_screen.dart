import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
class DividerScreen extends StatelessWidget{
  const DividerScreen({super.key});
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back, icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: Column(
            children: [
              Text("Ho ten"),
              Divider(
                color: AppColor.black,
                thickness: 2,
                height: 3,
                indent: 20,
                ///indent: căn lề trái
                ///endIndent: căn lề phải
              ),
              Text("Email"),
              Divider(
                color: AppColor.black,
                thickness: 2,
                height: 3,
                endIndent: 20,
              ),
              Text("So dien thoai"),
            ],
          )
      ),
    );
  }
}