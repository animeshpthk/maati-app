import 'package:app_villagertracker/components/heroes.dart';
import 'package:app_villagertracker/components/home_drawer.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/services/api.dart';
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
  List<Set<String>> villageList = [];

  void _getVillages() async {
    final response = await AuthStorage.instance.getUser();
    final vResponse = await SingletonApiClient.apiClient.getVillages();
    setState(() {
      villageList = vResponse.result!
          .where((village) => response!.villageID.contains(village.villageId))
          .map((vil) => {vil.villageId, vil.name})
          .toList();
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
    final scaleW = size.width / 400; // baseline width
    final scaleH = size.height / 800; // baseline height

    if (villageList.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(localizations?.home ?? "Home")),
        drawer: ProfileDrawer(
          toggleTheme: widget.toggleTheme,
          toggleLocale: widget.toggleLocale,
        ),
        body: Center(child: CircularProgressIndicator(strokeWidth: 4 * scaleW)),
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
              // Top logo
              Positioned(
                top: constraints.maxHeight * 0.1,
                left: 0,
                right: 0,
                child: LogoHero(alpha: 0.4),
              ),
              // Bottom logo
              Positioned(
                bottom: constraints.maxHeight * 0.1,
                left: 0,
                right: 0,
                child: LogoTextHero(alpha: 0.4),
              ),
              // Buttons — center using Center & Column with mainAxisSize.min
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: villageList
                      .map(
                        (villageId) => Padding(
                          padding: EdgeInsets.symmetric(vertical: 6),
                          child: ElevatedButton(
                            onPressed: () => context.push(
                              '/home/${villageId.first}',
                              extra: villageId.last,
                            ),
                            child: Text(villageId.last),
                          ),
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
