import 'package:app_villagertracker/components/auth_guard.dart';
import 'package:app_villagertracker/components/custom_stages_tile.dart';
import 'package:app_villagertracker/components/plot_option_tile.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/options.dart';
import 'package:app_villagertracker/screens/verify_plots.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class PlotDetailsScreen extends StatefulWidget {
  final String userId;
  final String villageId;
  final Plot plot;
  const PlotDetailsScreen({
    super.key,
    required this.userId,
    required this.villageId,
    required this.plot,
  });

  @override
  State<PlotDetailsScreen> createState() => _PlotDetailsScreenState();
}

class _PlotDetailsScreenState extends State<PlotDetailsScreen> {
  bool isLoading = true;
  bool isError = false;
  final AppLogger logger = AppLogger();

  List<Stage> _optionsList = [];

  Future _getOptions(Plot plot) async {
    setState(() {
      isLoading = true;
      isError = false;
    });
    await SingletonApiClient.apiClient
        .getBuildingsByVillageId(widget.villageId)
        .then(
          (options) => setState(() {
            _optionsList = options.result!.items
                .firstWhere((op) => op.typeId == plot.typeId)
                .stages
                .where((stage) => stage.deleted == false)
                .toList();
            isLoading = false;
            isError = false;
          }),
        )
        .catchError((error) {
          setState(() {
            isLoading = false;
            isError = true;
          });
          if (error is DioException) {
            logger.e(error.error, error: error);
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            }
          } else {
            logger.e(error.runtimeType, error: error);
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error)));
            }
          }
        });
  }

  bool _checkCheck(Plot plot, Stage stage) =>
      plot.stagesCompleted.contains(stage.stageId);

  @override
  void initState() {
    super.initState();
    _getOptions(widget.plot);
  }

  @override
  Widget build(BuildContext context) {
    int userStatus = context.watch<AccessLevelProvider>().accessLevel;
    return Scaffold(
      appBar: AppBar(title: Text(widget.plot.name)),
      body: Padding(
        padding: EdgeInsets.all(10),
        child: ListView(
          children: [
            if (!isLoading && !isError) ...[
              _buildRow("Plot Name:", widget.plot.name),
              _buildRow("Deleted:", widget.plot.deleted.toString()),
              _buildRow("Type ID:", widget.plot.typeId),
              _buildRow(
                "Stages:",
                (widget.plot.stagesCompleted.isEmpty)
                    ? "No Stages Completed"
                    : widget.plot.stagesCompleted
                          .map((stage) => stage.toString())
                          .toString(),
              ),
              _buildRow("Type ID:", widget.plot.typeId),
              _buildRow("Village ID:", widget.plot.villageId.toString()),
              _buildRow(
                "Family ID:",
                widget.plot.familyId?.toString() ?? "Not Assigned",
              ),

              SizedBox(height: 50),
              Text("Stages", style: Theme.of(context).textTheme.headlineLarge),
              SizedBox(height: 20),
              if (_optionsList.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _optionsList.length,
                  itemBuilder: (c, i) => PlotStagesTile(
                    isDone: _checkCheck(widget.plot, _optionsList[i]),
                    stage: _optionsList[i],
                  ),
                ),
              SizedBox(height: 50),
              if (userStatus == 1) ...[
                ElevatedButton(
                  onPressed: () async {
                    await context.push(
                      '/edit_plot/${widget.villageId}/${widget.userId}',
                      extra: widget.plot,
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Text("Edit Plot"),
                ),
                SizedBox(height: 20),
              ],
              ElevatedButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AuthGuard(
                        child: PlotVerificationScreen(
                          plot: widget.plot,
                          userId: widget.userId,
                        ),
                      ),
                    ),
                  );
                  _getOptions(widget.plot);
                },
                child: Text("View Plot Updates"),
              ),
              if (userStatus == 1) ...[
                SizedBox(height: 20),
                ElevatedButton(
                  onPressed: () {
                    Plot plot = widget.plot;
                    showDialog(
                      context: context,
                      builder: (BuildContext lolcontext) {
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
                                  isError = false;
                                });
                                Navigator.of(lolcontext).pop();
                                await SingletonApiClient.apiClient
                                    .deletePlot(plot.plotId)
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
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: Text("Delete Plot"),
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
