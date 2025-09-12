import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pawfect_care/controllers/appointment_controller.dart';
// import 'package:pawfect_care/controllers/appointment_controller.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/controllers/pet_controller.dart';
import 'package:pawfect_care/views/auth/login.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:pawfect_care/views/pet_owner/pet_owner.dart';
import 'package:pawfect_care/views/shelter/shelter.dart';
import 'package:pawfect_care/views/vet/vet.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: "https://jqrumzcbctdfsgckwnyy.supabase.co",
    anonKey:
        "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImpxcnVtemNiY3RkZnNnY2t3bnl5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTc2Nzk2NDYsImV4cCI6MjA3MzI1NTY0Nn0.Cbm8XDmf4qqPmNkR8_wFrirz3bFkXWBF_qhms9DRl1k",
  );
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthController()),
        ChangeNotifierProvider(create: (context) => PetController()),
        ChangeNotifierProvider(create: (context) => AppointmentController()),
      ],

      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(375, 812),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MaterialApp(debugShowCheckedModeBanner: false, home: child);
      },
      child: AuthGate(),
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    var authController = Provider.of<AuthController>(context);
    if (authController.isInitializing) {
      return Scaffold(body: Center(child: CircularProgressIndicator()));
    } else if (authController.getUser == null) {
      return LoginPage();
    } else {
      if (authController.getUser!.role! == "Pet Owner") {
        return HomeScreen();
      } else if (authController.getUser!.role! == "Veterinarian") {
        return VetScreen();
      } else {
        return ShelterScreen();
      }
    }
  }
}
