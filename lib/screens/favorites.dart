import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FavoritesScreen extends StatefulWidget {
  @override
  _FavoritesScreenState createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  FirebaseAuth _auth = FirebaseAuth.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Favorites'),
      ),
      body: Container
      (
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/panga.jpg'), // Replace with your image path
            fit: BoxFit.cover,
          ),
        ),
        child: FutureBuilder(
          future: _buildQuery(),
          builder: (context, AsyncSnapshot<QuerySnapshot> snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text('Error: ${snapshot.error}'));
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return Center(child: Text('No favorites yet.', style: TextStyle(color: Colors.white),));
            }
            return ListView.builder(
              itemCount: snapshot.data!.docs.length,
              itemBuilder: (context, index) {
                Map<String, dynamic> data = snapshot.data!.docs[index].data() as Map<String, dynamic>;
                return Card(
                  margin: EdgeInsets.all(8.0),
                  child: ListTile(
                    title: Text(data['name'] ?? 'Unknown'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => FavoriteDetailScreen(
                            name: data['name'] ?? 'Unknown',
                            details: data['details'] ?? '',
                          ),
                        ),
                      );
                    },
                    trailing: IconButton(
                      icon: Icon(Icons.delete), color: Colors.red,
                      onPressed: () {
                        _confirmDelete(context, snapshot.data!.docs[index].id);
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<QuerySnapshot> _buildQuery() async {
    User? user = _auth.currentUser;
    if (user != null) {
      return FirebaseFirestore.instance
          .collection('favoriteUser')
          .doc(user.uid)
          .collection('userFavorites')
          .get();
    } else {
      throw Exception('User is not logged in.');
    }
  }

  void _confirmDelete(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Confirm Deletion'),
          content: Text('Are you sure you want to delete this favorite?'),
          actions: <Widget>[
            TextButton(
              child: Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            TextButton(
              child: Text('Delete'),
              onPressed: () {
                _deleteFavorite(docId);
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  void _deleteFavorite(String docId) async {
    User? user = _auth.currentUser;
    if (user != null) {
      await FirebaseFirestore.instance
          .collection('favoriteUser')
          .doc(user.uid)
          .collection('userFavorites')
          .doc(docId)
          .delete();
      setState(() {});
    }
  }
}

class FavoriteDetailScreen extends StatelessWidget {
  final String name;
  final String details;

  FavoriteDetailScreen({required this.name, required this.details});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
      ),
      body: Stack(
        children: [
          Opacity(
            opacity: 0.2, // Adjust the opacity here
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage('assets/panga.jpg'), // Replace with your image path
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Center(
                  child: Text(
                    '',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 2, color: Colors.black),
                  ),
                ),
                Center(child: Card(child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Text(name, style: TextStyle(fontWeight: FontWeight.bold,fontSize: 25, color: Colors.black, )),
                ))),
                SizedBox(height: 20),
                Text(
                  'History',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.black),
                
                ),
               Text(
                  details,
                  style: TextStyle(fontSize: 18, color: Colors.black),
                  textAlign: TextAlign.justify, // Justify text alignment
                ),

              ],
            ),
          ),
        ],
      ),
    );
  }
}

