import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class LogoHero extends StatelessWidget {
  final double? alpha;
  final double? maxHeight;
  const LogoHero({this.alpha, this.maxHeight, super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final height = maxHeight ?? MediaQuery.of(context).size.height * 0.25;
    final extraLeftPadding = screenWidth * 0.10; // 5% of screen width

    return Hero(
      tag: "logo",
      child: Padding(
        padding: EdgeInsets.only(left: extraLeftPadding),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: height,
            maxWidth: screenWidth * 0.5,
          ),
          child: Opacity(
            opacity: alpha ?? 1.0,
            child: Image.asset(
              'assets/logo-final-cropped-upscaled.png',
              fit: BoxFit.contain,
            ),
          ),
        ),
      ),
    );
  }
}

class LogoTextHero extends StatelessWidget {
  final double? alpha;
  final double? maxHeight;
  const LogoTextHero({this.alpha, this.maxHeight, super.key});

  @override
  Widget build(BuildContext context) {
    final scale = (maxHeight ?? MediaQuery.of(context).size.height * 0.2) / 200;
    return Hero(
      tag: "logoText",
      child: Material(
        color: Colors.transparent,
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context)!.anugrah,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 80 * scale,
                fontWeight: FontWeight.w300,
                color: Colors.brown.withValues(alpha: alpha ?? 1.0),
              ),
            ),
            Text(
              AppLocalizations.of(context)!.easyCTRelief,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 60 * scale,
                color: Colors.brown.withValues(alpha: alpha ?? 1.0),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
