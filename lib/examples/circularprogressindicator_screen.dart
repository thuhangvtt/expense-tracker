import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../features/auth/domain/auth_controller.dart';
class CircularProgressIndicatorScreen extends StatelessWidget {
  const CircularProgressIndicatorScreen({super.key});
  @override
  Widget build(BuildContext context){
    final AuthController authController = Get.find<AuthController>();
    return Scaffold(
      body: Center(
        child: Obx(() {
          if (authController.isLoading.value) {
            return const CircularProgressIndicator();
          }
          return ElevatedButton(
            onPressed: () async {
              authController.isLoading.value = true;
              await Future.delayed(
                const Duration(seconds: 3),
              );
              authController.isLoading.value = false;
            },
            child: const Text("Loading"),
          );
        }),
      ),
    );
  }
}