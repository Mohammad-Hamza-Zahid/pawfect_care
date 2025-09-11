import 'package:flutter/material.dart';

class VetAppointmenrt extends StatelessWidget {
  const VetAppointmenrt({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Appoint Page for Vet"),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8,right:8 ),
            child: Card(
              elevation: 5,
              child: ListTile(
                title: Text("Name"),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Status :"),
                    Text("Reason : "),
                    Text("Date Time :"),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}