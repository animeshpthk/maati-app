import 'package:app_villagertracker/components/heroes.dart';
import 'package:app_villagertracker/components/signup_form.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SignupScreen extends StatefulWidget {
  final String? reason;
  const SignupScreen({super.key, this.reason});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  double dynamicFontSize(BuildContext context, double base) {
    final width = MediaQuery.of(context).size.width;
    return (base * (width / 400)).clamp(base * 0.8, base * 1.6);
  }

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.reason != null && widget.reason == "Unauthorized") {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Please Sign in")));
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSquareish = (size.height / size.width) < 1.3;
    return Stack(
      children: [
        PopScope(
          canPop: !_isLoading,
          child: Scaffold(
            appBar: AppBar(title: const Text("Signup")),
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
                          LogoHero(),

                          // Spacer between titles and form
                          SizedBox(height: height * 0.04),

                          // Signup form
                          FormWidget(
                            isLoading: (bl) => setState(() {
                              _isLoading = bl;
                            }),
                          ),

                          // Small gap before buttons
                          SizedBox(height: height * 0.02),

                          // Forgot password + Sign Up row
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              TextButton(
                                onPressed: () {},
                                child: const Text("Resend OTP"),
                              ),
                              TextButton(
                                onPressed: () {
                                  context.push('/welcome/login');
                                },
                                child: const Text("Already a user? Log in"),
                              ),
                            ],
                          ),
                          LogoTextHero(),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        if (_isLoading)
          Container(
            color: Colors.black54.withValues(alpha: 0.5),
            child: Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }
}
