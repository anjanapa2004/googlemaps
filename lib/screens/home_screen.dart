import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:googlemap/services/location_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  StreamSubscription<Position>? positionStream;

  List<LatLng> routePoints = [];

  Polyline routePolyline = const Polyline(
    polylineId: PolylineId("route"),
    points: [],
    color: Colors.blue,
    width: 5,
  );
  void startTracking() {
    positionStream =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.high,
            distanceFilter: 5,
          ),
        ).listen((Position position) {
          LatLng newPosition = LatLng(position.latitude, position.longitude);

          currentPosition = newPosition;

          userMarker = Marker(
            markerId: const MarkerId("user"),
            position: newPosition,
          );

          routePoints.add(newPosition);

          routePolyline = Polyline(
            polylineId: const PolylineId("route"),
            points: routePoints,
            color: Colors.blue,
            width: 5,
          );

          mapController?.animateCamera(CameraUpdate.newLatLng(newPosition));

          setState(() {});
        });
  }

  void stopTracking() {
    positionStream?.cancel();
  }

  GoogleMapController? mapController;
  final LocationService locationService = LocationService();

  LatLng? currentPosition;
  Marker? userMarker;

  static const CameraPosition initialPosition = CameraPosition(
    target: LatLng(20.5937, 78.9629),
    zoom: 5,
  );

  Future<void> loadLocation() async {
    bool permission = await locationService.requestPermission();
    if (!permission) return;

    Position position = await locationService.getCurrentLocation();

    currentPosition = LatLng(position.latitude, position.longitude);

    userMarker = Marker(
      markerId: const MarkerId("user"),
      position: currentPosition!,
    );

    mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(currentPosition!, 16),
    );

    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Location Tracker')),
      body: GoogleMap(
        initialCameraPosition: initialPosition,
        markers: userMarker != null ? {userMarker!} : {},
        polylines: {routePolyline},
        onMapCreated: (controller) {
          mapController = controller;
          loadLocation();
        },
      ),
      floatingActionButton: Column(
  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
  children: [

    FloatingActionButton(
      onPressed: startTracking,
      child: const Icon(Icons.play_arrow),
    ),

    const SizedBox(height: 10),

    FloatingActionButton(
      
      onPressed: stopTracking,
      child: const Icon(Icons.stop),
    ),
  ],
),
    );
  }
}
