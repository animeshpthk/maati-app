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

  double dynamicFontSize(BuildContext context, double base) {
    final width = MediaQuery.of(context).size.width;
    // Wider = bigger fonts, narrower = smaller fonts
    return (base * (width / 400)).clamp(base * 0.8, base * 1.6);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isSquareish = (size.height / size.width) < 1.3;
    return Hero(
      tag: "logoText",
      child: Material(
        child: Column(
          children: [
            Text(
              AppLocalizations.of(context)!.anugrah,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: dynamicFontSize(context, isSquareish ? 28 : 40),
                fontWeight: FontWeight.w300,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: alpha ?? 1.0),
              ),
            ),
            Text(
              AppLocalizations.of(context)!.easyCTRelief,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.brown.withValues(alpha: alpha ?? 1.0),
                fontSize: dynamicFontSize(context, isSquareish ? 22 : 30),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
