import 'package:app_villagertracker/components/chipmenu.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_buildings.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_plots.dart';
import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/user.dart';
import 'package:app_villagertracker/screens/edit_plot.dart';
import 'package:app_villagertracker/screens/verify_plots.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/secure_storage.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class CommunityFacilitiesScreen extends StatefulWidget {
  final String villageId;
  const CommunityFacilitiesScreen({required this.villageId, super.key});

  @override
  State<CommunityFacilitiesScreen> createState() =>
      _CommunityFacilitiesScreenState();
}

class _CommunityFacilitiesScreenState extends State<CommunityFacilitiesScreen> {
  late List<Building> responseBuildings = [];
  late List<Plot> responsePlots = [];
  String selectedCategory = 'Plots';
  String selectedTypeId = 'All';
  bool isLoading = true;
  bool errorPresent = false;
  AppLogger logger = AppLogger();
  User? user;
  String _searchText = '';
  List<Building> responseBuildingsFiltered = [];
  List<Plot> responsePlotsFiltered = [];

  Future<void> getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });

    user = await AuthStorage.instance.getUser();

    try {
      final responseB = await SingletonApiClient.apiClient
          .getBuildingsByVillageId(widget.villageId, user!.userId);

      final responseP = await SingletonApiClient.apiClient.getPlotByVillageId(
        widget.villageId,
        user!.userId,
        null,
        null,
      );
      final itemsB = responseB.result?.items ?? [];
      final itemsP = responseP.result?.items ?? [];
      responseBuildings = itemsB.whereType<Building>().toList();
      responseBuildingsFiltered = responseBuildings;
      responsePlots = itemsP.whereType<Plot>().toList();
      responsePlotsFiltered = responsePlots;

      responseBuildings.forEach((b) => logger.i(b.name));
      responsePlots.forEach((p) => logger.i(p.name));

      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(responseB.message)));
        logger.i(responseP.result.runtimeType);

        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(responseP.message)));
      }
    } catch (error) {
      setState(() {
        errorPresent = true;
      });

      if (error is DioException) {
        logger.e(error.error.toString(), error: error);
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(error.error.toString())));
        }
      } else {
        logger.e(error: error, "Unknown Error");
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("An Unexpected Exception Occurred")),
          );
        }
      }
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  List<Plot> getPlotList() {
    logger.i(selectedTypeId);
    return responsePlots
        .where(
          (plot) =>
              plot.name.toLowerCase().contains(_searchText) ||
              (plot.familyId != null &&
                  plot.familyId!.toLowerCase().contains(_searchText)),
        )
        .toList()
        .where((plot) {
          if (selectedTypeId == 'All') return true;
          return plot.typeId ==
              responseBuildings
                  .firstWhere((building) => building.name == selectedTypeId)
                  .typeId;
        })
        .toList();
  }

  List<Building> getBuildingList() {
    return responseBuildings
        .where((building) => building.name.toLowerCase().contains(_searchText))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    getResponse();
  }

  @override
  Widget build(BuildContext context) {
    AppLocalizations? loc = AppLocalizations.of(context);
    int userStatus = context.watch<AccessLevelProvider>().accessLevel;
    return Scaffold(
      appBar: AppBar(
        title: Text(loc?.cfacilities ?? "Community Facilities"),
        actions: [],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(vertical: 20, horizontal: 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(vertical: 20, horizontal: 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        Text(
                          "View:",
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        ChipMenu(
                          initialSelectionIndex: 0,
                          onSelected: (value) {
                            setState(() {
                              selectedCategory = value;
                            });
                          },
                          menuItemList: [
                            ('Plots', Icon(Icons.home_work)),
                            ('Buildings', Icon(Icons.location_city)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: SizedBox.shrink()),
                  if (selectedCategory == 'Plots') ...[
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        spacing: 10,
                        children: [
                          Text(
                            "Building type:",
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          ChipMenu(
                            initialSelectionIndex: 0,
                            onSelected: (value) {
                              setState(() {
                                selectedTypeId = value;
                                responsePlotsFiltered = getPlotList();
                                responseBuildingsFiltered = getBuildingList();
                              });
                            },
                            menuItemList:
                                [('All', null)] +
                                responseBuildings
                                    .map(
                                      (building) =>
                                          (building.name.toString(), null),
                                    )
                                    .toList(),
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    Expanded(child: SizedBox.shrink()),
                  ],
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.fromLTRB(0, 0, 0, 20),
              child: Column(
                spacing: 20,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SearchBar(
                    hintText: "Search $selectedCategory",
                    leading: Icon(Icons.search),
                    padding: const WidgetStatePropertyAll<EdgeInsets>(
                      EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                    onChanged: (text) {
                      setState(() {
                        _searchText = text.toLowerCase().trim();
                        responsePlotsFiltered = getPlotList();
                        responseBuildingsFiltered = getBuildingList();
                      });
                    },
                  ),
                  if (selectedCategory == 'Plots' && userStatus == 1) ...[
                    ElevatedButton.icon(
                      onPressed: () async {
                        await context.push(
                          '/add_plot/${widget.villageId}/:userId',
                        );
                        getResponse();
                      },
                      icon: Icon(Icons.add),
                      label: Text("New Plot"),
                    ),
                  ],
                ],
              ),
            ),
            if (isLoading)
              Expanded(child: Center(child: CircularProgressIndicator())),
            if (errorPresent)
              Expanded(
                child: Center(
                  child: Icon(
                    Icons.warning,
                    size: 200,
                    color: Theme.of(
                      context,
                    ).colorScheme.onSurface.withValues(alpha: 0.15),
                  ),
                ),
              ),

            if (!isLoading && !errorPresent)
              Expanded(
                child: ListView.separated(
                  itemCount:
                      (selectedCategory == 'Buildings'
                              ? responseBuildingsFiltered
                              : responsePlotsFiltered)
                          .length,
                  itemBuilder: (BuildContext context, int index) {
                    if (selectedCategory == 'Buildings' &&
                        responseBuildingsFiltered.isNotEmpty) {
                      return CustomListTileForBuildings(
                        building: responseBuildingsFiltered[index],
                      );
                    } else if (selectedCategory == 'Plots' &&
                        responsePlotsFiltered.isNotEmpty) {
                      return CustomListTileForPlots(
                        onTap: () async {
                          await context.push(
                            '/community_facilities/plot_view/${widget.villageId}/${user!.userId}',
                            extra: responsePlotsFiltered[index],
                          );
                          getResponse();
                        },
                        plot: responsePlotsFiltered[index],
                        onEdit: () async {
                          Plot plot = responsePlotsFiltered[index];
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => EditPlotScreen(plot: plot),
                            ),
                          );
                          getResponse();
                        },
                        onVerify: () async {
                          Plot plot = responsePlotsFiltered[index];
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => PlotVerificationScreen(
                                villageId: widget.villageId,
                                plotId: plot.plotId,
                                typeId: plot.typeId,
                                userId: user!.userId,
                              ),
                            ),
                          );
                          getResponse();
                        },
                        onDelete: () {
                          Plot plot = responsePlotsFiltered[index];
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                title: Text("Delete Plot"),
                                content: Text(
                                  "Are you sure you want to delete this plot?\nPlot ID: ${plot.plotId}",
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () async {
                                      setState(() {
                                        isLoading = true;
                                        errorPresent = false;
                                      });
                                      Navigator.of(context).pop();
                                      await SingletonApiClient.apiClient
                                          .deletePlot(plot.plotId)
                                          .then((delresponse) {
                                            logger.i(delresponse.message);
                                            getResponse();
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  behavior:
                                                      SnackBarBehavior.floating,
                                                  duration: Duration(
                                                    seconds: 2,
                                                  ),
                                                  content: Text(
                                                    delresponse.message
                                                        .toString(),
                                                  ),
                                                ),
                                              );
                                            }
                                          })
                                          .catchError((error) {
                                            if (error is DioException) {
                                              logger.e(
                                                error.error.toString(),
                                                error: error,
                                              );
                                              if (context.mounted) {
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      error.error.toString(),
                                                    ),
                                                  ),
                                                );
                                              }
                                            } else {
                                              if (context.mounted) {
                                                logger.e(
                                                  error: error,
                                                  "Unknown Error",
                                                );
                                                ScaffoldMessenger.of(
                                                  context,
                                                ).showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      "An Unexpected Exception Occured",
                                                    ),
                                                  ),
                                                );
                                              }
                                            }
                                          });
                                    },
                                    child: Text("Delete"),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      Navigator.of(context).pop();
                                    },
                                    child: Text("Cancel"),
                                  ),
                                ],
                                icon: Icon(Icons.warning),
                              );
                            },
                          );
                        },
                      );
                    } else {
                      return SizedBox.shrink();
                    }
                  },
                  separatorBuilder: (BuildContext context, int index) {
                    return SizedBox(height: 10);
                  },
                ),
              ),
            if (selectedCategory == 'Plots' &&
                responsePlotsFiltered.isEmpty &&
                !errorPresent &&
                !isLoading)
              Expanded(flex: 10, child: Center(child: Text("No Plots found."))),
            if (selectedCategory == 'Buildings' &&
                responseBuildingsFiltered.isEmpty &&
                !errorPresent &&
                !isLoading)
              Expanded(
                flex: 10,
                child: Center(child: Text("No Buildings found.")),
              ),
          ],
        ),
      ),
    );
  }
}
