import 'package:flutter/material.dart';
import 'package:pawfect_care/controllers/auth_controller.dart';
import 'package:pawfect_care/helper/helper.dart';
import 'package:pawfect_care/helper/navigation.dart';
import 'package:pawfect_care/views/auth/login.dart';
import 'package:provider/provider.dart';

class ShelterScreen extends StatelessWidget {
  const ShelterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    var authController = Provider.of<AuthController>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("Shelter"),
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
    );
  }
}