import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
import 'package:get/get.dart';

class TabBarScreen extends StatelessWidget {
  const TabBarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back_ios),
          ),
          title: const Text("TabBar Demo"),

          bottom: const TabBar(
            labelColor: AppColor.success,

            tabs: [
              Tab(text: "Home"),
              Tab(text: "Profile"),
              Tab(text: "Setting"),
            ],
          ),
        ),

        body: const TabBarView(
          children: [
            Center(child: Text("Home Screen")),
            Center(child: Text("Profile Screen")),
            Center(child: Text("Setting Screen")),
          ],
        ),
      ),
    );
  }
}