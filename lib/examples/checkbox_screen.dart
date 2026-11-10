import 'package:get/get.dart';
import 'package:flutter/material.dart';
class CheckBoxScreen extends StatelessWidget{
  const CheckBoxScreen({super.key});
  @override
  Widget build (BuildContext context){
    final isChecked = false.obs;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: ()=>Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: Obx(
        () => Row(
      children: [
        Checkbox(
          value: isChecked.value,
          onChanged: (value) {
            isChecked.value = value!;
          },
        ),
        const Text("Toi la check box"),
      ],
    ),),
    );
  }
}