import 'package:app_villagertracker/components/custom_list_tile_for_houses.dart';
// import 'package:app_villagertracker/l10n/app_localizations.dart';
import 'package:app_villagertracker/models/house.dart';
//import 'package:app_villagertracker/screens/edit_house.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class HouseScreen extends StatefulWidget {
  final String villageId;
  final String userId;
  const HouseScreen({required this.villageId, required this.userId, super.key});

  @override
  State<HouseScreen> createState() => _HouseScreenState();
}

class _HouseScreenState extends State<HouseScreen> {
  late List<House> response = <House>[];
  List<House> filteredresponse = <House>[];
  String _searchText = "";
  bool _filterEnabled = false;
  bool isLoading = true;
  bool errorPresent = false;
  AppLogger logger = AppLogger();

  void getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });

    SingletonApiClient.apiClient
        .getHousesByVillageId(widget.villageId, widget.userId, null, null, 0)
        .then((value) {
          setState(() {
            response = [...value.result?.items.toList() ?? []];
            filteredresponse = response;
            isLoading = false;
          });

          value.result?.items.forEach((house) => logger.i(house.mukhiyaName));

          if (mounted) {
            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(value.message.toString())));
          }
        })
        .catchError((error) {
          setState(() {
            isLoading = false;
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
                const SnackBar(
                  content: Text("An Unexpected Exception Occured"),
                ),
              );
            }
          }
        });
  }

  // Temporary placeholder (filter non-functional for now)
  List<House> getList() {
    filteredresponse = response
        .where(
          (house) =>
              house.mukhiyaName.toLowerCase().contains(_searchText) ||
              house.familyId.toLowerCase().contains(_searchText) ||
              house.plotId.toLowerCase().contains(_searchText),
        )
        .toList();
    return filteredresponse;
  }

  @override
  void initState() {
    super.initState();
    getResponse();
  }

  @override
  Widget build(BuildContext context) {
    // AppLocalizations? loc = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text("Houses")),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search + Filter
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                spacing: 10,
                children: [
                  Expanded(
                    child: SearchBar(
                      hintText: "Search Houses",
                      leading: const Icon(Icons.search),
                      padding: const WidgetStatePropertyAll<EdgeInsets>(
                        EdgeInsets.symmetric(horizontal: 16.0),
                      ),
                      onChanged: (text) {
                        setState(() {
                          _searchText = text.toLowerCase().trim();
                          filteredresponse = getList();
                        });
                      },
                    ),
                  ),
                  FilterChip(
                    labelPadding: const EdgeInsets.symmetric(horizontal: 20),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                    showCheckmark: false,
                    label: const Text("Owned by you"),
                    selected: _filterEnabled,
                    onSelected: (bool selected) {
                      setState(() {
                        _filterEnabled = selected;
                        filteredresponse = getList();
                      });
                    },
                  ),
                ],
              ),
            ),

            // Add button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: ElevatedButton.icon(
                onPressed: () async {
                  await context.push(
                    '/add_house/${widget.villageId}/${widget.userId}',
                  );
                  getResponse();
                },
                icon: const Icon(Icons.add),
                label: const Text("Add House"),
              ),
            ),

            if (isLoading)
              const Expanded(child: Center(child: CircularProgressIndicator())),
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

            // List of Houses
            if (!isLoading && !errorPresent)
              Expanded(
                child: ListView.separated(
                  itemCount: filteredresponse.length,
                  itemBuilder: (BuildContext context, int index) {
                    final house = filteredresponse[index];
                    return CustomListTileForHouses(
                      house: house,
                      villageName: widget.villageId,
                      onTap: () {
                        context.push(
                          '/houses/${widget.villageId}/${widget.userId}/${house.plotId}',
                          extra: house,
                        );
                      },
                      onEdit: () {
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) => EditHouseScreen(
                        //       house: house,
                        //       authUserId: widget.userId,
                        //     ),
                        //   ),
                        // ).then((_) => getResponse());
                      },
                      onDelete: () {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              title: const Text("Delete House"),
                              content: Text(
                                "Are you sure you want to delete this house?\nMukhiya: ${house.mukhiyaName}",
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
                                        .deleteHouse(house.familyId)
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
                                                duration: const Duration(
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
                                            logger.e(
                                              error: error,
                                              "Unknown Error",
                                            );
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                const SnackBar(
                                                  content: Text(
                                                    "An Unexpected Exception Occured",
                                                  ),
                                                ),
                                              );
                                            }
                                          }
                                        });
                                  },
                                  child: const Text("Delete"),
                                ),
                                TextButton(
                                  onPressed: () {
                                    Navigator.of(context).pop();
                                  },
                                  child: const Text("Cancel"),
                                ),
                              ],
                              icon: const Icon(Icons.warning),
                            );
                          },
                        );
                      },
                    );
                  },
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 10),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
