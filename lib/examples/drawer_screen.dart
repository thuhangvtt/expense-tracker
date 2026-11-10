import 'package:get/get.dart';
import 'package:flutter/material.dart';
class DrawerScreen extends StatelessWidget{
  const DrawerScreen({super.key});
  Widget build (BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: const Text("Drawer"),
      ),
      drawer: Drawer(
        width: 200,
        child: ListView(
          children: [
            ListTile(
              leading: Icon(Icons.home),
              title: Text("Trang chu"),
              onTap: (){
              },
            ),
            ListTile(
              leading: Icon(Icons.analytics_outlined),
              title: Text("Phan tich"),
              onTap: (){
              },
            )
          ],
        ),
      ),
    );
  }
}