import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
class ContainerScreen extends StatelessWidget{
  const ContainerScreen({super.key});
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: Center(
        child: Container(
          //kich thuoc
          width: 300,
          height: 300,
          //khoang cach
          padding: EdgeInsets.all(10),// ben trong
          margin: EdgeInsets.all(10),//ben ngoai
          decoration: BoxDecoration(
            color: Colors.pinkAccent.withOpacity(0.5),
            borderRadius: BorderRadius.circular(10),// độ bo tròn của hộp
            boxShadow: [
              BoxShadow(
                color: AppColor.black.withOpacity(0.15),
                blurRadius: 8, // mức độ sắc nét
                offset: Offset(0, 2) // đổ đổ bóng
              )
            ]
          ),
          alignment: Alignment.center,// căn chỉnh vị trí
          child: Text("Toi la Container",
            style: AppTypography.h2OnColor,
          ),
        ),
      ),

    );
  }
}