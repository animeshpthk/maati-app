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
  double dynamicFontSize(BuildContext context, double base) {
    final width = MediaQuery.of(context).size.width;
    return (base * (width / 400)).clamp(base * 0.8, base * 1.6);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final height = constraints.maxHeight;
          final isCompact = height < 600;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: isCompact
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Logo with bigger max size
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          maxWidth: 280,
                          maxHeight: 280,
                        ),
                        child: Image.asset(
                          'assets/logo.jpeg',
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),

                    // Dynamic spacer after logo
                    SizedBox(height: height * 0.04),

                    // Title & subtitle
                    Column(
                      children: [
                        Text(
                          AppLocalizations.of(context)!.anugrah,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: dynamicFontSize(context, 40),
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context)!.easyCTRelief,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.blueAccent,
                            fontSize: dynamicFontSize(context, 30),
                          ),
                        ),
                      ],
                    ),

                    // Spacer between titles and form
                    SizedBox(height: height * 0.02),

                    // Login form
                    const FormWidget(),

                    // Small gap before buttons
                    SizedBox(height: height * 0.02),

                    // Forgot password + Sign Up row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        TextButton(
                          onPressed: () {},
                          child: const Text("Forgot Password?"),
                        ),
                        TextButton(
                          onPressed: () {},
                          child: const Text("Sign Up"),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
