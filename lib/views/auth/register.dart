import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';

import 'package:provider/provider.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String selectedRole = '';


  List<String> roles = ["Pet Owner", "Veterinarian", "Animal Shelter"];
  
  @override
  Widget build(BuildContext context) {

    var authController = Provider.of<AuthController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Register Page"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 15,
          children: [

            TextField(
              controller: nameController,
              decoration: InputDecoration(
                hintText: "Enter name"
              ),
            ),
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: "Enter Email"
              ),
            ),

            TextField(
              controller: phoneController,
              decoration: InputDecoration(
                hintText: "Enter Phone"
              ),
            ),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(
                hintText: "Enter Password"
              ),
            ),

            DropdownButtonFormField(
              decoration: InputDecoration(
                hintText: "Select role"
              ),
              items: roles.map( (role)=> DropdownMenuItem(  value: role  , child: Text(role))).toList(), 

              onChanged: (value) {
                setState(() {
                  selectedRole = value!;
                });
                
              },
            ),

            authController.isRegisterLoading
            ? CircularProgressIndicator()
            : SizedBox(
              height: 50,
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueAccent,
                  foregroundColor: Colors.white
                ),
                onPressed: ()async{

                  await register(context, authController);


                }, 
                child: Text("Create Account")
              ),
            ),





            // already have account
            TextButton(
              onPressed: () {
                // Navigator.push(
                //         context, 
                //         MaterialPageRoute(builder: (context) => LoginPage(),), 
                        
                //       );
              },
              child: Text("Alrady have an account?"),
            )
            
        
          ],
        ),
      ),
    );
  }




  

  Future<void> register(BuildContext context, AuthController authController) async {
    
    if (
      nameController.text.isEmpty ||
      emailController.text.isEmpty || 
      passwordController.text.isEmpty ||
      selectedRole.isEmpty
    ) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("All the fields are required"))
      );
    }
    else{
    
      await authController.userRegister(
        nameController.text, 
        emailController.text, 
        phoneController.text,
        passwordController.text, 
        selectedRole
      );
    
      if (authController.getErrorMessage == null) {
    
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Account created"))
      );
        
      }
      else{
        ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(authController.getErrorMessage.toString()))
      );
      }
    
    }
  }
}