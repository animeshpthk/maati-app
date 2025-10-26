import 'package:app_villagertracker/components/auth_guard.dart';
import 'package:app_villagertracker/components/plot_option_tile.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/house.dart';
import 'package:app_villagertracker/screens/verify_plots.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class HomeDetailsScreen extends StatefulWidget {
  final String plotId;
  final String userId;
  final String villageId;
  final String typeId;
  final HomeDetail home;
  const HomeDetailsScreen({
    super.key,
    required this.userId,
    required this.villageId,
    required this.home,
    required this.typeId,
    required this.plotId,
  });

  @override
  State<HomeDetailsScreen> createState() => _HomeDetailsScreenState();
}

class _HomeDetailsScreenState extends State<HomeDetailsScreen> {
  bool isLoading = true;
  bool isError = false;
  final AppLogger logger = AppLogger();
  String buildingType = "";

  List<Stage> _optionsList = [];

  Future _getOptions(HomeDetail home) async {
    setState(() {
      isLoading = true;
      isError = false;
    });
    await SingletonApiClient.apiClient
        .getBuildingsByVillageId(widget.villageId, widget.userId)
        .then(
          (options) => setState(() {
            buildingType = options.result!.items
                .firstWhere((op) => op.typeId == widget.typeId)
                .name;
            _optionsList = options.result!.items
                .firstWhere((op) => op.typeId == widget.typeId)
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

  bool _checkCheck(HomeDetail home, Stage stage) =>
      home.stagesCompleted.contains(stage.stageId);

  @override
  void initState() {
    super.initState();
    _getOptions(widget.home);
  }

  @override
  Widget build(BuildContext context) {
    int userStatus = context.watch<AccessLevelProvider>().accessLevel;
    return Scaffold(
      appBar: AppBar(title: Text(widget.home.mukhiyaName)),
      body: Padding(
        padding: EdgeInsets.all(30),
        child: ListView(
          children: [
            if (!isLoading && !isError) ...[
              Text(
                widget.home.mukhiyaName,
                style: Theme.of(
                  context,
                ).textTheme.displayLarge?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              _buildRow("Type:", buildingType),
              _buildRow("Village ID:", widget.villageId.toString()),

              SizedBox(height: 50),
              Text("Stages", style: Theme.of(context).textTheme.headlineLarge),
              SizedBox(height: 20),
              if (_optionsList.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _optionsList.length,
                  itemBuilder: (c, i) => PlotStagesTile(
                    isDone: _checkCheck(widget.home, _optionsList[i]),
                    stage: _optionsList[i],
                  ),
                ),
              SizedBox(height: 50),
              ElevatedButton(
                onPressed: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => AuthGuard(
                        child: PlotVerificationScreen(
                          typeId: widget.typeId,
                          villageId: widget.villageId,
                          plotId: widget.plotId,
                          homeId: widget.home.homeId,
                          userId: widget.userId,
                        ),
                      ),
                    ),
                  );
                  _getOptions(widget.home);
                },
                child: Text("View Home Updates"),
              ),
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
