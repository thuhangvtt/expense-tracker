import 'package:expense_tracker/features/auth_test/domain/auth_controller.dart';
import 'package:expense_tracker/widgets/app_typography.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../widgets/app_color.dart';
class Register extends StatefulWidget{
  const Register({super.key});
  @override

  State<Register> createState() => _Register();
}
class _Register extends State<Register>{
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final AuthController _authController = Get.find<AuthController>();
  @override
  void initState(){
    super.initState();
  }
  @override
  void dispose(){
    super.dispose();
    _authController.dispose();
    _emailController.dispose();
    _nameController.dispose();
    _passController.dispose();
  }
  void _handleRegister(){
    if(_formKey.currentState!.validate()){
      _authController.register(_nameController.text, _emailController.text, _passController.text);
    }
  }
  @override
  Widget build(BuildContext context){
    return Scaffold(
      body: SafeArea(
         child: Form(
           key: _formKey,
           child: SingleChildScrollView(
             padding: EdgeInsets.symmetric(horizontal: 16),
             child: Column(

               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 const SizedBox(height: 40),
                 Center(
                   child: Text("Đăng ký", style: AppTypography.h1OnColor),
                 ),
                 const SizedBox(height: 32),
                 TextFormField(
                   controller: _nameController,
                   maxLength: 10,
                   autovalidateMode: AutovalidateMode.onUserInteraction,
                   decoration: InputDecoration(
                     labelText: 'Tên',
                     hintText: 'Nhập tên',
                     prefixIcon: Icon(Icons.person),
                     border: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(16),
                       borderSide: BorderSide(color: AppColor.textHint),
                     ),
                     focusedBorder: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(16),
                       borderSide: BorderSide(color: AppColor.textHint),
                     )
                   ),
                   validator: (v){
                     if(v == null || v.isEmpty){
                       return 'name_empty'.tr;
                     }
                     return null;
                   },
                 ),
                 const SizedBox(height: 16),
                 TextFormField(
                   controller: _emailController,
                   autovalidateMode: AutovalidateMode.onUserInteraction,
                   maxLength: 50,
                   decoration: InputDecoration(
                     labelText: 'Email',
                     hintText: 'Nhập email',
                     prefixIcon: Icon(Icons.email_outlined),
                     hintStyle: AppTypography.title,
                     border: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(16),
                       borderSide: BorderSide(color: AppColor.textHint),
                     ),
                     focusedBorder: OutlineInputBorder(
                       borderRadius: BorderRadius.circular(20),
                       borderSide: BorderSide(color: AppColor.primaryLight),
                     )
                   ),
                   validator: (v){
                     if(v == null || v.isEmpty){
                       return 'khong duoc de trong';
                     }
                     if(!GetUtils.isEmail(v)){
                       return 'loi';
                     }
                     return null;
                   },
                 ),
                 const SizedBox(height: 16),
                 Obx(() => TextFormField(
                   controller: _passController,
                   maxLength: 20,
                   autovalidateMode: AutovalidateMode.onUserInteraction,
                   obscureText: _authController.obscurePassword.value,
                   decoration: InputDecoration(
                     labelText: 'Mật khẩu',
                     hintText: 'Nhập mật khẩu',
                     prefixIcon: Icon(Icons.lock_outline),

                     suffixIcon: GestureDetector(
                       onTap: (){
                         _authController.obscurePassword.toggle();

                       },
                       child: Icon(_authController.obscurePassword.value ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                     ),
                     suffixIconColor: AppColor.textHint


                   ),
                   validator: (v){
                     if(v == null || v.isEmpty){
                       return 'khong duoc de trong';
                     }
                     if(v.length < 6){
                       return 'mat khau phai tren 6 ky tu';
                     }
                     return null;
                   },
                 ),
                 ),
                 const SizedBox(height: 32),
                 Obx(() => SizedBox(
                   height: 36,
                   width: double.infinity,

                   child: ElevatedButton(
                     style: ElevatedButton.styleFrom(
                       backgroundColor: AppColor.primaryLight,
                     ),

                       onPressed: _authController.isLoading.value ? null: _handleRegister,

                       child: _authController.isLoading.value ? SizedBox(
                         width: 20,
                         height: 20,
                         child: CircularProgressIndicator(
                           strokeWidth: 2,
                         ),
                       ) : const Text('Đăng ký', style: AppTypography.h1OnColor),
                   ),
                 ))


               ],
             ),
           ),
         ),
      ),
    );
  }
}