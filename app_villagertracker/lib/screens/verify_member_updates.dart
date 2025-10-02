import 'package:app_villagertracker/components/custom_list_tile_for_member_updates.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/family.dart';
import 'package:app_villagertracker/models/member_update.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

class VerifyMemberUpdateScreen extends StatefulWidget {
  final String familyId;
  final String userId;
  final Member member;
  const VerifyMemberUpdateScreen({
    required this.familyId,
    required this.userId,
    required this.member,
    super.key,
  });

  @override
  State<VerifyMemberUpdateScreen> createState() =>
      _VerifyMemberUpdateScreenState();
}

class _VerifyMemberUpdateScreenState extends State<VerifyMemberUpdateScreen> {
  late List<MemberUpdate> response = <MemberUpdate>[];
  bool isLoading = true;
  bool errorPresent = false;
  AppLogger logger = AppLogger();

  void getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });
    await SingletonApiClient.apiClient
        .getMemberUpdates(
          widget.familyId,
          widget.member.name,
          widget.member.age,
          widget.member.gender,
        )
        .then((value) {
          setState(() {
            response = value.result?.items.toList() ?? [];
            isLoading = false;
          });

          value.result?.items.forEach((update) => logger.i(update.updateId));
          response.sort((a, b) {
            int userstat = Provider.of<AccessLevelProvider>(
              context,
              listen: false,
            ).accessLevel;
            if (a.status == b.status) return 0;
            if (a.status == userstat - 1) return -1;
            return 1;
          });
          response.sort((a, b) {
            if (a.status == b.status) return 0;
            if (a.status == 4) return 1;
            return -1;
          });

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

  @override
  void initState() {
    super.initState();
    getResponse();
  }

  @override
  Widget build(BuildContext context) {
    int accessLevel = context.watch<AccessLevelProvider>().accessLevel;
    return Scaffold(
      appBar: AppBar(
        title: Text("Member Updates"),
        actions: [
          if (accessLevel == 1)
            ElevatedButton.icon(
              onPressed: () async {
                await context.push(
                  '/add_member_update/:villageId/${widget.userId}/${widget.familyId}',
                  extra: widget.member,
                );
                getResponse();
              },
              label: Text("Add"),
              icon: Icon(Icons.add),
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(
                  context,
                ).colorScheme.onPrimaryContainer,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                padding: EdgeInsetsDirectional.symmetric(
                  vertical: 10,
                  horizontal: 20,
                ),
              ),
            ),
          SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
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
                itemCount: response.length,
                itemBuilder: (BuildContext context, int index) {
                  return CustomListTileForMemberUpdates(
                    fullMember: widget.member,
                    update: response[index],
                    familyId: widget.familyId,
                    userId: widget.userId,
                    refresh: () {
                      getResponse();
                    },
                  );
                },
                separatorBuilder: (BuildContext context, int index) {
                  return SizedBox(height: 10);
                },
              ),
            ),
        ],
      ),
    );
  }
}
