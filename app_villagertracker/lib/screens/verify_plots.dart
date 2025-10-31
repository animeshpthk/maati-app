import 'package:app_villagertracker/components/add_plot_verification_form.dart';
import 'package:app_villagertracker/components/custom_list_tile_for_plot_verifications.dart';
import 'package:app_villagertracker/main.dart';
import 'package:app_villagertracker/models/plot_verification.dart';
import 'package:app_villagertracker/screens/add_plot_verification.dart';
import 'package:app_villagertracker/services/api.dart';
import 'package:app_villagertracker/services/logger.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class PlotVerificationScreen extends StatefulWidget {
  final String plotId;
  final String villageId;
  final String userId;
  final String? homeId;
  final String typeId;
  final String? currentStage;

  const PlotVerificationScreen({
    required this.plotId,
    required this.villageId,
    required this.userId,
    required this.typeId,
    required this.currentStage,
    this.homeId,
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

  Future<void> getResponse() async {
    setState(() {
      isLoading = true;
      errorPresent = false;
    });

    try {
      // Same API call for both, backend handles it
      final value = await SingletonApiClient.apiClient.getVerifications(
        widget.villageId,
        widget.plotId,
        widget.homeId,
        widget.currentStage,
      );

      setState(() {
        response = value.result?.items.toList() ?? [];
        isLoading = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(value.message.toString())));
      }
    } catch (error) {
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
        logger.e("Unknown Error", error: error);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("An Unexpected Exception Occurred")),
          );
        }
      }
    }
  }

  @override
  void initState() {
    super.initState();
    getResponse();
  }

  @override
  Widget build(BuildContext context) {
    int userStatus = context.watch<AccessLevelProvider>().accessLevel;
    final isHouse = widget.homeId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isHouse ? "Verify Home" : "Verify Plot"),
        actions: [const SizedBox(width: 15)],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (userStatus == 1)
              ElevatedButton.icon(
                onPressed: () async {
                  await _openPlotVerificationForm();
                  getResponse();
                },
                icon: const Icon(Icons.add),
                label: const Text("New Verification"),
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
            if (!isLoading && !errorPresent)
              Expanded(
                child: ListView.separated(
                  itemCount: response.length,
                  itemBuilder: (BuildContext context, int index) {
                    return CustomListTileForPlotVerifications(
                      plotId: widget.plotId,
                      plotv: response[index],
                      userId: widget.userId,
                      refresh: getResponse,
                      homeId: widget.homeId,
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

  Future<void> _openPlotVerificationForm() async {
    if (context.mounted) {
      return showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        builder: (sContext) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sContext).viewInsets.bottom + 30,
              left: 30,
              right: 30,
              top: 30,
            ),
            child: AddPlotVerificationForm(
              plotId: widget.plotId,
              userId: widget.userId,
              typeId: widget.currentStage ?? "",
              villageId: widget.villageId,
              homeId: widget.homeId,
            ),
          );
        },
      );
    }
  }
}
