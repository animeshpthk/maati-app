import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback toggleTheme;
  final VoidCallback toggleLocale;
  const WelcomeScreen({
    required this.toggleTheme,
    required this.toggleLocale,
    super.key,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  double dynamicFontSize(BuildContext context, double base) {
    final width = MediaQuery.of(context).size.width;
    // Wider = bigger fonts, narrower = smaller fonts
    return (base * (width / 400)).clamp(base * 0.8, base * 1.6);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSquareish = (size.height / size.width) < 1.3;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Logo with max size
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
                              AppLocalizations.of(context)!.easyCTRelief,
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

                const SizedBox(height: 30),

                Column(
                  spacing: 20,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Hero(
                      tag: "giveFeedbackButton",
                      child: ElevatedButton(
                        onPressed: () {
                          context.push('/add_feedback');
                        },
                        child: const Text("Give Feedback"),
                      ),
                    ),
                    Hero(
                      tag: "loginButton",
                      child: ElevatedButton(
                        onPressed: () {
                          context.push('/welcome/login');
                        },
                        child: const Text("Official Login"),
                      ),
                    ),
                  ],
                ),

                Divider(height: 60, indent: 40, endIndent: 40),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      icon: const Icon(Icons.brightness_4),
                      onPressed: widget.toggleTheme,
                      label: const Text("Theme"),
                    ),
                    TextButton.icon(
                      icon: const Icon(Icons.translate),
                      onPressed: widget.toggleLocale,
                      label: Text(AppLocalizations.of(context)!.languageToggle),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
