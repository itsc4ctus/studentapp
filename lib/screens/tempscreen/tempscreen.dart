import 'package:flutter/material.dart';
import 'package:studentapp/model/studentModel.dart';
import 'package:studentapp/screens/addstudentscreen/addoreditstudent.dart';
import 'package:studentapp/screens/homescreen/homescreen.dart';
import 'package:studentapp/screens/homescreen/widgets/studenttile.dart';
import 'package:studentapp/screens/loginscreen/loginscreen.dart';

class TempScreen extends StatelessWidget {
  const TempScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('TempScreen'),
      ),
      body:Center(child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Studenttile(student: dummy),
          ElevatedButton(onPressed: (){
            Navigator.push(context, MaterialPageRoute(builder: (context) => const AddOrEditStudent()));
          }, child:const Text('Got to add or edit student') ),
          ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const HomeScreen()));
            },
            child: const Text('Go to Home Screen'),
          ),
           ElevatedButton(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => const loginScreen()));
            },
            child: const Text('Got o Login'),
          ),
        ],
      ),
    ));
  }
}