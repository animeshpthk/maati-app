import 'package:app_villagertracker/components/custom_list_tile_for_members.dart';
import 'package:app_villagertracker/components/custom_stages_tile.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/options.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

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
  List<OptionStage> _optionsList = [];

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
    final media = MediaQuery.of(context);
    final screenWidth = media.size.width;
    final screenHeight = media.size.height;
    final scaleW = (screenWidth / 400).clamp(0.8, 1.2);
    final scaleH = (screenHeight / 800).clamp(0.8, 1.2);

    return Scaffold(
      appBar: AppBar(title: Text(widget.familyId)),
      body: Padding(
        padding: EdgeInsets.all(10 * scaleW),
        child: ListView(
          children: [
            if (!isLoading && !isError) ...[
              Icon(Icons.person_outline_rounded, size: 220 * scaleH),
              _buildRow("Mukhiya Name", family!.mukhiyaName, scaleW),
              _buildRow("Mukhiya Age", family!.mukhiyaAge, scaleW),
              _buildRow("Mukhiya Health", family!.mukhiyaHealth, scaleW),

              SizedBox(height: 20 * scaleH),

              Text(
                "Members",
                style: Theme.of(
                  context,
                ).textTheme.headlineLarge?.copyWith(fontSize: 32 * scaleW),
              ),
              SizedBox(height: 10 * scaleH),

              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: family!.members.length,
                itemBuilder: (context, index) {
                  return CustomListTileForMembers(
                    member: family!.members[index],
                  );
                },
              ),

              SizedBox(height: 20 * scaleH),

              Text(
                "Stages",
                style: Theme.of(
                  context,
                ).textTheme.headlineLarge?.copyWith(fontSize: 32 * scaleW),
              ),
              SizedBox(height: 10 * scaleH),

              if (_optionsList.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _optionsList.length,
                  itemBuilder: (c, i) => StagesTile(
                    isDone: _checkCheck(family!, _optionsList[i]),
                    stage: _optionsList[i],
                    onPressed: () {
                      context.push(
                        '/view_updates_family/${widget.villageId}/${widget.userId}/${widget.familyId}?currentStage=${_optionsList[i].stageId.toString()}&currentStageName=${_optionsList[i].name.toString()}',
                        extra: family!,
                      );
                    },
                  ),
                ),
            ],

            if (isLoading && !isError)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: screenHeight),
                child: const Center(child: CircularProgressIndicator()),
              ),

            if (isError)
              ConstrainedBox(
                constraints: BoxConstraints(maxHeight: screenHeight),
                child: Center(
                  child: Icon(
                    Icons.warning,
                    color: Colors.white.withValues(alpha: 0.3),
                    size: 120 * scaleH,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, double scale) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.0 * scale),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16 * scale),
          ),
          Flexible(
            child: Text(value, style: TextStyle(fontSize: 16 * scale)),
          ),
        ],
      ),
    );
  }
}
