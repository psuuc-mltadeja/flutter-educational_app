import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tadeja_assignment7/screens/manageScreen.dart';


class LandingScreens extends StatefulWidget {
  LandingScreens({Key? key}) : super(key: key);

  @override
  State<LandingScreens> createState() => _LandingScreensState();
}

class _LandingScreensState extends State<LandingScreens> {
  static final initialPosition = LatLng(15.9613, 120.4123); // Center of Pangasinan
  static final LatLngBounds pangasinanBounds = LatLngBounds(
    southwest: LatLng(15.5481, 119.6562), // Approximate southwest boundary of Pangasinan
    northeast: LatLng(16.3510, 120.9754), // Approximate northeast boundary of Pangasinan
  );

  late GoogleMapController mapController;

  late TextEditingController nameController;
  late TextEditingController detailsController;

  Set<Marker> markers = {};

  double currentZoomLevel = 10.0;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController();
    detailsController = TextEditingController();
    getCurrentLocations();
    loadMarks();
  }

  @override
  void dispose() {
    nameController.dispose();
    detailsController.dispose();
    super.dispose();
  }

  void getCurrentLocations() async {
    if (!await checkServicePermission()) {
      return;
    }
    Position position = await Geolocator.getCurrentPosition();
    mapController.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
      target: LatLng(position.latitude, position.longitude),
      zoom: 15,
    )));
  }

  Future<bool> checkServicePermission() async {
    bool isEnabled = await Geolocator.isLocationServiceEnabled();

    if (!isEnabled) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Location Service is disabled")));
      return false;
    }
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Location permission is denied. Please accept the permission to use map.'),
          ),
        );
      }
      return false;
    }
    if (permission == LocationPermission.deniedForever) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Location permission is permanently denied. Please change it in settings to continue.'),
        ),
      );
      return false;
    }
    return true;
  }

  Future<void> loadMarks() async {
    try {
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection('favePlace').get();

      markers.clear();

      querySnapshot.docs.forEach((doc) {
        dynamic position = doc['position'];

        if (position is GeoPoint) {
          LatLng markerPosition = LatLng(position.latitude, position.longitude);

          markers.add(
            Marker(
              markerId: MarkerId(doc.id),
              position: markerPosition,
              infoWindow: InfoWindow(
                title: doc['Name Place'] ?? 'Unknown Place',
                snippet: doc['detail'] ?? '',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => MarkerDetailsScreen(
                        name: doc['Name Place'] ?? 'Unknown Place',
                        details: doc['detail'] ?? '',
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        } else if (position is LatLng) {
          markers.add(
            Marker(
              markerId: MarkerId(doc.id),
              position: position,
              infoWindow: InfoWindow(
                title: doc['Name Place'] ?? 'Unknown Place',
                snippet: doc['detail'] ?? '',
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => MarkerDetailsScreen(
                        name: doc['Name Place'] ?? 'Unknown Place',
                        details: doc['detail'] ?? '',
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        } else {
          print('Invalid position data in Firestore document: $position');
        }
      });

      setState(() {});
    } catch (e) {
      print('Error loading markers: $e');
    }
  }

  void addPlace(LatLng position) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Place Details'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: 'Place Name'),
            ),
            Gap(10),
            TextField(
              controller: detailsController,
              decoration: InputDecoration(labelText: 'Place Details'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && detailsController.text.isNotEmpty) {
                await FirebaseFirestore.instance.collection('favePlace').add({
                  'position': GeoPoint(position.latitude, position.longitude),
                  'Name Place': nameController.text,
                  'detail': detailsController.text,
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Place details successfully added'),
                  ),
                );
                nameController.clear();
                detailsController.clear();
                Navigator.pop(context);
                loadMarks();
              }
            },
            child: Text('Add'),
          ),
        ],
      ),
    );
  }

  void zoomIn() {
    currentZoomLevel *= 1.1;
    mapController.animateCamera(CameraUpdate.zoomTo(currentZoomLevel));
  }

  void zoomOut() {
    currentZoomLevel *= 0.9;
    mapController.animateCamera(CameraUpdate.zoomTo(currentZoomLevel));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Favorite Places'),
        actions: [
          IconButton(
            onPressed: loadMarks,
            icon: Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).push(MaterialPageRoute(builder: (_) => ManageScreens())).then((value) {
                loadMarks();
              });
            },
            icon: Icon(Icons.menu),
          ),
        ],
      ),
      body: Stack(
        children: [
          GoogleMap(
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
            initialCameraPosition: CameraPosition(
              target: initialPosition,
              zoom: currentZoomLevel,
            ),
            onMapCreated: (controller) {
              mapController = controller;
              mapController.animateCamera(CameraUpdate.newLatLngBounds(pangasinanBounds, 0));
            },
            onTap: addPlace,
            markers: markers,
            cameraTargetBounds: CameraTargetBounds(pangasinanBounds),
            minMaxZoomPreference: MinMaxZoomPreference(8.0, 20.0),
          ),
          Positioned(
            bottom: 20,
            left: 20,
            child: Column(
              children: [
                FloatingActionButton(
                  onPressed: zoomIn,
                  child: Icon(Icons.zoom_in),
                  heroTag: 'zoomIn', // Unique tag
                ),
                SizedBox(height: 10),
                FloatingActionButton(
                  onPressed: zoomOut,
                  child: Icon(Icons.zoom_out),
                  heroTag: 'zoomOut', // Unique tag
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class MarkerDetailsScreen extends StatelessWidget {
  final String name;
  final String details;

  MarkerDetailsScreen({required this.name, required this.details});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Name: $name',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  'Details: $details',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
