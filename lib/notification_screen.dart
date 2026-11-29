import 'package:flutter/material.dart';

class MyNotificationScreen extends StatelessWidget {
  const MyNotificationScreen({super.key, required this.data});

  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    final extraData = Map<String, dynamic>.from(data)
      ..remove("title")
      ..remove("body");

    return Scaffold(
      appBar: AppBar(title: const Text("Notifikasi Masuk")),
      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          Icon(Icons.notifications_active, size: 70),

          const SizedBox(height: 10),

          Text(data["title"]?.toString() ?? "Tidak ada judul pesan"),

          const SizedBox(height: 7),

          Text(data["body"]?.toString() ?? "Isi pesan tidak ada"),

          const Divider(),

          Text("Data Tambahan (data payload):"),

          const SizedBox(height: 7),

          if (extraData.isEmpty) const Text("Tidak ada data tambahan"),
          ...extraData.entries.map(
            (e) => Card(
              child: ListTile(
                title: Text(e.key),
                subtitle: Text(e.value.toString()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
