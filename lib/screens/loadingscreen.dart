import 'package:flutter/material.dart';
import 'package:tadeja_assignment7/screens/landingScreen.dart';
import 'package:tadeja_assignment7/screens/login.dart';

class SplashScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Image.asset(
            'assets/panga.jpg', // Replace this with your background image path
            fit: BoxFit.cover,
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 50.0), // Adjust the top padding as needed
                child: Container(
                  decoration: BoxDecoration(
                    boxShadow: [
                      BoxShadow(
                        color: Colors.white.withOpacity(0.5), // Adjust the color and opacity of the glow effect
                        spreadRadius: 5,
                        blurRadius: 10,
                        offset: Offset(0, 0), // Adjust the offset if needed
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/logo.png', // Replace this with your logo image path
                    width: 150, // Adjust the width as needed
                    height: 150, // Adjust the height as needed
                  ),
                ),
              ),
              SizedBox(height: 20), 
              Center(
                child: Column(
                  children: [
                    Text(
                      'Discover Pangasinan History', 
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white
                      ),
                    ),
                    
                  ],
                ),
              ),
              SizedBox(height: 20), // Add space between text and button
              ElevatedButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => loginScreen(),
                    ),
                  );
                },
                child: Text('Go to Main Screen', style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.black
                      ),),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
