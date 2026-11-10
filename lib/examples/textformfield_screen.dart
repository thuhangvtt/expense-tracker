import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
class TextFormFieldScreen extends StatelessWidget{
  const TextFormFieldScreen({super.key});
  @override
  Widget build(BuildContext context){
    final _nameController = TextEditingController();
    final _emailController = TextEditingController();
    final _passwordController = TextEditingController();
    final _confirmPasswordController = TextEditingController();
    final _formKey = GlobalKey<FormState>();
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: () => Get.back(), icon: Icon(Icons.arrow_back_ios)),
      ),
      body: SafeArea(
          child: Form(
              key:_formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _emailController,
                    maxLength: 20,

                    decoration: InputDecoration(
                      labelText: "Email",
                      hintText: "Nhap email",
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: (value){
                      if(value!.isEmpty){
                        return "Khong duoc de trong";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: _nameController,
                    maxLength: 10,
                    decoration: InputDecoration(
                      labelText: "Ten",
                      hintText: "Nhap ten",
                      prefixIcon: Icon(Icons.drive_file_rename_outline),
                    ),
                    validator: (v){
                      if(v!.isEmpty){
                        return "Khong duoc de trong";
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    maxLength: 20,
                    obscureText: true,
                    keyboardType: TextInputType.visiblePassword,
                    decoration: InputDecoration(
                      labelText: "Mat khau",
                      hintText: "Nhap mat khau",
                      prefixIcon: Icon(Icons.password),
                    ),
                    validator: (v){
                      if(v!.isEmpty){
                        return "Khong duoc de trong";
                      }
                      return null;
                    },
                  ),
                  Spacer(),
                  ElevatedButton(onPressed: (){
                    if(_formKey.currentState!.validate()){
                      print("Dang nhap thanh cong");
                    }
                  },
                      child: Text("Dang Nhap")),
                ],
              )
          )
      ),
    );
  }
}