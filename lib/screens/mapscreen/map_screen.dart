import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapScreen extends StatelessWidget {
  // College coordinates
  static const double _collegeLat = 10.882194040608974;
  static const double _collegeLng = 76.07815648403626;
  static const LatLng _collegeLocation = LatLng(_collegeLat, _collegeLng);

  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('College Location'),
        centerTitle: true,
      ),
      body: FlutterMap(
        options: const MapOptions(
          initialCenter: _collegeLocation,
          initialZoom: 16.0, // Street-level zoom
        ),
        children: [
          // OpenStreetMap tile layer — free, no API key needed
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.example.studentapp',
          ),

          // Marker at the college location
          MarkerLayer(
            markers: [
              Marker(
                point: _collegeLocation,
                width: 50,
                height: 50,
                child: const Icon(
                  Icons.location_pin,
                  color: Colors.red,
                  size: 50,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
