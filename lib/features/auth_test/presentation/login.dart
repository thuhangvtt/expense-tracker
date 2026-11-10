import 'package:expense_tracker/features/auth_test/domain/auth_controller.dart';
import 'package:expense_tracker/features/auth/presentation/forgot_password_screen.dart';
import 'package:expense_tracker/features/auth_test/presentation/register.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/app_color.dart';
import '../../../widgets/app_typography.dart';
class Login extends StatefulWidget{
  const Login({super.key});
  @override
  State<Login> createState()=> _LoginState();
}
class _LoginState extends State<Login>{
  final AuthController _authController = Get.find<AuthController>();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  @override
  void initState(){
    super.initState();

  }
  @override
  void dispose(){
    _authController.dispose();
    _emailController.dispose();
    _passController.dispose();
    super.dispose();
  }
  void _handleLogin(){
    if(_formKey.currentState!.validate()){
      _authController.login(_emailController.text, _passController.text);
    }
  }
  @override
  Widget build(BuildContext context){
    return Scaffold(
      backgroundColor: AppColor.primarySurface,
      body: SafeArea(
          child: Form(
            key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 28),
                child: Column(


                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 40),
                    const Text("Chào mừng bạn đã quay trở lại", style: AppTypography.bodyBoldOnColor,),
                    const SizedBox(height: 8),
                    Center(
                      child: const Text("Đăng nhập", style: AppTypography.h1),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      maxLength: 20,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: const InputDecoration(
                        hintText: "Nhập email",
                        labelText: "Email",
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (v){
                        if(v == null || v.trim().isEmpty){
                          return 'email_empty'.tr;
                        }
                        if(!GetUtils.isEmail(v.trim())){
                          return 'email_validate'.tr;
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 20),
                    Obx(() =>TextFormField(
                      controller: _passController,
                      keyboardType: TextInputType.visiblePassword,
                      obscureText: _authController.obscurePassword.value,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration:  InputDecoration(
                        labelText: "Mật khẩu",
                        hintText: 'Nhập mật khẩu',
                        prefixIcon: Icon(Icons.lock_outline),
                        suffixIcon: GestureDetector(
                          onTap: (){
                            _authController.obscurePassword.toggle();
                          },
                          child: Icon(
                            _authController.obscurePassword.value ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          ),
                        ),
                        errorStyle: AppTypography.captionError,
                        errorMaxLines: 2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColor.textHint),
                        ),
                        errorBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: AppColor.error),
                        )
                      ),
                      validator: (v){
                        if(v == null || v.isEmpty){
                          return 'pass_empty'.tr;
                        }
                        if(v.length < 6){
                          return 'pass_validate'.tr;
                        }
                        return null;
                      },
                    ),
                    ),
                    const SizedBox(height: 12),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () => Get.to(()=>ForgotPasswordScreen()),
                        child: const Text('Quên mật khẩu?', style: AppTypography.bodySmallBoldPrimary),
                      ),

                    ),
                    const SizedBox(height: 36),
                    Obx(()=> SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primaryLight,
                        ),
                          onPressed: _authController.isLoading.value ? null : _handleLogin,

                          child: _authController.isLoading.value ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                            ),
                          ) : const Text("Đăng nhập", style: AppTypography.bodySmallBoldPrimary)
                      ),
                    )),
                    const SizedBox(height: 16),
                    Center(
                      child: GestureDetector(
                        onTap: () => Get.to(()=> Register()),
                        child: RichText(
                            text: TextSpan(
                              text: 'Bạn chưa có tài khoản?',
                              style: AppTypography.bodySmall,
                              children:[
                                TextSpan(
                                  text: 'register_now'.tr,
                                  style: AppTypography.bodySmall,
                                )
                              ]
                            ),

                        ),
                      ),
                    )


                  ]
                ),
              )
          )
      ),
    );
  }
}