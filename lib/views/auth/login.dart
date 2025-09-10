import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/helper/helper.dart';
import 'package:pawfect_care/helper/navigation.dart';

import 'package:pawfect_care/views/auth/register.dart';
import 'package:pawfect_care/views/pet_owner/pet_owner.dart';
import 'package:pawfect_care/views/shelter/shelter.dart';
import 'package:pawfect_care/views/vet/vet.dart';
import 'package:provider/provider.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  


  
  
  @override
  Widget build(BuildContext context) {

    var authController = Provider.of<AuthController>(context);




    return Scaffold(
      appBar: AppBar(
        title: Text("Login Page"),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          spacing: 15,
          children: [

            
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                hintText: "Enter Email"
              ),
            ),
            TextField(
              controller: passwordController,
              decoration: InputDecoration(
                hintText: "Enter Password"
              ),
            ),

            

            authController.isLoginLoading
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

                  if (
                    emailController.text.isEmpty || 
                    passwordController.text.isEmpty
                    
                  ) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("All the fields are required"))
                    );
                  }
                  else{

                    await authController.userLogin(

                      emailController.text, 
                      passwordController.text, 
                      
                    );

                    if (authController.getErrorMessage == null) {

                    if (authController.getUser!.role! =="Pet Owner") {
                              goToAndRemoveAll(context, PetOwnerScreen());
                    } else if (authController.getUser!.role! =="Veterinarian") {
                              goToAndRemoveAll(context, VetScreen());
                    } else {
                              goToAndRemoveAll(context, ShelterScreen());
                    }
                    }
                    else{
                      showMessage(context, authController.getErrorMessage!);
                    }

                  }


                }, 
                child: Text("Login")
              ),
            ),




            TextButton(
              onPressed: () {
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => RegisterPage(),),                       
                );
              },
              child: Text("don't have an account?"),
            )
            
        
          ],
        ),
      ),
    );
  }
}