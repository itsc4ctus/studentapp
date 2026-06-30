import 'package:flutter/material.dart';

class loginScreen extends StatelessWidget {
  final bool register;
  const loginScreen({this.register=false,  super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title:  Text(register ? 'Register' : 'Login'),),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 50,
                child: Icon(Icons.person, size: 50, color: Colors.white),
                backgroundColor: Colors.orange,
              ),
              SizedBox(height: 20),
              TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelText: 'Username',
                  hintText: 'Enter your username',
                ),
              ),
              SizedBox(height: 10),
              TextField(
                obscureText: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelText: 'Password',
                  hintText: 'Enter your password',
                ),
              ),
              SizedBox(height: 10),
              register?TextField(
                obscureText: true,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelText: 'Confirm Password',
                  hintText: 'Enter your confirm password',
                ),
              ):Container(),
              SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  
                },
                child: Text('Login'),
              
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(register?'Already have an account?':'Don\'t have an account?'),
                  TextButton(
                    onPressed: () {
                      if(register){
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const loginScreen()));
                      }else{
                        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => const loginScreen(register: true)));
                      }
                    },
                    child: Text(register?'Login':'Register'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
