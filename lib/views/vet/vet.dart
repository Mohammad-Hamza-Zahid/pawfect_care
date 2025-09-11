import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/helper/helper.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/views/auth/login.dart';
import 'package:pawfect_care/views/vet/VetAvailabilityForm.dart';
import 'package:pawfect_care/views/vet/Vet_Appointment.dart';
import 'package:provider/provider.dart';

class VetScreen extends StatelessWidget {
  const VetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var authController = Provider.of<AuthController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Veterinarian"),
        actions: [
          IconButton(
            onPressed: () async {
              showLoading(context); 
              await authController.userLogout();

              if (authController.getErrorMessage != null) {
                hideLoading(context);
                showMessage(
                  context,
                  authController.getErrorMessage.toString(),
                  isError: true,
                );
              } else {
                hideLoading(context);
                goToAndRemoveAll(context, const LoginPage());
              }
            },

            icon: Icon(Icons.logout),
          ),
        ],
      ),
      body: Column(
        children: [
          TextButton(onPressed: (){
            goTo(context, VetAppointmenrt());
          }, child: Text("Go to Appoint Page")),
          Center(
            child: Text("Veteran"),
          ),
           TextButton(onPressed: (){
            goTo(context, VetAvailabilityForm());
          }, child: Text("Go to set Availibility Form")),
        ],
      ),
    );
  }
}