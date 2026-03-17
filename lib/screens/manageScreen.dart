import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';

class ManageScreens extends StatefulWidget {
  const ManageScreens({Key? key}) : super(key: key);

  @override
  State<ManageScreens> createState() => _ManageScreensState();
}

class _ManageScreensState extends State<ManageScreens> {

  
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("My Favorite Places"),
        centerTitle: true,
      ),

      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('favePlace').snapshots(),
        builder: (context, AsyncSnapshot<QuerySnapshot> snapshot){
          if(snapshot.connectionState == ConnectionState.waiting){
            return Center(
              child: CircularProgressIndicator(),
            );
          }
          final places = snapshot.data!.docs;
          return ListView.builder(
            itemCount: places.length,
            itemBuilder: (context, index){
              final place = places[index];

              TextEditingController nameController = TextEditingController();
              TextEditingController detailsController = TextEditingController();

              nameController.text = place['Name Place'];
              detailsController.text = place['detail'];
              return Card(
                child: ListTile(
                  title: Text(place['Name Place']),
                  subtitle: Text(place['detail']),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        onPressed: () async {
                          showDialog(
                            context: context, 
                            builder: (context) => AlertDialog(
                              title: Text("Edit Place Details"),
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
                                    try {
                                      await FirebaseFirestore.instance.collection('favePlace').doc(place.id).update({
                                        'Name Place': nameController.text,
                                        'detail': detailsController.text,
                                      });
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Place details successfully updated'),
                                        ),
                                      );
                                      Navigator.pop(context);
                                    } catch (e) {
                                      print('Error updating place details: $e');
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('Failed to update place details. Please try again.'),
                                        ),
                                      );
                                    }
                                  },
                                  child: Text('Update'),
                                ),


                              ],
                            ), 
                          );
                        }, 
                        icon: Icon(Icons.edit), 
                      ),

                      IconButton(
                        onPressed: (){
                          showDialog(
                            context: context, 
                            builder: (context) => AlertDialog(
                              title: Text("Confirm Deletion"),
                              content: Text("Are you sure you want to delete (${place['Name Place']}) in your favorite place ?"),
                              actions: [
                                TextButton(
                                  onPressed: () async {
                                    //await FirebaseFirestore.instance.collection('favePlace').doc(place.id).update({'name': newName});
                                    
                                    Navigator.of(context).pop();
                                  }, 
                                  child: Text("Cancel"),
                                ),

                                TextButton(
                                  onPressed: () async {
                                    //print(place.id);
                                    await FirebaseFirestore.instance.collection('favePlace').doc(place.id).delete();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text("${place['Name Place']} is successfully deleted"),
                                      ),
                                    );
                                    Navigator.of(context).pop();

                                  }, 
                                  child: Text("Confirm"),
                                ),

                              ],
                            ),
                          );
                        }, 
                        icon: Icon(Icons.delete),
                      ),
                    ],
                  ),
                ),
              );
            }
          );
        }
      ),
    );
  }
}
