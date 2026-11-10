import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
class SliderScreen extends StatelessWidget{
  const SliderScreen({super.key});
  @override
  Widget build(BuildContext context){
    final volume = 50.0.obs;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: Obx(
          ()=>Column(
            children: [
              Text("Slider"),
              Slider(
                  value: volume.value,
                  min: 0,
                  max: 100,
                  thumbColor: AppColor.success,
                  label: volume.value.round().toString(),
                  onChanged: (value){
                    volume.value = value;
                  }
              )
            ],
          )
      ),
    );
  }
}