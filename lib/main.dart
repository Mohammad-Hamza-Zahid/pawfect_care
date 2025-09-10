import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/views/auth/login.dart';
import 'package:pawfect_care/views/auth/register.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:pawfect_care/views/pet_owner/pet_owner.dart';
import 'package:pawfect_care/views/shelter/shelter.dart';
import 'package:pawfect_care/views/vet/vet.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';


void main()async{
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => AuthController(),
      child: MyApp(),
    )
  );
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthGate(),
    );
  }
}






class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    var authController = Provider.of<AuthController>(context);
    if(authController.isInitializing){
      return Scaffold(body: Center(child: CircularProgressIndicator(),),);
    }
    else if (authController.getUser == null) {
      return LoginPage();
    } else {

      if (authController.getUser!.role!.toLowerCase() == "Pet Owner") {
        return PetOwnerScreen();
      } 
      else if(authController.getUser!.role!.toLowerCase() == "Veterinarian"){
        return VetScreen();
      }
      else {
        return ShelterScreen();
      }
      
    }

  }
}