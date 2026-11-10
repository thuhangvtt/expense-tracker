import 'package:flutter/material.dart';
class Drawer2Screen extends StatelessWidget {
  const Drawer2Screen({super.key});
  @override
  Widget build(BuildContext context) {
    final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
    return Scaffold(
      key: scaffoldKey,
      drawer: Drawer(
        child: ListView(
          children: const [
            ListTile(title: Text("Trang chủ")),
            ListTile(title: Text("Phân tích")),
          ],
        ),
      ),

      body: Center(
        child: ElevatedButton(
          onPressed: () {
            scaffoldKey.currentState!.openDrawer();
          },
          child: Icon(Icons.menu),
        ),
      ),
    );
  }
}