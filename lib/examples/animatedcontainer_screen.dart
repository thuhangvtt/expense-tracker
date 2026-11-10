import 'package:flutter/material.dart';
import 'package:expense_tracker/widgets/app_color.dart';
import 'package:get/get.dart';
import '../features/auth/domain/auth_controller.dart';
class AnimatedContainerScreen extends StatelessWidget {
  const AnimatedContainerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AuthController controller = Get.find<AuthController>();
    return Scaffold(
      body: Center(
        child: Obx(
              () => GestureDetector(
                onTap: () {
                  controller.isSelected.value = !controller.isSelected.value;
                },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              width: controller.isSelected.value ? 120 : 80,
              height: controller.isSelected.value ? 120 : 80,
              decoration: BoxDecoration(
                color: controller.isSelected.value
                    ? AppColor.info
                    : AppColor.success,

                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ),
      )
    );
  }
}