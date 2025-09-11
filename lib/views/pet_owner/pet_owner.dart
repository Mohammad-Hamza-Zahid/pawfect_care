import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/helper/helper.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/views/auth/login.dart';
import 'package:pawfect_care/views/pet_owner/add_appointment.dart';
import 'package:pawfect_care/views/pet_owner/add_pet_screen.dart';
import 'package:provider/provider.dart';

class PetOwnerScreen extends StatelessWidget {
  const PetOwnerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var authController = Provider.of<AuthController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Pet Owner"),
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
          ElevatedButton(
            onPressed: () {
              goTo(context, PetManagementScreen());
            },
            child: Text("add pet"),
          ),

          ElevatedButton(
            onPressed: () {
              goTo(context, AppointmentScreen());
            },
            child: Text("add Appointment"),
          ),
        ],
      ),
    );
  }
}
