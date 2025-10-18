import 'package:app_villagertracker/components/heroes.dart';
import 'package:app_villagertracker/components/home_drawer.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class SelectVillgeScreen extends StatefulWidget {
  final VoidCallback? toggleTheme;
  final VoidCallback? toggleLocale;
  const SelectVillgeScreen({super.key, this.toggleTheme, this.toggleLocale});

  @override
  State<SelectVillgeScreen> createState() => _SelectVillgeScreenState();
}

class _SelectVillgeScreenState extends State<SelectVillgeScreen> {
  List<String> villageList = [];

  void _getVillages() async {
    final response = await AuthStorage.instance.getUser();
    setState(() {
      villageList = response?.villageID ?? ["V001"];
    });
  }

  @override
  void initState() {
    super.initState();
    _getVillages();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations? localizations = AppLocalizations.of(context);
    final size = MediaQuery.of(context).size;
    final isSquareish = (size.height / size.width) < 1.3;

    double dynamicFontSize(BuildContext context, double base) {
      final width = MediaQuery.of(context).size.width;
      return (base * (width / 400)).clamp(base * 0.8, base * 1.6);
    }

    if (villageList.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(localizations?.home ?? "Home")),
        drawer: ProfileDrawer(
          toggleTheme: widget.toggleTheme,
          toggleLocale: widget.toggleLocale,
        ),
        body: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20),
          child: CircularProgressIndicator(),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(localizations?.home ?? "Home")),
      drawer: ProfileDrawer(
        toggleTheme: widget.toggleTheme,
        toggleLocale: widget.toggleLocale,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20),
        child: LayoutBuilder(
          builder: (context, constraints) => Stack(
            children: [
              Positioned(
                top: constraints.maxHeight / 10,
                left: 0,
                right: 0,
                child: LogoHero(alpha: 0.4),
              ),
              Positioned(
                bottom: constraints.maxHeight / 10,
                left: 0,
                right: 0,
                child: LogoTextHero(alpha: 0.4),
              ),
              Positioned(
                top: constraints.maxHeight * 0.15,
                bottom: 0,
                left: 0,
                right: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 10,
                  children: villageList
                      .map(
                        (villageId) => ElevatedButton(
                          onPressed: () {
                            context.push('/home/$villageId');
                          },
                          child: Text(villageId),
                        ),
                      )
                      .toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
