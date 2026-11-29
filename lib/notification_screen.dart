import 'package:flutter/material.dart';

class MyNotificationScreen extends StatelessWidget {
  const MyNotificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Notifikasi Masuk")),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Icon(Icons.notifications_active),

          const SizedBox(height: 10),

          Text("Judul Notifikasi masuk"),

          const SizedBox(height: 7),

          Text("Isi Notifikasi Masuk"),

          const SizedBox(height: 7),

          Text("Pesan tambahanan"),
        ],
      ),
    );
  }
}
