import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
class SingleChildScrollViewScreen extends StatelessWidget{
  const SingleChildScrollViewScreen({super.key});
  Widget build(BuildContext context){

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextField(),
              TextField(),
              TextField(),
              ElevatedButton(onPressed: () {}, child: Text("Đăng nhập")),
            ],
          ),

        ),
      ),
    );
  }
}