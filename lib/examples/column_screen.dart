import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
class ColumnScreen extends StatelessWidget{
  const ColumnScreen({super.key});
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: Center(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              height: 50,
              padding: EdgeInsets.all(10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.yellowAccent,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                      color: AppColor.black.withOpacity(0.3),
                      blurRadius: 8, // mức độ sắc nét
                      offset: Offset(0, 8) // đổ đổ bóng
                  )
                ]
              ),
              child: Text("Column 1", style: AppTypography.bodyOnColor,),
            ),
            SizedBox(height: 25),
            Container(
              width: double.infinity,
              height: 50,
              padding: EdgeInsets.all(10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: AppColor.success,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: AppColor.black.withOpacity(0.3),
                        blurRadius: 8, // mức độ sắc nét
                        offset: Offset(0, 8) // đổ đổ bóng
                    )
                  ]
              ),
              child: Text("Column 2", style: AppTypography.bodyOnColor,),
            ),
            Container(
              width: double.infinity,
              height: 50,
              padding: EdgeInsets.all(10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: AppColor.error,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: AppColor.black.withOpacity(0.3),
                        blurRadius: 8, // mức độ sắc nét
                        offset: Offset(0, 8) // đổ đổ bóng
                    )
                  ]
              ),
              child: Text("Column 3", style: AppTypography.bodyOnColor,),
            ),
            SizedBox(height: 25),
            Container(
              width: double.infinity,
              height: 50,
              padding: EdgeInsets.all(10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                  color: Colors.pinkAccent,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                        color: AppColor.black.withOpacity(0.3),
                        blurRadius: 8, // mức độ sắc nét
                        offset: Offset(0, 8) // đổ đổ bóng
                    )
                  ]
              ),
              child: Text("Column 4", style: AppTypography.bodyOnColor,),
            ),
          ],
        ),
      ),
    );
  }
}