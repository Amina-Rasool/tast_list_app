import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart'; // Is ke liye pubspec.yaml mein flutter_map hona chahiye

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Map Screen"),
        backgroundColor: Colors.blue,
      ),
      body: FlutterMap(
        options: MapOptions( // Yahan se 'const' hata diya hai
          initialCenter: LatLng(31.5204, 74.3587), // L aur N capital
          initialZoom: 13.0,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.task_list_app',
          ),
        ],
      ),
    );
  }
}