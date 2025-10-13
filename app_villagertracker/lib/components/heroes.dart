import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

class LogoHero extends StatelessWidget {
  final double? alpha;
  const LogoHero({this.alpha, super.key});

  @override
  Widget build(BuildContext context) {
    return Hero(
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
                child: Opacity(
                  opacity: alpha ?? 1.0,
                  child: Image.asset(
                    'assets/logo-final-cropped-upscaled.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class LogoTextHero extends StatelessWidget {
  final double? alpha;
  const LogoTextHero({this.alpha, super.key});

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: "logoText",
      child: Material(
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context)!.anugrah,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 80,
                fontWeight: FontWeight.w300,
                color: Colors.brown.withValues(alpha: alpha ?? 1.0),
              ),
            ),
            Text(
              AppLocalizations.of(context)!.easyCTRelief,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.brown.withValues(alpha: alpha ?? 1.0),
                fontSize: 60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
