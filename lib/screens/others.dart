import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
//import 'package:permission_handler/permission_handler.dart';
import 'package:geolocator/geolocator.dart';

class LandingScreens extends StatefulWidget {
  LandingScreens({Key? key}) : super(key: key);

  @override
  State<LandingScreens> createState() => _LandingScreensState();
}

class _LandingScreensState extends State<LandingScreens> {
  static final initialPosition = LatLng(16.055234818251268, 120.43894411892177);

  @override
  void initState() {
    super.initState(); 
    getCurrentLocation();
    loadMarks();
    
  }

  Set<Marker> markers = {
    Marker(
      markerId: MarkerId('01'),
      position: initialPosition,
      infoWindow: InfoWindow(
        title: "My Location",

      ),
    ),
  };

  // Check for permission of Location if not enabled
  Future <bool> checkServicePermission() async {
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
            content: Text('Location permission is denied. Please accept the permission to use our app.'),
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
  // End of Check Permission

  // Trigger Function
  void getCurrentLocation() async {
    if(!await checkServicePermission()){
      return;
    }
  }
  // End of Trigger Function
  void getCurrentLocations() async {
    if(!await checkServicePermission()){
      return;
    }
    Position position = await Geolocator.getCurrentPosition();
    mapController.animateCamera(CameraUpdate.newCameraPosition(CameraPosition(
      target: LatLng(position.latitude, position.longitude),
      zoom: 15,
    )));

  }

  late GoogleMapController mapController;

  void pinLocation (LatLng position){
    

    if(markers.contains(position)){
      print("Already in the markers list");
        
    }
    else{
        print("You must put it in th emarkers");
        // markers.add(Marker(
        // markerId: MarkerId('${position.latitude} ${position.longitude}'),
        // position: position,
        // infoWindow: InfoWindow(title: "Mye"),
      
        
      //   ),
      // );
      showDialog(
        context: context, 
        builder: (context) => AddPlaceDetails(position: position),
      );

      
    }
    // showDialog(
    //   context: context, 
    //   builder: (context) => AddPlaceDetails(position: position),
    // );
    CameraPosition cameraPosition = CameraPosition(
      target: position, zoom: 15
    );
    //markers.clear();
    // markers.add(Marker(
    //   markerId: MarkerId('${position.latitude} ${position.longitude}'),
    //   position: position,
    
      
    //   ),
    // );
    mapController.animateCamera(CameraUpdate.newCameraPosition(cameraPosition));
    setState(() {
      loadMarks();
    });
  }

  void loadMarks() async {
    try {
      // Fetch data from Firestore collection 'favePlace'
      QuerySnapshot querySnapshot = await FirebaseFirestore.instance.collection('favePlace').get();

      // Clear existing markers
      markers.clear();

      // Parse querySnapshot and populate markers
      querySnapshot.docs.forEach((doc) {
        // Extract position data from Firestore document
        dynamic position = doc['position'];
        if (position is GeoPoint) {
          LatLng markerPosition = LatLng(position.latitude, position.longitude);

          // Create marker and add it to the markers set
          markers.add(
            Marker(
              markerId: MarkerId(doc.id), // Use document ID as marker ID
              position: markerPosition,
              infoWindow: InfoWindow(
                title: doc['Name Place'] ?? 'Unknown Place', // Use 'Name Place' field if available, else use a default value
                snippet: doc['detail'] ?? '', // Use 'detail' field if available
              ),
            ),
          );
        } else {
          print('Invalid position data in Firestore document: $position');
        }
      });

      // Trigger a rebuild to update the map with new markers
      setState(() {});
    } catch (e) {
      print('Error loading markers: $e');
    }
  }



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Likert Maps"),
        actions: [
          IconButton(
            onPressed: (){}, 
            icon: Icon(Icons.menu_open),
          ),
        ],
      ),
      body: SafeArea(
        child: GoogleMap(
          myLocationButtonEnabled: true,
          myLocationEnabled: true,
          initialCameraPosition: CameraPosition(
            target: initialPosition,
            zoom: 15, 
          ),
          onMapCreated: (controller) {
            mapController = controller;
          },

          onTap: (position) {
            pinLocation(position);
          },
          markers: markers,


        ),
        
      ),
    );
  }
}


class AddPlaceDetails extends StatelessWidget {
  final LatLng position;

  const AddPlaceDetails({Key? key, required this.position}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    //String name = '';
    //String description = '';

    TextEditingController name = TextEditingController();
    TextEditingController details = TextEditingController();
    
    return AlertDialog(
      title: Text("Add Details"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          TextField(
            decoration: InputDecoration(labelText: 'Name'),
            controller: name,
          ),

          Gap(5),

          TextField(
            decoration: InputDecoration(labelText: 'Details'),
            controller: details,
          ),


        ],
      ),
      actions: [

        TextButton(
          onPressed: (){
            Navigator.of(context).pop();
          }, 
          child: Text("Close"),
        ),

        TextButton(
          onPressed: () async {
            await FirebaseFirestore.instance.collection('favePlace').add({
              'position': position.toString(),
              'Name Place': name.text,
              'detail': details.text,
              
            });

            Navigator.of(context).pop();
          }, 
          child: Text("Add"),
        ),
      ],
    );
  }
}
