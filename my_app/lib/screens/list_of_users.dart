import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:my_app/core/constant/appcolor.dart';
import 'package:my_app/model/usermodel.dart';
import 'package:my_app/screens/drawer.dart';

class ListOfUsers extends StatefulWidget {
  const ListOfUsers({super.key});

  @override
  State<ListOfUsers> createState() => _ListOfUsersState();
}

class _ListOfUsersState extends State<ListOfUsers> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Appcolor.primaryColor,
        title: Text('Users' , style: TextStyle(color: Colors.white),),centerTitle: true,
        leading: Icon(Icons.arrow_back_ios , color: Colors.white,),
      ),
      drawer: myDrawer(),
      body: Padding(padding: EdgeInsets.all(8),
      child: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('users').snapshots(),
        builder: (context, snapshot) {
          final users = snapshot.data?.docs ?? [];
          if(users.isEmpty){
            return Text('Users not found' , style: TextStyle(fontWeight: FontWeight.bold),);
          }
          return ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              UserModel userModel = UserModel.fromJson(users[index].data());
              return Card(
                color: const Color.fromARGB(255, 222, 229, 233),
                margin: EdgeInsets.all(8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(20))),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Text(userModel.fullname! , style: TextStyle(fontWeight: FontWeight.bold , fontSize: 20 ),),
                      Spacer(),
                      Icon(Icons.arrow_forward_ios,)
                    ],
                  ),
                ),
          
              ); 
          },);
        },
      ),  
    ),
    );
  }
}