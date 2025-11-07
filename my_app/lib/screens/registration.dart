import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:my_app/core/constant/appcolor.dart';
import 'package:my_app/screens/login.dart';
import 'package:my_app/widget/custom_elevated_button.dart';
import 'package:my_app/widget/custom_text_field.dart';

class Registration extends StatefulWidget {
  const Registration({super.key});

  @override
  State<Registration> createState() => _RegistrationState();
}

class _RegistrationState extends State<Registration> {
  TextEditingController fullnameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  TextEditingController phonenumberController = TextEditingController();
  TextEditingController addressController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Appcolor.primaryColor,
        title: Text('Registration' , style: TextStyle(color: Colors.white),), centerTitle: true,
        actions: [TextButton(
          onPressed: (){Navigator.push(context, MaterialPageRoute(builder: (context) => Login(),));},
          child: Text('login' , style: TextStyle(color: Colors.white),))],),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CustomTextField(
                controller: fullnameController, text: 'full name' ,
                prefixIcon: Icon(Icons.person , color: Appcolor.primaryColor,),),
              SizedBox(height: 10,),
              CustomTextField(
                controller: emailController, text: 'email',
                prefixIcon: Icon(Icons.email , color: Appcolor.primaryColor,),),
              SizedBox(height: 10,),
              CustomTextField(
                controller: passwordController, text: 'password',
                prefixIcon: Icon(Icons.password , color: Appcolor.primaryColor,),),
              SizedBox(height: 10,),
              CustomTextField(
                controller: phonenumberController, text: 'phone number',
                prefixIcon: Icon(Icons.phone , color: Appcolor.primaryColor,),),
              SizedBox(height: 10,),
              CustomTextField(
                controller: addressController, text: 'address',
                prefixIcon: Icon(Icons.location_city , color: Appcolor.primaryColor,),),
              SizedBox(height: 18,),
              CustomElevatedButton(text: 'registration', onPressed: (){
                createUserOnFirebase();
                Navigator.push(context, MaterialPageRoute(builder: (context) => Login(),));
              })
            ],
          ),
        ),
      ),
    );
  }
  void createUserOnFirebase() async {
  try {
    UserCredential userCredential = await FirebaseAuth.instance
        .createUserWithEmailAndPassword(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    if (userCredential.user != null) {
      final uid = userCredential.user!.uid;
      print("📌 UID: $uid");

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .set({
        "uid" : userCredential.user!.uid,
        "email": userCredential.user!.email,
        "fullname": fullnameController.text.trim(),
        "phonenumber": phonenumberController.text.trim(),
        "address": addressController.text.trim(),
        "lastlogin": DateTime.now(),
      }, SetOptions(merge: true)); // ✅ هنا مكانها الصح
    }
  } catch (e) {
    print("🔥 خطأ أثناء إنشاء المستخدم: $e");
  }
}

}