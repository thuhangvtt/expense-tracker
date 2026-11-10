import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
class BottomSheetScreen extends StatelessWidget{
  const BottomSheetScreen({super.key});
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: ()=>Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: ElevatedButton(
              onPressed: ()=>Get.bottomSheet(
                barrierColor: AppColor.black.withValues(alpha:0.15),
                Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.pink.withValues(alpha: .3),
                    borderRadius: BorderRadius.vertical(),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        leading: Icon(Icons.camera_alt),
                        title: Text("Chup anh"),
                        trailing: Icon(Icons.navigate_next),
                        onTap: (){

                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.image),
                        title: Text("Chon tu thu vien"),
                        trailing: Icon(Icons.navigate_next),
                        onTap: (){

                        },
                      ),
                      ListTile(
                        leading: Icon(Icons.eighteen_mp),
                        title: Text("Khac"),
                        trailing: Icon(Icons.navigate_next),
                        onTap: (){

                        },
                      ),
                    ],

                  ),
                )
              ),
              child: const Text("Cham", style: AppTypography.logo)),
      ),
    );
  }
}