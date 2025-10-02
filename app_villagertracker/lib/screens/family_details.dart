import 'package:app_villagertracker/components/custom_list_tile_for_members.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/family.dart';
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
        .then((response) {
          setState(() {
            family = response.result;
            isLoading = false;
            isError = family == null;
          });
          if (isError) {
            if (mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text("Invalid Family ID")));
            }
          }
        })
        .catchError((error) {
          if (error is DioException) {
            logger.e(error.error, error: error);
          } else {
            logger.e(error, error: error);
          }
          setState(() {
            isLoading = false;
            isError = true;
          });
        });
  }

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
              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: family!.members.length,
                itemBuilder: (context, index) {
                  return CustomListTileForMembers(
                    onEdit: () {
                      context.push(
                        '/view_updates_member/${widget.villageId}/${widget.userId}/${family!.familyId}',
                        extra: family!.members[index],
                      );
                    },
                    onVerify: () {},
                    member: family!.members[index],
                  );
                },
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
                child: Icon(
                  Icons.warning,
                  color: Colors.white.withValues(alpha: 0.3),
                  size: 100,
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
