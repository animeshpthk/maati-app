import 'package:app_villagertracker/components/custom_list_tile_for_members.dart';
import 'package:app_villagertracker/components/custom_stages_tile.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/options.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class FamilyDetailsScreen extends StatefulWidget {
  final String familyId;
  final String userId;
  final String villageId;
  const FamilyDetailsScreen({
    super.key,
    required this.familyId,
    required this.userId,
    required this.villageId,
  });

  @override
  State<FamilyDetailsScreen> createState() => _FamilyDetailsScreenState();
}

class _FamilyDetailsScreenState extends State<FamilyDetailsScreen> {
  Family? family;
  bool isLoading = true;
  bool isError = false;
  final AppLogger logger = AppLogger();

  void _getFamily() async {
    await SingletonApiClient.apiClient
        .getFamily(widget.familyId)
        .then((response) async {
          final fetchedFamily = response.result;

          // If null, mark as error
          if (fetchedFamily == null) {
            setState(() {
              isLoading = false;
              isError = true;
            });
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("Invalid Family ID")));
            }
            return;
          }

          // Now we have a non-null family, get options
          await _getOptions(fetchedFamily);

          setState(() {
            family = fetchedFamily;
            isLoading = false;
            isError = false;
          });
        })
        .catchError((error) {
          if (error is DioException) {
            logger.e(error.error, error: error);
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error.error.toString())));
            }
          } else {
            logger.e("Unexpected Error: ${error.runtimeType}", error: error);
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Unexpected Error: $error")),
              );
            }
          }
          setState(() {
            isLoading = false;
            isError = true;
          });
        });
  }

  List<OptionStage> _optionsList = [];

  Future _getOptions(Family family) async {
    await SingletonApiClient.apiClient.getOptions().then(
      (options) => setState(() {
        _optionsList = options.result!.items
            .firstWhere((op) => op.optionId == family.relocationOption)
            .stages
            .where((stage) => stage.deleted == false)
            .toList();
      }),
    );
  }

  bool _checkCheck(Family family, OptionStage stage) =>
      family.stagesCompleted.contains(stage.stageId);

  @override
  void initState() {
    super.initState();
    _getFamily();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.familyId)),
      body: Padding(
        padding: EdgeInsets.all(10),
        child: ListView(
          children: [
            if (!isLoading && !isError) ...[
              Icon(Icons.person_outline_rounded, size: 250),
              _buildRow("Mukhiya Name", family!.mukhiyaName),
              _buildRow("Mukhiya Age", family!.mukhiyaAge),
              _buildRow("Mukhiya Health", family!.mukhiyaHealth),

              SizedBox(height: 50),

              Text("Members", style: Theme.of(context).textTheme.headlineLarge),
              SizedBox(height: 50),
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: family!.members.length,
                itemBuilder: (context, index) {
                  return CustomListTileForMembers(
                    onTap: () {
                      context.push(
                        '/families/${widget.villageId}/${widget.userId}/${widget.familyId}/${family!.members[index].name}${DateTime.now().millisecondsSinceEpoch}',
                        extra: family!.members[index],
                      );
                    },
                    member: family!.members[index],
                  );
                },
              ),
              SizedBox(height: 50),

              Text("Stages", style: Theme.of(context).textTheme.headlineLarge),
              SizedBox(height: 50),
              if (_optionsList.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _optionsList.length,
                  itemBuilder: (c, i) => StagesTile(
                    isDone: _checkCheck(family!, _optionsList[i]),
                    stage: _optionsList[i],
                  ),
                ),
              SizedBox(height: 50),
              ElevatedButton(
                onPressed: () {
                  context.push(
                    '/view_updates_family/${widget.villageId}/${widget.userId}/${widget.familyId}',
                    extra: family!,
                  );
                },
                child: Text("View Family Updates"),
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
