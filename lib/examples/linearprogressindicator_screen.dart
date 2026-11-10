import 'package:flutter/material.dart';
import '../features/auth/domain/auth_controller.dart';
import 'package:get/get.dart';
class LinearProgressIndicatorScreen extends StatelessWidget {
  const LinearProgressIndicatorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController authController = Get.find<AuthController>();

    return Scaffold(
      body: Center(
        child: Obx(
              () => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 250,
                child: LinearProgressIndicator(
                  value: authController.progress.value,
                ),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: () async {

                  authController.progress.value = 0;

                  for (double i = 0; i <= 1; i += 0.1) {

                    authController.progress.value = i;

                    await Future.delayed(
                      const Duration(milliseconds: 300),
                    );
                  }
                },
                child: const Text("Bắt đầu"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}