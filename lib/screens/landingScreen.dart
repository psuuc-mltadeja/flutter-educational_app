import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:gap/gap.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:tadeja_assignment7/screens/favorites.dart';
import 'package:tadeja_assignment7/screens/info.dart';
import 'package:tadeja_assignment7/screens/login.dart';

class LandingScreens extends StatefulWidget {
  LandingScreens({Key? key}) : super(key: key);

  @override
  State<LandingScreens> createState() => _LandingScreensState();
}

class _LandingScreensState extends State<LandingScreens> {
  static final pangasinanPosition = LatLng(15.9582, 120.3660); // Coordinates of Pangasinan
  late GoogleMapController mapController;

  late TextEditingController nameController;
  late TextEditingController detailsController;

  Set<Marker> markers = {};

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

  // Load markers from Firebase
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
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => MarkerDetailsScreen(
                        name: doc['Name Place'] ?? 'Unknown Place',
                        details: doc['detail'] ?? '',
                        latitude: markerPosition.latitude,
                        longitude: markerPosition.longitude,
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

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => loginScreen()));
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error logging out: $e'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text('Discover History'),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/logo.png'), // Replace with your image path
                  fit: BoxFit.cover,
                ),
              ),
              child: Text(
                'Menu',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                ),
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.favorite, color: Colors.orange,),
                title: Text('Favorites'),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => FavoritesScreen()));
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.info, color: Colors.black,),
                title: Text('About Us'),
                onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => AboutUsScreen()));
                },
              ),
            ),
            Card(
              child: ListTile(
                leading: Icon(Icons.logout, color: Colors.red,),
                title: Text('Logout'),
                onTap: _logout,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: NeverScrollableScrollPhysics(),
        child: SizedBox(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height,
          child: GoogleMap(
            myLocationButtonEnabled: true,
            myLocationEnabled: true,
            initialCameraPosition: CameraPosition(
              target: pangasinanPosition,
              zoom: 10,
            ),
            onMapCreated: (controller) {
              mapController = controller;
            },
            markers: markers,
          ),
        ),
      ),
    );
  }
}

class MarkerDetailsScreen extends StatefulWidget {
  final String name;
  final String details;
  final double latitude;
  final double longitude;

  MarkerDetailsScreen({required this.name, required this.details, required this.latitude, required this.longitude});

  @override
  _MarkerDetailsScreenState createState() => _MarkerDetailsScreenState();
}

class _MarkerDetailsScreenState extends State<MarkerDetailsScreen> {
 late String weather = ''; // Initialize with an empty string

  @override
  void initState() {
    super.initState();
    fetchWeather();
  }

  Future<void> fetchWeather() async {
    final apiKey = '810e836d23f81b3cd9ef8c42d049eea3';
    final url = 'https://api.openweathermap.org/data/2.5/weather?lat=${widget.latitude}&lon=${widget.longitude}&appid=$apiKey';
  try {
    final response = await http.get(Uri.parse(url));
    final decodedResponse = json.decode(response.body);

    final double tempKelvin = decodedResponse['main']['temp'];
    final double tempCelsius = tempKelvin - 273.15; // Conversion from Kelvin to Celsius

   setState(() {
  String weatherDescription = decodedResponse['weather'][0]['description'];
  String temperature = '${tempCelsius.toStringAsFixed(2)} °C';

  weather = '$weatherDescription\nTemperature: $temperature';
});
  } catch (error) {
    print('Error fetching weather data: $error');
  }
}

  Future<void> addToFavorites() async {
    try {
      final userId = FirebaseAuth.instance.currentUser!.uid;
      CollectionReference favoritesCollection = FirebaseFirestore.instance.collection('favoriteUser');

      String favoriteId = FirebaseFirestore.instance.collection('favoriteUser').doc().id;

      await favoritesCollection.doc(userId).collection('userFavorites').doc(favoriteId).set({
        'name': widget.name,
        'details': widget.details,
        'timestamp': FieldValue.serverTimestamp(),
      });

      print('Added to favorites for user with ID: $userId');
    } catch (error) {
      print('Error adding to favorites: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        actions: [
          IconButton(
            icon: Icon(Icons.favorite, color: Colors.red,),
            onPressed: () async {
              await addToFavorites();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Added to favorites!')),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/panga.jpg'), // Replace with your image path
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.2), BlendMode.dstATop),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  if (weather != null)
                  Center(
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Text(
                          'Current Weather Condition: $weather',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ),
               Center(
                 child: Card(
                   child: Padding(
                     padding: const EdgeInsets.all(8.0),
                     child: Text(
                        'History',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black),
                      
                      ),
                   ),
                 ),
               ),
                Text(
                  '${widget.name}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 10),
                Text(
                  '${widget.details}',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.justify,
                ),
                SizedBox(height: 20),
              
                  
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class AboutUsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('About Us'),
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/panga.jpg'), // Replace with your image path
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.2), BlendMode.dstATop),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'About Us',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ),
                SizedBox(height: 16,),
                Center(child: Text("GeoEdu" ,style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),)),

                SizedBox(height: 16),
                Text(
                  'GeoEdu is an innovative educational app that leverages geolocation technology to deliver immersive learning experiences. By combining lessons and historical information GeoEdu offers users a comprehensive understanding of their surrounding specifically Pangasinan',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.justify,
                ),
SizedBox(height: 10,),
    Center(child: Text("Pangasinan ang Galing!" ,style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),)),
                Text(
                  'Pangasinan is a province located on the western area of the island of Luzon in the Philippines. It is bordered by the provinces of La Union and Benguet to the north, Nueva Ecija and Tarlac to the east, Zambales and Tarlac to the south, and the South China Sea to the west. Pangasinan is known for its rich history, diverse culture, and scenic attractions, including beaches, waterfalls, and historical sites. The capital of Pangasinan is Lingayen, and its language is Pangasinan, although Filipino and English are also widely spoken.',
                  style: TextStyle(fontSize: 18),
                  textAlign: TextAlign.justify,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
