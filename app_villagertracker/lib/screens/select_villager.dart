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
  List<String> villageList = ["V001"];

  void _getVillages() async {
    final response = await AuthStorage.instance.getUser();
    setState(() {
      villageList = response?.villageID != null
          ? (response!.villageID.contains("V001")
                ? response.villageID
                : [...response.villageID, "V001"])
          : ["V001"];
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 40,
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
    );
  }
}
