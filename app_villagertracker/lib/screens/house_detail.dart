import 'package:app_villagertracker/components/custom_list_tile_for_homes.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:app_villagertracker/theme/theme.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HouseDetailsScreen extends StatefulWidget {
  final String userId;
  final String villageId;
  final House house;
  const HouseDetailsScreen({
    super.key,
    required this.userId,
    required this.villageId,
    required this.house,
  });

  @override
  State<HouseDetailsScreen> createState() => _HouseDetailsScreenState();
}

class _HouseDetailsScreenState extends State<HouseDetailsScreen> {
  bool isLoading = false;
  bool isError = false;
  final AppLogger logger = AppLogger();

  @override
  Widget build(BuildContext context) {
    int userStatus = context.watch<AccessLevelProvider>().accessLevel;
    return Scaffold(
      appBar: AppBar(title: Text(widget.house.mukhiyaName)),
      body: Padding(
        padding: EdgeInsets.all(30),
        child: ListView(
          children: [
            if (!isLoading && !isError) ...[
              Text(
                widget.house.mukhiyaName,
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              _buildRow("Village ID:", widget.house.villageId.toString()),
              _buildRow("No of Houses:", widget.house.numberOfHome.toString()),

              SizedBox(height: 50),
              Text(
                "Homes",
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 20),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: widget.house.homeDetails.length,
                itemBuilder: (context, index) => CustomListTileForHomes(
                  home: widget.house.homeDetails[index],
                  onTap: () async {
                    await context.push(
                      '/houses/${widget.villageId}/${widget.userId}/${widget.house.plotId}/homes/${widget.house.typeId}/${widget.house.homeDetails[index].homeId}',
                      extra: widget.house.homeDetails[index],
                    );
                  },
                ),
              ),
              SizedBox(height: 20),
              if (userStatus == 1) ...[
                ElevatedButton(
                  onPressed: () async {
                    await context.push(
                      '/edit_house/${widget.villageId}/${widget.userId}',
                      extra: widget.house,
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Text("Edit House"),
                ),
                SizedBox(height: 20),
              ],
              ElevatedButton(
                onPressed: () async {
                  // await Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => AuthGuard(
                  //       child: HouseVerificationScreen(
                  //         house: widget.house,
                  //         userId: widget.userId,
                  //       ),
                  //     ),
                  //   ),
                  // );
                  // _getOptions(widget.house);
                },
                child: Text("View House Updates"),
              ),
              if (userStatus == 1) ...[
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    House house = widget.house;
                    showDialog(
                      context: context,
                      builder: (BuildContext lolcontext) {
                        return AlertDialog(
                          title: Text("Delete House"),
                          content: Text(
                            "Are you sure you want to delete this house?\nHouse ID: ${house.plotId}",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () async {
                                setState(() {
                                  isLoading = true;
                                  isError = false;
                                });
                                Navigator.of(lolcontext).pop();
                                await SingletonApiClient.apiClient
                                    .deleteHouse(house.plotId)
                                    .then((delresponse) {
                                      logger.i(delresponse.message);
                                      logger.i(context.mounted);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            behavior: SnackBarBehavior.floating,
                                            duration: Duration(seconds: 2),
                                            content: Text(
                                              delresponse.message.toString(),
                                            ),
                                          ),
                                        );
                                        Navigator.pop(context);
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
                  style: context.buttons.delete,
                  child: Text("Delete House"),
                ),
              ],
            ],
            if (isLoading && !isError)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height,
                ),
                child: Center(child: CircularProgressIndicator()),
              ),
            if (isError)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(context).size.height,
                ),
                child: Center(
                  child: Icon(
                    Icons.warning,
                    color: Colors.white.withValues(alpha: 0.3),
                    size: 150,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

Widget _buildRow(String label, String value) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 4.0),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    ),
  );
}
