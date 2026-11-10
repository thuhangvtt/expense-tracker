import 'package:get/get.dart';
import 'package:flutter/material.dart';
class SnackBarScreen extends StatelessWidget{
  const SnackBarScreen({super.key});
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_ios),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            ElevatedButton(
                onPressed:()=>{
                  Get.snackbar(
                      "Thong bao",
                      "thanhcong1",
                    snackPosition: SnackPosition.BOTTOM,
                  )
                }, 
                child: Text("SnackBar1")),
            ElevatedButton(
                onPressed: ()=>{
                  Get.snackbar(
                      "Thong bao",
                      "thanhcong2",
                    snackPosition: SnackPosition.TOP,
                  )
                }, 
                child: Text("SnackBar2"))
          ],
        )
      )
    );
  }
}