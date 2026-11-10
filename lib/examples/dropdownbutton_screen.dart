import 'package:get/get.dart';
import 'package:flutter/material.dart';
class DropdownButtonScreen extends StatelessWidget{
  const DropdownButtonScreen({super.key});
  @override
  Widget build(BuildContext context){
    final selectedFood = RxnString();
    final foods = ["Phở", "Bún chả", "Pizza", "Cơm rang", "Gà rán",];
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () =>Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: DropdownButton<String>(
            value: selectedFood.value,
              hint: Text("Chon mon an"),
              borderRadius: BorderRadius.circular(12),
              menuMaxHeight: 2,
              itemHeight: 2,
              items: foods.map((food) {
                return DropdownMenuItem(
                  value: food,
                  child: Text(food),
                );
              }).toList(),
              icon: Icon(Icons.arrow_drop_down_sharp),
              onChanged: (value){
              selectedFood.value = value!;
              })
      ),
    );
  }
}