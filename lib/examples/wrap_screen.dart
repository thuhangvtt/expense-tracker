import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
class WrapScreen extends StatelessWidget{
  const WrapScreen({super.key});
  @override
  Widget build (BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: Wrap(
            spacing: 5,
            runSpacing: 20,
            children: [
              Text("toi la wrap 1", style: AppTypography.logo),
              Text("Toi la wrap 2", style: AppTypography.logoOnColor),
              Text("toi la wrap 3", style: AppTypography.logo),
            ],
          )
      ),
    );
  }
}