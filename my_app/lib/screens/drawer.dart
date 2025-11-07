import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:my_app/core/constant/appcolor.dart';
import 'package:my_app/screens/home.dart';

class myDrawer extends StatelessWidget {
  const myDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Drawer(
      child: ListView(
        children: [
          UserAccountsDrawerHeader(accountName: Text(user!.displayName! , style: TextStyle(color: Colors.white),),
           accountEmail: Text(user.email! , style: TextStyle(color: Colors.white),) , 
           decoration: BoxDecoration(color: Appcolor.primaryColor),),
           ListTile(leading: Icon(Icons.home), title: Text('Home'), onTap: () {
             Navigator.push(context, MaterialPageRoute(builder: (context) => Home(),));
           },)

        ],
      ),
    );
  }
}