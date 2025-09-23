import 'package:app_villagertracker/components/login_form.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/screens/home.dart';
import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: EdgeInsetsGeometry.directional(start: 40, end: 40),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Image(
                image: AssetImage('assets/Emblem of Chhattisgarh.webp'),
                width: 200,
              ),
              Column(
                children: [
                  Text(
                    AppLocalizations.of(context)!.anugrah,
                    style: TextStyle(fontSize: 40, fontWeight: FontWeight.w300),
                  ),
                  Text(
                    AppLocalizations.of(context)!.easyCTRelief,
                    style: TextStyle(color: Colors.blueAccent, fontSize: 30),
                  ),
                ],
              ),
              SizedBox.fromSize(size: Size.fromHeight(40)),
              FormWidget(),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(onPressed: () {}, child: Text("Forgot Password?")),
                  TextButton(onPressed: () {}, child: Text("Sign Up")),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
