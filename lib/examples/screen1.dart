import 'wrap_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'container_screen.dart';
import 'row_screen.dart';
import 'column_screen.dart';
import 'padding_screen.dart';
import 'expanded_screen.dart';
import 'sizedbox_screen.dart';
import 'listview_screen.dart';
import 'singlechildscrollview_screen.dart';
import 'divider_screen.dart';
import 'slider_screen.dart';
import 'tabbar_screen.dart';
import 'textformfield_screen.dart';
import 'checkbox_screen.dart';
import 'radio_screen.dart';
import 'dropdownbutton_screen.dart';
import 'bottomsheet_screen.dart';
import 'drawer_screen.dart';
import 'drawer2_screen.dart';
import 'textfield_screen.dart';
import 'circularprogressindicator_screen.dart';
import 'linearprogressindicator_screen.dart';
import 'animatedcontainer_screen.dart';
import 'snackbar_screen.dart';
class Screen1 extends StatelessWidget{
  const Screen1({super.key});
  @override
  Widget build (BuildContext context){
    return Scaffold(
      body: SafeArea(
          child: ListView(
            children: [
              SizedBox(height: 20),
              ElevatedButton(
                  onPressed: (){
                    Get.to(() => const ContainerScreen());
                  },
                  child: Text("Container")
              ),
              SizedBox(height: 20),
              ElevatedButton(
                  onPressed: (){
                    Get.to(() => const RowScreen());
                  },
                  child: Text("Row")
              ),
              SizedBox(height: 20),
              ElevatedButton(onPressed:(){Get.to(() => const ColumnScreen());}, child: Text ("Column")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const ExpandedScreen());}, child: Text("Expanded")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const PaddingScreen());}, child: Text("Padding")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const SizedBoxScreen());}, child: Text("SizedBox")),
              ElevatedButton(onPressed: (){Get.to(() => const ListViewScreen());}, child: Text("ListView")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const SingleChildScrollViewScreen());}, child: Text("SingleChildScrollView")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const WrapScreen());}, child: Text("Wrap")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const DividerScreen());}, child: Text("Divider")),
              ElevatedButton(onPressed: (){Get.to(() => const TextFieldScreen());}, child: Text("TextField")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const TextFormFieldScreen());}, child: Text("TextFormField")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const CheckBoxScreen());}, child: Text("CheckBox")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const RadioScreen());}, child: Text("Radio")),
              ElevatedButton(onPressed: (){Get.to(() => const SliderScreen());}, child: Text("Slider")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const DropdownButtonScreen());}, child: Text("DropdownButton")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const BottomSheetScreen());}, child: Text("ButtonSheet")),
              ElevatedButton(onPressed: (){Get.to(() => const DrawerScreen());}, child: Text("Drawer1")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const Drawer2Screen());}, child: Text("Drawer2")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const TabBarScreen());}, child: Text("TapBar")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const BottomSheetScreen());}, child: Text("SnackBar")),
              ElevatedButton(onPressed: (){Get.to(() => const LinearProgressIndicatorScreen());}, child: Text("LinearProgressIndicator")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const CircularProgressIndicatorScreen());}, child: Text("CircularProgressIndicator")),
              SizedBox(height: 20),
              ElevatedButton(onPressed: (){Get.to(() => const TabBarScreen());}, child: Text("")),

            ],
          )
      ),
    );
  }
}