import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
class RowScreen extends StatelessWidget{
  const RowScreen({super.key});
  @override
  Widget build (BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed:() => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: Center(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              width: 100,
              height: 100,

              padding: EdgeInsets.all(5),
              margin: EdgeInsets.all(5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.lightBlueAccent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text("1"),
            ),

            Container(
              width: 100,
              height: 100,
              padding: EdgeInsets.all(5),
              margin: EdgeInsets.all(5),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AppColor.success,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text("3"),
            )
          ],
        ),
      ),
    );
  }
}