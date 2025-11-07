import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:my_app/core/constant/appcolor.dart';
import 'package:my_app/core/constant/local_notifaication.dart';
import 'package:my_app/model/usermodel.dart';
import 'package:my_app/screens/home.dart';
import 'package:my_app/screens/registration.dart';
import 'package:my_app/widget/custom_elevated_button.dart';
import 'package:my_app/widget/custom_text_field.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  TextEditingController passwordController = TextEditingController();
  TextEditingController emailController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Appcolor.primaryColor,
        title: Text('Login' , style: TextStyle(color: Colors.white),), centerTitle: true,
        leading: IconButton(onPressed: (){Navigator.push(context, MaterialPageRoute(builder:(context) => Registration(),));},
         icon: Icon(Icons.arrow_back_ios , color: Colors.white,)),),
        body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              CustomTextField(
                controller: emailController, text: 'email',
                prefixIcon: Icon(Icons.email , color: Appcolor.primaryColor,),),
              SizedBox(height: 16,),
              CustomTextField(
                controller: passwordController, text: 'password',
                prefixIcon: Icon(Icons.password , color: Appcolor.primaryColor,),),
              SizedBox(height: 20,),
              CustomElevatedButton(text: 'login', onPressed: ()
              async{
                bool success = await loginUserOnFirebase();
                if(success){
                Navigator.push(context, MaterialPageRoute(builder: (context) => Home()));
                } else {
                ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('خطأ في تسجيل الدخول'))
                );
                }}
                ),
                SizedBox(height: 12,),
                CustomElevatedButton(text: 'notification', 
                onPressed: (){LocalNotificationService.showNotification(title: 'Trending Now!', body: 'Top movies this week are blowing up on MovieNest.Check them out!');})
            ],
          ),
        ),
      ),
    );
  }
  Future<bool> loginUserOnFirebase() async {
  try {
    UserCredential userCredential = await FirebaseAuth.instance
        .signInWithEmailAndPassword(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    if (userCredential.user != null) {
      String uid = userCredential.user!.uid;
      print("✅ تم تسجيل الدخول UID: $uid");

      // جلب بيانات المستخدم من Firestore
      var userData = await getUserInfo(uid);
      return userData != null;
    } else {
      print("❌ لم يتم تسجيل الدخول.");
      return false;
    }
  } catch (e) {
    print("🔥 خطأ أثناء تسجيل الدخول: $e");
    return false;
  }
}

Future<UserModel?> getUserInfo(String uid) async {
  try {
    var doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();

    if (doc.exists && doc.data() != null) {
      UserModel userModel = UserModel.fromJson(doc.data()!);
      print("📧 إيميل المستخدم: ${userModel.email}");
      print("👤 الاسم الكامل: ${userModel.fullname}");
      return userModel;
    } else {
      print("❌ لا يوجد بيانات للمستخدم في Firestore.");
      return null;
    }
  } catch (e) {
    print("🔥 خطأ أثناء جلب البيانات: $e");
    return null;
  }
}


  }
