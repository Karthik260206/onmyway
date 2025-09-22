import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class LiveLocationPage extends StatefulWidget {
  final String userIdToTrack;

  const LiveLocationPage({super.key, required this.userIdToTrack});

  @override
  State<LiveLocationPage> createState() => _LiveLocationPageState();
}

class _LiveLocationPageState extends State<LiveLocationPage> {
  GoogleMapController? _mapController;
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _listenForLocationUpdates();
  }

  void _listenForLocationUpdates() {
    FirebaseFirestore.instance
        .collection('live_locations')
        .doc(widget.userIdToTrack)
        .snapshots()
        .listen((DocumentSnapshot snapshot) {
      if (snapshot.exists) {
        Map<String, dynamic> data = snapshot.data() as Map<String, dynamic>;
        // Check for missing keys before accessing
        if (data.containsKey('latitude') && data.containsKey('longitude')) {
          LatLng newPosition = LatLng(data['latitude'], data['longitude']);
          setState(() {
            _markers.clear();
            _markers.add(
              Marker(
                markerId: const MarkerId('live_user_marker'),
                position: newPosition,
                icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
              ),
            );
          });
          // Check if map controller is initialized before animating camera
          if (_mapController != null) {
            _mapController!.animateCamera(CameraUpdate.newLatLngZoom(newPosition, 16.0));
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Live Location", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF00A6FB),
      ),
      body: FutureBuilder(
        future: FirebaseFirestore.instance.collection('live_locations').doc(widget.userIdToTrack).get(),
        builder: (context, AsyncSnapshot<DocumentSnapshot> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text("An error occurred."));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("User is not sharing their location."));
          }
          Map<String, dynamic> data = snapshot.data!.data() as Map<String, dynamic>;

          // Check for initial data validity
          if (!data.containsKey('latitude') || !data.containsKey('longitude')) {
            return const Center(child: Text("User's location data is incomplete."));
          }

          LatLng initialLocation = LatLng(
            data['latitude'],
            data['longitude'],
          );

          return GoogleMap(
            onMapCreated: (controller) {
              _mapController = controller;
            },
            initialCameraPosition: CameraPosition(target: initialLocation, zoom: 16.0),
            markers: _markers,
          );
        },
      ),
    );
  }
}