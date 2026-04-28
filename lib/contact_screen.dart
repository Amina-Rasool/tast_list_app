import 'package:flutter/material.dart';

class ContactScreen extends StatelessWidget {
  const ContactScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Contact Us"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Get in Touch",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 20),
            ListTile(
              leading: Icon(Icons.email, color: Colors.blueAccent),
              title: Text("Email"),
              subtitle: Text("support@example.com"),
            ),
            ListTile(
              leading: Icon(Icons.phone, color: Colors.blueAccent),
              title: Text("Phone"),
              subtitle: Text("+1 234 567 890"),
            ),
            ListTile(
              leading: Icon(Icons.location_on, color: Colors.blueAccent),
              title: Text("Address"),
              subtitle: Text("123 Flutter Street, Dart City"),
            ),
          ],
        ),
      ),
    );
  }
}
