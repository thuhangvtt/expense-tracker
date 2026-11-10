import 'package:get/get.dart';
import 'package:flutter/material.dart';
class TextFieldScreen extends StatelessWidget{
  const TextFieldScreen({super.key});
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: TextField(
            maxLength: 20,
            decoration: InputDecoration(
              labelText: "Email",
              hintText: "Nhap email",
              prefixIcon: Icon(Icons.email_outlined),
            ),
            keyboardType: TextInputType.emailAddress,
          )
      ),

    );
  }
}