import 'package:get/get.dart';
import 'package:flutter/material.dart';
class RadioScreen extends StatelessWidget{
  const RadioScreen({super.key});
  @override
  Widget build (BuildContext context){
    final selectedGender = "Nam".obs;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: Obx(
          ()=> Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              RadioListTile<String>(
                title: const Text("Nam"),
                value: "Nam",
                groupValue: selectedGender.value,
                onChanged: (value) {
                  selectedGender.value = value!;
                },
              ),

              RadioListTile<String>(
                title: const Text("Nữ"),
                value: "Nữ",
                groupValue: selectedGender.value,
                onChanged: (value) {
                  selectedGender.value = value ?? '';
                },
              ),

              RadioListTile<String>(
                title: const Text("Khác"),
                value: "Khác",
                groupValue: selectedGender.value,
                onChanged: (value) {
                  selectedGender.value = value!;
                },
              ),
            ],
          )
      ),
    );
  }
}