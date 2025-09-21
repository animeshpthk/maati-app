import 'package:app_villagertracker/screens/login.dart';
import 'package:flutter/material.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  const WelcomeScreen({required this.toggleTheme, super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsetsGeometry.directional(start: 40, end: 40),
        child: Align(
          alignment: Alignment.center,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Image(
                image: AssetImage('assets/Emblem of Chhattisgarh.webp'),
                width: 200,
              ),
              Column(
                children: [
                  Text(
                    "ANUGRAH - अनुग्रह",
                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.w300),
                  ),
                  Text(
                    "Easy Claims, Timely Relief",
                    style: TextStyle(color: Colors.blueAccent, fontSize: 30),
                  ),
                ],
              ),
              SizedBox.fromSize(size: Size.fromHeight(40)),
              Column(
                spacing: 30,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  ElevatedButton(
                    child: Text("Apply For Compensation"),
                    onPressed: () {},
                  ),
                  ElevatedButton(
                    child: Text("Check Application Status"),
                    onPressed: () {},
                  ),
                  ElevatedButton(
                    child: Text("Official Login"),
                    onPressed: () {
                      Navigator.of(context).pushNamed('/login');
                    },
                  ),
                ],
              ),
              Divider(height: 90, indent: 60, endIndent: 60),
              Row(
                children: [
                  TextButton.icon(
                    icon: Icon(Icons.brightness_4),
                    onPressed: widget.toggleTheme,
                    label: Text("Theme"),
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
