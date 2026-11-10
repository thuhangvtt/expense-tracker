import 'package:get/get.dart';
import 'package:flutter/material.dart';
class ListViewScreen extends StatelessWidget{
  const ListViewScreen({super.key});
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child:ListView.builder(

              shrinkWrap: true,// chiều cao list view = tổng chiều cao các item
            itemCount: 100,
              itemBuilder:(context, index){
                return ListTile(
                  title: Text("Item$index"),
                );
              }
          )
              //ListView.separated() khi muốn có dòng kẻ ở dưới giữa các item
      ),
    );
  }
}