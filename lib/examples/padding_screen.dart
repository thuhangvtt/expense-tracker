import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
class PaddingScreen extends StatelessWidget{
  const PaddingScreen({super.key});
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.all(20),
                child: Text("Padding1", style: AppTypography.logo),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(24, 32, 16, 8),
                child: Text("Padding2", style: AppTypography.logo),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: 16, horizontal: 32),
                child: Text("Padding3", style: AppTypography.logo),
              )
            ],
          )
      ),
    );
  }
}