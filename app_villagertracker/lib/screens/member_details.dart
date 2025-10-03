import 'package:app_villagertracker/components/custom_list_tile_for_members.dart';
import 'package:app_villagertracker/components/custom_stages_tile.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/options.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class MemberDetailsScreen extends StatefulWidget {
  final String familyId;
  final String userId;
  final String villageId;
  final Member member;
  const MemberDetailsScreen({
    super.key,
    required this.familyId,
    required this.userId,
    required this.villageId,
    required this.member,
  });

  @override
  State<MemberDetailsScreen> createState() => _MemberDetailsScreenState();
}

class _MemberDetailsScreenState extends State<MemberDetailsScreen> {
  bool isLoading = true;
  bool isError = false;
  final AppLogger logger = AppLogger();

  List<OptionStage> _optionsList = [];

  Future _getOptions(Member member) async {
    setState(() {
      isLoading = true;
      isError = false;
    });
    await SingletonApiClient.apiClient
        .getOptions()
        .then(
          (options) => setState(() {
            _optionsList = options.result!.items
                .firstWhere((op) => op.optionId == member.relocationOption)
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

  bool _checkCheck(Member member, OptionStage stage) =>
      member.stagesCompleted.contains(stage.stageId);

  @override
  void initState() {
    super.initState();
    _getOptions(widget.member);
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
              _buildRow("Member Name", widget.member.name),
              _buildRow("Member Age", widget.member.age),
              _buildRow("Member Health", widget.member.healthStatus),

              SizedBox(height: 50),

              Text("Stages", style: Theme.of(context).textTheme.headlineLarge),
              SizedBox(height: 50),
              if (_optionsList.isNotEmpty)
                ListView.builder(
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: _optionsList.length,
                  itemBuilder: (c, i) => StagesTile(
                    isDone: _checkCheck(widget.member, _optionsList[i]),
                    stage: _optionsList[i],
                  ),
                ),
              SizedBox(height: 50),
              ElevatedButton(
                onPressed: () {
                  context.push(
                    '/view_updates_member/${widget.villageId}/${widget.userId}/${widget.familyId}',
                    extra: widget.member,
                  );
                },
                child: Text("View Member Updates"),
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
