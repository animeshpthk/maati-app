import 'package:app_villagertracker/components/signup_form.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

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
                          Hero(
                            tag: "logo",
                            child: Column(
                              children: [
                                Padding(
                                  padding: EdgeInsets.only(left: 80),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 400,
                                        maxHeight: 400,
                                      ),
                                      child: Image.asset(
                                        'assets/logo-final-cropped-upscaled.png',
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),

                                // Dynamic spacer after logo
                                SizedBox(height: 20),

                                // Title & subtitle
                                Material(
                                  child: Column(
                                    children: [
                                      Text(
                                        AppLocalizations.of(context)!.anugrah,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: dynamicFontSize(
                                            context,
                                            isSquareish ? 28 : 40,
                                          ),
                                          fontWeight: FontWeight.w300,
                                        ),
                                      ),
                                      Text(
                                        AppLocalizations.of(
                                          context,
                                        )!.easyCTRelief,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Colors.blueAccent,
                                          fontSize: dynamicFontSize(
                                            context,
                                            isSquareish ? 22 : 30,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Spacer between titles and form
                          SizedBox(height: height * 0.02),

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
