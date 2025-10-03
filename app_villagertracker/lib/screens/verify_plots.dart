import 'package:app_villagertracker/components/custom_list_tile_for_plot_verifications.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/building.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/screens/add_plot_verification.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:provider/provider.dart';

class PlotVerificationScreen extends StatefulWidget {
  final Plot plot;
  final String userId;
  const PlotVerificationScreen({
    required this.plot,
    required this.userId,
    super.key,
  });

  @override
  State<PlotVerificationScreen> createState() => _PlotVerificationScreenState();
}

class _PlotVerificationScreenState extends State<PlotVerificationScreen> {
  late List<PlotVerification> response = <PlotVerification>[];
  bool isLoading = true;
  bool errorPresent = false;
  AppLogger logger = AppLogger();

  void getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });
    await SingletonApiClient.apiClient
        .getVerifications(widget.plot.plotId)
        .then((value) {
          setState(() {
            response = value.result?.items.toList() ?? [];
            isLoading = false;
          });

          value.result?.items.forEach((plotv) => logger.i(plotv.currentStage));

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
    int userStatus = context.watch<AccessLevelProvider>().accessLevel;
    return Scaffold(
      appBar: AppBar(
        title: Text("Verify Plot"),
        actions: [
          if (userStatus == 1)
            TextButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => AddPlotVerificationScreen(
                      plot: widget.plot,
                      userId: widget.userId,
                    ),
                  ),
                );
                getResponse();
              },
              icon: Icon(Icons.add),
              label: Text("New Verification"),
              style: TextButton.styleFrom(
                backgroundColor: (Theme.of(
                  context,
                ).colorScheme.secondaryContainer),
              ),
            ),
          SizedBox(width: 15),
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
                  return CustomListTileForPlotVerifications(
                    plotv: response[index],
                    plotId: widget.plot.plotId,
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
